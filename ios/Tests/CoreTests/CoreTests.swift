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
    func testSync() {
        XCTAssertTrue(SyncLink.allowed("https://www.youtube.com/watch?v=abc"))
        XCTAssertFalse(SyncLink.allowed("http://example.com/"))
        XCTAssertFalse(SyncLink.allowed("https://example.com/?token=abc"))
        XCTAssertFalse(SyncLink.allowed("https://127.0.0.1/"))
    }
}
