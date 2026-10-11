import XCTest

final class TutorialUITests: XCTestCase {
    @MainActor
    func testTutorialCompletionAndReplay() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()

        let replay = app.buttons["home.showTutorial"]
        if replay.waitForExistence(timeout: 3) { replay.tap() }

        let next = app.buttons["tutorial.next"]
        XCTAssertTrue(next.waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["tutorial.progress"].label, "Paso 1 de 4")
        XCTAssertFalse(app.buttons["tutorial.previous"].isEnabled)
        next.tap()
        XCTAssertEqual(app.staticTexts["tutorial.progress"].label, "Paso 2 de 4")
        app.buttons["tutorial.previous"].tap()
        XCTAssertEqual(app.staticTexts["tutorial.progress"].label, "Paso 1 de 4")
        for _ in 0..<3 { next.tap() }
        XCTAssertEqual(next.label, "Empezar")
        next.tap()
        XCTAssertTrue(replay.waitForExistence(timeout: 5))

        app.terminate()
        app.launch()
        XCTAssertTrue(replay.waitForExistence(timeout: 5))
        replay.tap()
        XCTAssertEqual(app.staticTexts["tutorial.progress"].label, "Paso 1 de 4")
        app.buttons["tutorial.skip"].tap()
        XCTAssertTrue(replay.waitForExistence(timeout: 5))
    }
}
