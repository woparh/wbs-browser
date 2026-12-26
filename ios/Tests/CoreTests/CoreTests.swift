import XCTest
@testable import WBSBrowserCore
final class CoreTests: XCTestCase {
    func testAddress() {
        XCTAssertEqual(Address.resolve("example.com",engine:.google)?.host,"example.com")
        XCTAssertEqual(Address.resolve("hello world",engine:.duckduckgo)?.host,"duckduckgo.com")
        XCTAssertNil(Address.web("javascript:alert(1)"))
        XCTAssertNil(Address.web("https://a:b@example.com"))
    }
    func testPrivatePersistence() throws {
        var s = BrowserState()
        let normal = Tab(url:"https://example.com")
        let secret = Tab(url:"https://private.example",isPrivate:true)
        s.tabs = [normal,secret]; s.selected = secret.id
        let saved = try JSONEncoder().encode(s.persistent())
        XCTAssertFalse(String(decoding:saved,as:UTF8.self).contains("private.example"))
        XCTAssertEqual(s.persistent().selected,normal.id)
    }
    func testBookmarkRoundTrip() {
        let item=Bookmark(url:"https://example.com/?q=a&v=1",title:"A & B")
        let restored=BookmarkHTML.decode(BookmarkHTML.encode([item]))
        XCTAssertEqual(restored.first?.title,item.title)
        XCTAssertEqual(restored.first?.url,item.url)
        XCTAssertTrue(BookmarkHTML.decode("<A HREF=\"javascript:alert(1)\">bad</A>").isEmpty)
    }
    func testSyncDeltaAndIsolation() {
        let live=Bookmark(url:"https://example.com/a",title:"A",accountOrigin:"account-A")
        let foreign=Bookmark(url:"https://example.com/b",title:"B",accountOrigin:"account-B")
        let fresh=Bookmark(url:"https://example.com/c",title:"C")
        let baseline=SyncBaseline(revision:2,rows:[live])
        let delta=BookmarkSyncPlanner.plan(local:[foreign,fresh],baseline:baseline,origin:"account-A")
        XCTAssertEqual(delta.remove,[BookmarkIdentity(live)])
        XCTAssertEqual(delta.upsert,[fresh])
        XCTAssertEqual(BookmarkSyncPlanner.merged(local:[live,foreign],remote:[],baseline:baseline,origin:"account-A"),[foreign])
    }
    func testSync() {
        XCTAssertTrue(SyncLink.allowed("https://www.youtube.com/watch?v=abc"))
        XCTAssertFalse(SyncLink.allowed("http://example.com/"))
        XCTAssertFalse(SyncLink.allowed("https://example.com/?token=abc"))
        XCTAssertFalse(SyncLink.allowed("https://127.0.0.1/"))
    }
}
