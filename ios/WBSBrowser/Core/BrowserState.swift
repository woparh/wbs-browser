import Foundation

enum SearchEngine: String, Codable, CaseIterable {
    case google, yandex, duckduckgo
    func search(_ text: String) -> URL {
        var c = URLComponents(string: self == .google ? "https://www.google.com/search" : self == .yandex ? "https://yandex.ru/search/" : "https://duckduckgo.com/")!
        c.queryItems = [URLQueryItem(name: self == .yandex ? "text" : "q", value: text)]
        return c.url!
    }
}
enum Address {
    static func web(_ text: String) -> URL? {
        guard let c = URLComponents(string: text), ["http","https"].contains(c.scheme?.lowercased() ?? ""), let host = c.host, !host.isEmpty, c.user == nil, c.password == nil else { return nil }
        return c.url
    }
    static func resolve(_ input: String, engine: SearchEngine) -> URL? {
        let q = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return nil }
        if let u = web(q) { return u }
        if !q.contains(" "), !q.contains("://"), q.contains("."), let u = web("https://" + q) { return u }
        return engine.search(q)
    }
}
struct Tab: Codable, Identifiable, Equatable {
    var id = UUID()
    var url: String? = nil
    var title = ""
    var pinned = false
    var isPrivate = false
}
struct Bookmark: Codable, Identifiable, Equatable {
    var id = UUID()
    var url: String
    var title: String
    var group = "phone"
    var accountOrigin: String? = nil
}
struct Visit: Codable, Identifiable {
    var id = UUID()
    var url: String
    var title: String
    var date = Date()
}
enum Palette: String, Codable, CaseIterable { case coral, aurora, velvet, ocean, violet, graphite }
struct Preferences: Codable {
    var language = "ru"
    var accepted = false
    var palette = Palette.coral
    var appearance = "auto"
    var engine = SearchEngine.google
    var sounds = false
    var bottomBar = true
    var columns = 4
    var wallpaper = true
    var guards = false
    var clock = true
    var weatherCity: String? = nil
}
struct BrowserState: Codable {
    var tabs: [Tab] = [Tab()]
    var selected: UUID? = nil
    var bookmarks: [Bookmark] = []
    var history: [Visit] = []
    var shortcuts: [Bookmark] = [
        Bookmark(url:"https://wopblockstudio.ru/", title:"WBS"),
        Bookmark(url:"https://youtube.com/", title:"YouTube"),
        Bookmark(url:"https://twitch.tv/", title:"Twitch"),
        Bookmark(url:"https://t.me/", title:"Telegram"),
        Bookmark(url:"https://discord.com/", title:"Discord")
    ]
    var settings = Preferences()
    func persistent() -> BrowserState {
        var result = self
        result.tabs = tabs.filter { !$0.isPrivate }
        if result.tabs.isEmpty { result.tabs = [Tab()] }
        if !result.tabs.contains(where: { $0.id == selected }) { result.selected = result.tabs.first?.id }
        return result
    }
}
enum SyncLink {
    static func allowed(_ raw: String) -> Bool {
        guard raw.count <= 2048, let c = URLComponents(string: raw), c.scheme == "https",
              let h = c.host?.lowercased(), h.contains("."), c.user == nil, c.password == nil,
              !h.hasSuffix(".local"), !h.hasSuffix(".internal"), !h.hasSuffix(".localhost"),
              !h.contains(":"), h.last?.isLetter == true else { return false }
        let dangerous = ["token","password","secret","session","oauth","auth","checkout","billing","otp","reset","mail","private"]
        let decoded = (raw.removingPercentEncoding ?? raw).lowercased()
        if dangerous.contains(where: { decoded.contains($0) }) { return false }
        let keys = Set(["v","t","start","end","list","index","page","sort","order","lang","locale","chapter","id","q","search","tab","category","filter","view","section","ysclid","gclid","yclid","fbclid","ref","source","from"])
        return (c.queryItems ?? []).allSatisfy { keys.contains($0.name.lowercased()) || $0.name.lowercased().hasPrefix("utm_") }
    }
}

