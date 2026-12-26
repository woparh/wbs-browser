import XCTest

final class BrowserUITests:XCTestCase {
    override func setUpWithError() throws {continueAfterFailure=false}
    func testOnboardingTabsAndSettings() throws {
        let app=XCUIApplication()
        app.launch()
        let accept=app.buttons["Принять и продолжить"]
        if accept.waitForExistence(timeout:10){accept.tap()}
        let tabs=app.buttons["Вкладки"]
        XCTAssertTrue(tabs.waitForExistence(timeout:10))
        tabs.tap()
        let newTab=app.buttons["Новая вкладка"]
        XCTAssertTrue(newTab.waitForExistence(timeout:5))
        newTab.tap()
        XCTAssertTrue(tabs.waitForExistence(timeout:5))
        tabs.tap()
        XCTAssertEqual(app.buttons.matching(identifier:"Закрыть").count,2)
        app.buttons["Готово"].tap()
        app.buttons["Меню"].tap()
        app.buttons["Настройки"].tap()
        XCTAssertTrue(app.navigationBars["Настройки"].waitForExistence(timeout:5))
        XCTAssertTrue(app.switches["Звуки"].exists)
        app.buttons["Готово"].tap()
        let home=app.screenshot()
        let attachment=XCTAttachment(screenshot:home);attachment.name="WBS home";attachment.lifetime = .keepAlways;add(attachment)
        app.terminate()
        app.launch()
        XCTAssertTrue(tabs.waitForExistence(timeout:10))
        tabs.tap()
        XCTAssertEqual(app.buttons.matching(identifier:"Закрыть").count,2)
    }
}
