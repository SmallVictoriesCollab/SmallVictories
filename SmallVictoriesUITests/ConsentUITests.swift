//
//  ConsentUITests.swift
//  SmallVictoriesUITests
//
//  El consentimiento sale antes que todo y sin aceptarlo no se entra a la app.
//

import XCTest

final class ConsentUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testConsentGatesTheApp() {
        let app = XCUIApplication()
        // Sin `-consentVersion`: `-uiTesting` borra el consentimiento guardado, como recién instalada.
        app.launchArguments += ["-AppleLanguages", "(es)", "-AppleLocale", "es_MX", "-uiTesting",
                                "-hasSeenTutorial", "YES"]
        app.launch()

        let accept = app.buttons["consent.accept"]
        XCTAssertTrue(accept.waitForExistence(timeout: 5))
        XCTAssertFalse(accept.isEnabled, "No se puede aceptar sin marcar que se leyó")

        app.buttons["consent.decline"].tap()
        XCTAssertTrue(app.buttons["consent.review"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Ir a los temas"].exists)
        app.buttons["consent.review"].tap()

        app.buttons["consent.read"].tap()
        XCTAssertTrue(accept.isEnabled)
        accept.tap()

        XCTAssertTrue(app.buttons["Ir a los temas"].waitForExistence(timeout: 5))
    }
}