enum BookmarkHTML {
    static func escape(_ value:String)->String {
        value.replacingOccurrences(of:"&",with:"&amp;").replacingOccurrences(of:"<",with:"&lt;").replacingOccurrences(of:">",with:"&gt;").replacingOccurrences(of:"\"",with:"&quot;")
    }
    static func unescape(_ value:String)->String {
        value.replacingOccurrences(of:"&quot;",with:"\"").replacingOccurrences(of:"&lt;",with:"<").replacingOccurrences(of:"&gt;",with:">").replacingOccurrences(of:"&#39;",with:"'").replacingOccurrences(of:"&amp;",with:"&")
    }
    static func encode(_ bookmarks:[Bookmark])->String {
        "<!DOCTYPE NETSCAPE-Bookmark-file-1>\n<META HTTP-EQUIV=\"Content-Type\" CONTENT=\"text/html; charset=UTF-8\">\n<TITLE>WBS Bookmarks</TITLE>\n<H1>Bookmarks</H1>\n<DL><p>\n"+bookmarks.map{"<DT><A HREF=\""+escape($0.url)+"\">"+escape($0.title)+"</A>"}.joined(separator:"\n")+"\n</DL><p>"
    }
    static func decode(_ source:String)->[Bookmark] {
        let pattern = #"<a\b[^>]*\bhref\s*=\s*["']([^"']+)["'][^>]*>(.*?)</a\s*>"#
        guard let re=try? NSRegularExpression(pattern:pattern,options:[.caseInsensitive,.dotMatchesLineSeparators]) else{return []}
        return re.matches(in:source,range:NSRange(source.startIndex...,in:source)).prefix(5000).compactMap{match in
            guard let u=Range(match.range(at:1),in:source),let t=Range(match.range(at:2),in:source),let url=Address.web(unescape(String(source[u]))) else{return nil}
            let title=unescape(String(source[t]).replacingOccurrences(of:"<[^>]*>",with:"",options:.regularExpression))
            return Bookmark(url:url.absoluteString,title:title.isEmpty ? url.host ?? "" : title)
        }
    }
}

struct BookmarkIdentity: Codable, Hashable {
    let url:String
    let group:String
    init(_ bookmark:Bookmark){url=bookmark.url;group=bookmark.group}
}
struct SyncBaseline:Codable {
    var revision:Int64
    var rows:[Bookmark]
}
struct BookmarkDelta {
    var upsert:[Bookmark]
    var remove:[BookmarkIdentity]
}
enum BookmarkSyncPlanner {
    static func plan(local:[Bookmark], baseline:SyncBaseline?, origin:String) -> BookmarkDelta {
        let eligible=local.filter{($0.accountOrigin==nil || $0.accountOrigin==origin) && SyncLink.allowed($0.url) && ["phone","computer"].contains($0.group)}
        let old=baseline?.rows ?? []
        let keys=Set(eligible.map(BookmarkIdentity.init))
        let previous=Dictionary(old.map{(BookmarkIdentity($0),$0)},uniquingKeysWith:{a,_ in a})
        var seen=Set<BookmarkIdentity>()
        let upsert=eligible.filter { item in
            let key=BookmarkIdentity(item)
            guard seen.insert(key).inserted else{return false}
            if let prior=previous[key]{return prior.title != item.title}
            return item.group=="phone" && item.accountOrigin==nil
        }
        let remove=old.map(BookmarkIdentity.init).filter{!keys.contains($0)}
        return BookmarkDelta(upsert:upsert,remove:remove)
    }
    static func merged(local:[Bookmark], remote:[Bookmark], baseline:SyncBaseline?, origin:String)->[Bookmark] {
        let remoteKeys=Set(remote.map(BookmarkIdentity.init))
        let oldKeys=Set((baseline?.rows ?? []).map(BookmarkIdentity.init))
        var result=local.filter {item in
            let key=BookmarkIdentity(item)
            // Delete only records owned by this connection which previously existed on the server.
            return item.accountOrigin != origin || !oldKeys.contains(key) || remoteKeys.contains(key)
        }
        for item in remote where SyncLink.allowed(item.url) && ["phone","computer"].contains(item.group) {
            let key=BookmarkIdentity(item)
            if let i=result.firstIndex(where:{BookmarkIdentity($0)==key && ($0.accountOrigin==nil || $0.accountOrigin==origin)}) {
                result[i].title=item.title; result[i].accountOrigin=origin
            } else {
                var copy=item;copy.accountOrigin=origin;result.append(copy)
            }
        }
        return result
    }
}
