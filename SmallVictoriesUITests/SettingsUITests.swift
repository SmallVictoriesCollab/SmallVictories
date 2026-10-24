//
//  SettingsUITests.swift
//  SmallVictoriesUITests
//
//  Configuración del alumno: ve su identificador y puede escribir al investigador.
//  No hay botón para borrar: los datos los borra el investigador.
//

import XCTest

final class SettingsUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testSettingsShowTheIdAndTheMail() {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(es)", "-AppleLocale", "es_MX", "-uiTesting", "-consentVersion", "1",
                                "-hasSeenTutorial", "YES"]
        app.launch()

        let settings = app.buttons["home.settings"]
        XCTAssertTrue(settings.waitForExistence(timeout: 5))
        settings.tap()

        let id = app.staticTexts["settings.id"]
        XCTAssertTrue(id.waitForExistence(timeout: 5))
        XCTAssertNotNil(UUID(uuidString: id.label), "Debe mostrar el UUID del teléfono")
        XCTAssertTrue(app.buttons["settings.mail"].exists || app.links["settings.mail"].exists)
        XCTAssertFalse(app.buttons["settings.delete"].exists)

        app.buttons["Listo"].tap()
        XCTAssertTrue(app.buttons["Ir a los temas"].waitForExistence(timeout: 5))
    }
}
