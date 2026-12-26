import SwiftUI
import WebKit
import AVFoundation
import QuickLook

@MainActor final class BrowserModel: ObservableObject {
    @Published var state: BrowserState
    @Published var address = ""
    @Published var notice: String?
    @Published var progress = 0.0
    @Published var loading = false
    @Published var downloads: [DownloadItem] = []
    @Published var selectedText = ""
    @Published var translation = false
    @Published var savedPage: URL?
    @Published var views: [UUID: WKWebView] = [:]
    @Published var previews: [UUID: UIImage] = [:]
    private var controllers: [UUID: WebController] = [:]
    private var order: [UUID] = []
    private var observers: [UUID: NSKeyValueObservation] = [:]
    private let file: URL
    private var audio: AVAudioPlayer?
    private var registry: WKContentRuleList?
    var active: Tab? { state.tabs.first { $0.id == state.selected } }
    var web: WKWebView? { state.selected.flatMap { views[$0] } }
    var ru: Bool { state.settings.language == "ru" }
    func l(_ r:String,_ e:String)->String { ru ? r : e }

    init() {
        let folder = FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0]
        try? FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        file = folder.appendingPathComponent("browser-state.json")
        state = (try? JSONDecoder().decode(BrowserState.self,from:Data(contentsOf:file)))?.persistent() ?? BrowserState()
        state.selected = state.selected ?? state.tabs.first?.id
        address = active?.url ?? ""
        if state.settings.guards { configureGuards() }
        downloads = Self.files()
    }
    func save() {
        do { try JSONEncoder().encode(state.persistent()).write(to:file,options:[.atomic,.completeFileProtectionUntilFirstUserAuthentication]) }
        catch { notice = l("Не удалось сохранить данные","Could not save browser data") }
    }
    func sound(_ name:String) {
        guard state.settings.sounds,let u = Bundle.main.url(forResource:"wbs_sound_"+name,withExtension:"wav") else { return }
        try? AVAudioSession.sharedInstance().setCategory(.ambient,options:[.mixWithOthers])
        audio = try? AVAudioPlayer(contentsOf:u); audio?.play()
    }
    func settingsChanged() { save(); configureGuards() }
    func configureGuards() {
        if !state.settings.guards {
            registry = nil; views.values.forEach { $0.configuration.userContentController.removeAllContentRuleLists() }; return
        }
        let rules = """
        [{"trigger":{"url-filter":"^https?://([^/]*\\\\.)?(doubleclick\\\\.net|googleadservices\\\\.com|googlesyndication\\\\.com|adservice\\\\.google\\\\.com)/","resource-type":["image","script","raw","document"]},"action":{"type":"block"}}]
        """
        WKContentRuleListStore.default().compileContentRuleList(forIdentifier:"WBSGuards-v1",encodedContentRuleList:rules) { [weak self] list,error in
            Task { @MainActor in
                guard let self, self.state.settings.guards, let list else { return }
                self.registry=list
                self.views.values.forEach { $0.configuration.userContentController.removeAllContentRuleLists(); $0.configuration.userContentController.add(list) }
            }
        }
    }
    func prepare(_ id:UUID) -> WKWebView? {
        guard let tab = state.tabs.first(where:{$0.id == id}) else { return nil }
        order.removeAll {$0 == id}; order.append(id)
        if let existing = views[id] { return existing }
        let config = WKWebViewConfiguration()
        config.websiteDataStore = tab.isPrivate ? .nonPersistent() : .default()
        config.allowsInlineMediaPlayback = true
        config.preferences.javaScriptCanOpenWindowsAutomatically = false
        if let registry { config.userContentController.add(registry) }
        let view = WKWebView(frame:.zero,configuration:config)
        let controller = WebController(model:self,id:id)
        view.navigationDelegate=controller; view.uiDelegate=controller
        view.allowsBackForwardNavigationGestures=true
        controllers[id]=controller; views[id]=view
        observers[id]=view.observe(\.estimatedProgress,options:[.new]) { [weak self] web,_ in
            Task { @MainActor in if self?.state.selected == id { self?.progress = web.estimatedProgress } }
        }
        if let raw=tab.url,let url=Address.web(raw) { view.load(URLRequest(url:url,cachePolicy:.returnCacheDataElseLoad)) }
        while order.count > 6, let oldest=order.first { order.removeFirst(); if oldest != id { removeView(oldest) } }
        return view
    }
    func removeView(_ id:UUID) {
        views[id]?.stopLoading(); observers[id]=nil; controllers[id]=nil; views[id]=nil
        order.removeAll{$0 == id}
    }
    func select(_ id:UUID) {
        capture(); state.selected=id; address=active?.url ?? ""; notice=nil
        if active?.url != nil { _=prepare(id) }; save()
    }
    func newTab(privateMode:Bool=false, url:URL?=nil) {
        capture(); let t=Tab(url:url?.absoluteString,isPrivate:privateMode)
        state.tabs.append(t); state.selected=t.id; address=t.url ?? ""; notice=nil
        if url != nil { _=prepare(t.id) }
        sound("tab_open"); save()
    }
    func close(_ id:UUID) {
        guard let index=state.tabs.firstIndex(where:{$0.id == id}) else { return }
        state.tabs.remove(at:index); removeView(id); previews[id]=nil
        if state.tabs.isEmpty { state.tabs=[Tab()] }
        if state.selected == id { select(state.tabs[min(index,state.tabs.count-1)].id) }
        sound("tab_close"); save()
    }
    func go(_ input:String) {
        guard let url=Address.resolve(input,engine:state.settings.engine),let id=state.selected,
              let index=state.tabs.firstIndex(where:{$0.id == id}) else { return }
        let existing=views[id]
        state.tabs[index].url=url.absoluteString; address=url.absoluteString; notice=nil
        if let existing { existing.load(URLRequest(url:url,cachePolicy:.useProtocolCachePolicy)) } else { _=prepare(id) }
        save()
    }
    func home() {
        guard let id=state.selected,let i=state.tabs.firstIndex(where:{$0.id==id}) else {return}
        state.tabs[i].url=nil; state.tabs[i].title=""; address=""; removeView(id); save()
    }
    func capture() {
        guard let t=active,!t.isPrivate,let view=views[t.id] else {return}
        let config=WKSnapshotConfiguration(); config.snapshotWidth=240
        view.takeSnapshot(with:config) { [weak self] image,_ in
            Task { @MainActor in if let image,self?.state.tabs.contains(where:{$0.id==t.id}) == true { self?.previews[t.id]=image } }
        }
    }
    func finished(_ id:UUID,_ view:WKWebView) {
        guard let i=state.tabs.firstIndex(where:{$0.id == id}),let url=view.url,Address.web(url.absoluteString) != nil else {return}
        state.tabs[i].url=url.absoluteString; state.tabs[i].title=view.title ?? url.host ?? ""
        if state.selected==id { address=url.absoluteString; loading=false; notice=nil }
        if !state.tabs[i].isPrivate {
            state.history.removeAll{$0.url==url.absoluteString}
            state.history.insert(Visit(url:url.absoluteString,title:state.tabs[i].title),at:0)
            if state.history.count>1000 { state.history=Array(state.history.prefix(1000)) }
        }
        save()
    }
    func fail(_ id:UUID,_ error:Error) {
        guard state.selected==id,(error as NSError).code != NSURLErrorCancelled else {return}
        loading=false; notice=l("Страница недоступна. Вкладка сохранена. Повторите загрузку при подключении.","Page unavailable. Tab kept. Retry when connected.")
    }
    func toggleBookmark() {
        guard let raw=active?.url, active?.isPrivate == false else {return}
        if let i=state.bookmarks.firstIndex(where:{$0.url==raw}) {state.bookmarks.remove(at:i); notice=l("Удалено из закладок","Bookmark removed")}
        else {state.bookmarks.append(Bookmark(url:raw,title:active?.title ?? raw));notice=l("Добавлено в закладки","Bookmark added")}
        save(); sound("tap")
    }
    func saveOfflinePDF() {
        guard active?.isPrivate == false, let view=web else {return}
        let config=WKPDFConfiguration()
        view.createPDF(configuration:config) { [weak self] result in
            Task { @MainActor in
                guard let self else{return}
                do {
                    let data=try result.get()
                    let url=Self.folder().appendingPathComponent("WBS-page-"+String(UUID().uuidString.prefix(8))+".pdf")
                    try data.write(to:url,options:[.atomic,.completeFileProtectionUntilFirstUserAuthentication])
                    self.downloads.append(DownloadItem(url:url,status:"Complete"))
                    self.savedPage=url
                } catch {self.notice=self.l("Не удалось сохранить страницу","Could not save page")}
            }
        }
    }
    func selection(_ translate:Bool) {
        web?.evaluateJavaScript("window.getSelection().toString()") { [weak self] result,_ in
            Task { @MainActor in
                guard let self,let value=result as? String,!value.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty else {self?.notice=self?.l("Сначала выделите текст","Select text first");return}
                if translate { self.selectedText=String(value.prefix(10000)); self.translation=true }
                else { self.newTab(privateMode:self.active?.isPrivate ?? false,url:self.state.settings.engine.search(value)) }
            }
        }
    }
    static func folder()->URL {
        let u=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0].appendingPathComponent("Downloads",isDirectory:true)
        try? FileManager.default.createDirectory(at:u,withIntermediateDirectories:true); return u
    }
    static func files()->[DownloadItem] {
        ((try? FileManager.default.contentsOfDirectory(at:folder(),includingPropertiesForKeys:nil)) ?? []).map { DownloadItem(url:$0,status:"Complete") }
    }
}
struct DownloadItem:Identifiable {
    var id=UUID(); var url:URL; var status:String
}
@MainActor final class WebController:NSObject,WKNavigationDelegate,WKUIDelegate,WKDownloadDelegate {
    weak var model:BrowserModel?; let id:UUID
    var destinations:[ObjectIdentifier:URL]=[:]
    init(model:BrowserModel,id:UUID) { self.model=model;self.id=id }
    func webView(_ webView:WKWebView,didStartProvisionalNavigation navigation:WKNavigation!) {
        if model?.state.selected==id {model?.loading=true; model?.sound("load_start")}
    }
    func webView(_ webView:WKWebView,didFinish navigation:WKNavigation!) {model?.finished(id,webView)}
    func webView(_ webView:WKWebView,didFailProvisionalNavigation navigation:WKNavigation!,withError error:Error) {model?.fail(id,error)}
    func webView(_ webView:WKWebView,didFail navigation:WKNavigation!,withError error:Error) {model?.fail(id,error)}
    func webViewWebContentProcessDidTerminate(_ webView:WKWebView) { model?.fail(id,URLError(.networkConnectionLost)) }
    func webView(_ webView:WKWebView,decidePolicyFor action:WKNavigationAction,decisionHandler:@escaping(WKNavigationActionPolicy)->Void) {
        guard let url=action.request.url,["http","https","about","blob","data"].contains(url.scheme?.lowercased() ?? "") else { decisionHandler(.cancel);return }
        if action.shouldPerformDownload {decisionHandler(.download)} else {decisionHandler(.allow)}
    }
    func webView(_ webView:WKWebView,decidePolicyFor response:WKNavigationResponse,decisionHandler:@escaping(WKNavigationResponsePolicy)->Void) {
        decisionHandler(response.canShowMIMEType ? .allow : .download)
    }
    func webView(_ webView:WKWebView,createWebViewWith configuration:WKWebViewConfiguration,for action:WKNavigationAction,windowFeatures:WKWindowFeatures)->WKWebView? {
        if action.targetFrame == nil,let u=action.request.url,Address.web(u.absoluteString) != nil {model?.newTab(privateMode:model?.state.tabs.first(where:{$0.id==id})?.isPrivate ?? false,url:u)}
        return nil
    }
    func webView(_ webView:WKWebView,navigationAction:WKNavigationAction,didBecome download:WKDownload){download.delegate=self}
    func webView(_ webView:WKWebView,navigationResponse:WKNavigationResponse,didBecome download:WKDownload){download.delegate=self}
    func download(_ download:WKDownload,decideDestinationUsing response:URLResponse,suggestedFilename:String,completionHandler:@escaping(URL?)->Void) {
        let base=URL(fileURLWithPath:suggestedFilename).lastPathComponent
        guard !base.isEmpty,base != ".",base != ".." else {completionHandler(nil);return}
        let u=BrowserModel.folder().appendingPathComponent(String(UUID().uuidString.prefix(8))+"-"+base)
        destinations[ObjectIdentifier(download)]=u
        model?.downloads.append(DownloadItem(url:u,status:"Downloading"));completionHandler(u)
    }
    func downloadDidFinish(_ download:WKDownload) { if let u=destinations.removeValue(forKey:ObjectIdentifier(download)),let i=model?.downloads.firstIndex(where:{$0.url==u}) {model?.downloads[i].status="Complete"} }
    func download(_ download:WKDownload,didFailWithError error:Error,resumeData:Data?) {if let u=destinations.removeValue(forKey:ObjectIdentifier(download)),let i=model?.downloads.firstIndex(where:{$0.url==u}) {model?.downloads[i].status="Failed"}}
}
