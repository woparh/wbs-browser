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
