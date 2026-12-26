import Foundation
import Security
import CryptoKit
import SwiftUI

struct PairTicket: Decodable { let scope:String; let pair_id:String; let code:String; let expires_in:Int; let confirm_url:String }
struct RemoteBookmark: Codable { let url:String; let title:String; let group:String }
struct RemoteList: Decodable { let scope:String; let revision:Int64; let bookmarks:[RemoteBookmark] }
struct RemoteProfile: Decodable { let scope:String; let nickname:String; let profile_url:String?; let avatar_url:String? }
final class NoRedirect:NSObject,URLSessionTaskDelegate {
    func urlSession(_ session:URLSession,task:URLSessionTask,willPerformHTTPRedirection response:HTTPURLResponse,newRequest request:URLRequest,completionHandler:@escaping(URLRequest?)->Void){completionHandler(nil)}
}
@MainActor final class Account:ObservableObject {
    @Published var ticket:PairTicket?
    @Published var nickname=""
    @Published var message=""
    @Published var linked=false
    @Published var avatar:UIImage?
    @Published var busy=false
    @Published var automatic=false
    private var baseline:SyncBaseline?
    private var origin:String? {token.map{SHA256.hash(data:Data($0.utf8)).map{String(format:"%02x",$0)}.joined()}}
    private var secret:String?
    private var token:String?
    private let session:URLSession
    private let base=URL(string:"https://wopblockstudio.ru/ru/browser/api/v1/")!
    private let key="ru.wopblockstudio.browser.ios.bookmarks"
    init(){
        let c=URLSessionConfiguration.ephemeral; c.timeoutIntervalForRequest=12; c.httpShouldSetCookies=false; c.urlCache=nil
        session=URLSession(configuration:c,delegate:NoRedirect(),delegateQueue:nil)
        let q:[String:Any]=[kSecClass as String:kSecClassGenericPassword,kSecAttrService as String:key,kSecReturnData as String:true,kSecMatchLimit as String:kSecMatchLimitOne]
        var result:CFTypeRef?
        if SecItemCopyMatching(q as CFDictionary,&result)==errSecSuccess,let d=result as? Data {token=String(data:d,encoding:.utf8); linked=token != nil}
        if let origin {automatic=UserDefaults.standard.bool(forKey:"WBS-sync-enabled-"+origin);if let data=UserDefaults.standard.data(forKey:"WBS-sync-baseline-"+origin){baseline=try? JSONDecoder().decode(SyncBaseline.self,from:data)}}
    }
    private func request(_ path:String,method:String="GET",body:Data?=nil,authorized:Bool=false) async throws ->(Int,Data) {
        var r=URLRequest(url:base.appendingPathComponent(path));r.httpMethod=method;r.httpBody=body
        r.setValue("application/json",forHTTPHeaderField:"Content-Type")
        r.setValue("2",forHTTPHeaderField:"X-WBS-Bookmark-Links");r.setValue("2",forHTTPHeaderField:"X-WBS-Bookmark-Protocol")
        if authorized,let token { r.setValue("Bearer "+token,forHTTPHeaderField:"Authorization") }
        let (data,response)=try await session.data(for:r)
        guard let h=response as? HTTPURLResponse,data.count<=131072 else {throw URLError(.badServerResponse)}
        return(h.statusCode,data)
    }
    func begin() async {
        guard !busy,!linked else{return};busy=true;defer{busy=false}
        do {
            var bytes=[UInt8](repeating:0,count:32)
            guard SecRandomCopyBytes(kSecRandomDefault,bytes.count,&bytes)==errSecSuccess else {throw URLError(.unknown)}
            let s=bytes.map{String(format:"%02x",$0)}.joined()
            let data=try JSONSerialization.data(withJSONObject:["device_name":"iPhone","secret":s,"scope":"bookmarks","group":"phone"])
            let (status,response)=try await request("pair/start/",method:"POST",body:data)
            let t=try JSONDecoder().decode(PairTicket.self,from:response)
            guard status==201,t.scope=="bookmarks",t.confirm_url=="https://wopblockstudio.ru/ru/browser/api/v1/bookmarks/confirm/",t.pair_id.range(of:"^[a-f0-9]{32}$",options:.regularExpression) != nil,t.code.range(of:"^[23456789ABCDEFGHJKLMNPQRSTUVWXYZ]{8}$",options:.regularExpression) != nil else {throw URLError(.badServerResponse)}
            secret=s;ticket=t;message=""
        }catch{message="Не удалось начать привязку / Pairing failed"}
    }
    func poll() async {
        guard !busy,let ticket,let secret else{return};busy=true;defer{busy=false}
        do {
            let body=try JSONSerialization.data(withJSONObject:["pair_id":ticket.pair_id,"secret":secret,"scope":"bookmarks"])
            let (status,data)=try await request("pair/poll/",method:"POST",body:body)
            if status==202 {message="Ожидается подтверждение / Waiting for confirmation";return}
            guard status==200,let json=try JSONSerialization.jsonObject(with:data) as? [String:Any],json["scope"] as? String=="bookmarks",json["status"] as? String=="paired" else {throw URLError(.badServerResponse)}
            let q:[String:Any]=[kSecClass as String:kSecClassGenericPassword,kSecAttrService as String:key]
            var add=q;add[kSecValueData as String]=Data(secret.utf8);add[kSecAttrAccessible as String]=kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
            let result=SecItemAdd(add as CFDictionary,nil)
            guard result==errSecSuccess else {throw URLError(.cannotWriteToFile)}
            token=secret;linked=true;self.secret=nil;self.ticket=nil;message=""
        }catch{message="Не удалось подтвердить / Pairing confirmation failed"}
    }
    func refresh(_ model:BrowserModel) async {
        guard linked,!busy else{return};busy=true;defer{busy=false}
        do {
            let (status,data)=try await request("bookmarks/profile/",authorized:true)
            if status==200,let p=try? JSONDecoder().decode(RemoteProfile.self,from:data),p.scope=="bookmarks" {
                nickname=p.nickname
                if let raw=p.avatar_url,let u=URL(string:raw),u.scheme=="https",u.host=="wopblockstudio.ru",u.user==nil,u.password==nil {
                    if let (bytes,response)=try? await session.data(from:u),(response as? HTTPURLResponse)?.statusCode==200,bytes.count<2_000_000 {avatar=UIImage(data:bytes)}
                }
            }
            let (status2,data2)=try await request("bookmarks/",authorized:true)
            guard status2==200 else{throw URLError(.badServerResponse)}
            let list=try JSONDecoder().decode(RemoteList.self,from:data2);guard list.scope=="bookmarks",list.bookmarks.count<=200 else{throw URLError(.badServerResponse)}
            // Import is non-destructive; changes are never uploaded automatically without consent.
            guard let origin else{throw URLError(.userAuthenticationRequired)}
            for b in list.bookmarks where ["phone","computer"].contains(b.group) && SyncLink.allowed(b.url) {
                if !model.state.bookmarks.contains(where:{$0.url==b.url && $0.group==b.group && ($0.accountOrigin==nil || $0.accountOrigin==origin)}) {
                    model.state.bookmarks.append(Bookmark(url:b.url,title:b.title,group:b.group,accountOrigin:origin))
                }
            }
            model.save();message="Закладки получены / Bookmarks imported"
        }catch{message="Не удалось получить закладки / Sync failed"}
    }
    func upload(_ model:BrowserModel) async {
        guard linked,!busy else{return};busy=true;defer{busy=false}
        do {
            let (status,data)=try await request("bookmarks/",authorized:true)
            guard status==200 else{throw URLError(.badServerResponse)}
            let list=try JSONDecoder().decode(RemoteList.self,from:data)
            guard list.scope=="bookmarks" else{throw URLError(.badServerResponse)}
            let rows=model.state.bookmarks.filter{$0.group=="phone" && ($0.accountOrigin==nil || $0.accountOrigin==origin) && SyncLink.allowed($0.url)}.prefix(200).map{RemoteBookmark(url:$0.url,title:String($0.title.prefix(250)),group:"phone")}
            struct Change:Encodable {let revision:Int64;let upsert:[RemoteBookmark];let remove:[RemoteBookmark]}
            let body=try JSONEncoder().encode(Change(revision:list.revision,upsert:rows,remove:[]))
            let (code,_)=try await request("bookmarks/",method:"PUT",body:body,authorized:true)
            guard (200...299).contains(code) else{throw URLError(.badServerResponse)}
            message="Закладки отправлены / Bookmarks uploaded"
        }catch{message="Не удалось отправить. Закладки сохранены / Upload failed; local bookmarks kept"}
    }
    func enableAutomatic(_ enabled:Bool) {
        guard let origin else{return}
        automatic=enabled
        UserDefaults.standard.set(enabled,forKey:"WBS-sync-enabled-"+origin)
    }
    func sync(_ model:BrowserModel) async {
        guard linked,automatic,!busy,let origin else{return}
        busy=true;defer{busy=false}
        do{
            let (code,data)=try await request("bookmarks/",authorized:true)
            guard code==200 else{throw URLError(.badServerResponse)}
            var list=try JSONDecoder().decode(RemoteList.self,from:data)
            guard list.scope=="bookmarks",list.bookmarks.count<=200,list.revision >= (baseline?.revision ?? 0) else{throw URLError(.badServerResponse)}
            let local=model.state.bookmarks
            let changes=BookmarkSyncPlanner.plan(local:local,baseline:baseline,origin:origin)
            if !changes.remove.isEmpty || !changes.upsert.isEmpty {
                struct Mutation:Encodable {let revision:Int64;let upsert:[RemoteBookmark];let remove:[BookmarkIdentity]}
                let rows=changes.upsert.map{RemoteBookmark(url:$0.url,title:String($0.title.prefix(250)),group:$0.group)}
                guard rows.count<=200,changes.remove.count<=200 else{throw URLError(.dataLengthExceedsMaximum)}
                let body=try JSONEncoder().encode(Mutation(revision:list.revision,upsert:rows,remove:changes.remove))
                let (status,result)=try await request("bookmarks/",method:"PUT",body:body,authorized:true)
                if status==409{message="Конфликт синхронизации, повторим / Sync conflict; retrying";return}
                guard status==200 else{throw URLError(.badServerResponse)}
                list=try JSONDecoder().decode(RemoteList.self,from:result)
                guard list.scope=="bookmarks",list.bookmarks.count<=200,list.revision >= (baseline?.revision ?? 0) else{throw URLError(.badServerResponse)}
            }
            // Do not rewrite local edits made during an in-flight network request.
            guard model.state.bookmarks==local else{return}
            let remote=list.bookmarks.filter{SyncLink.allowed($0.url) && ["phone","computer"].contains($0.group)}.map{Bookmark(url:$0.url,title:$0.title,group:$0.group,accountOrigin:origin)}
            model.state.bookmarks=BookmarkSyncPlanner.merged(local:local,remote:remote,baseline:baseline,origin:origin)
            baseline=SyncBaseline(revision:list.revision,rows:remote)
            if let baseline,let bytes=try? JSONEncoder().encode(baseline){UserDefaults.standard.set(bytes,forKey:"WBS-sync-baseline-"+origin)}
            model.save();message="Синхронизировано / Synced"
        }catch{message="Синхронизация недоступна, закладки сохранены / Sync unavailable; bookmarks kept"}
    }
    func revoke() async {
        guard linked,!busy else{return};busy=true;defer{busy=false}
        do{
            let (status,_)=try await request("bookmarks/revoke/",method:"POST",body:Data("{}".utf8),authorized:true)
            guard (200...299).contains(status) else{throw URLError(.badServerResponse)}
            SecItemDelete([kSecClass as String:kSecClassGenericPassword,kSecAttrService as String:key] as CFDictionary)
            if let origin {UserDefaults.standard.removeObject(forKey:"WBS-sync-enabled-"+origin);UserDefaults.standard.removeObject(forKey:"WBS-sync-baseline-"+origin)}
            automatic=false;baseline=nil;linked=false;token=nil;nickname="";avatar=nil;message=""
        }catch{message="Не удалось отключить / Disconnect failed"}
    }
}
