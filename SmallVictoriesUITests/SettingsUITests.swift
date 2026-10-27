//
//  SettingsUITests.swift
//  SmallVictoriesUITests
//
//  Configuración del alumno: elige el idioma y ve su identificador. En la build del estudio
//  (StudyConfig.usesDatabase) también puede escribir al investigador; no hay botón para borrar.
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
        XCTAssertFalse(app.buttons["settings.delete"].exists)
        XCTAssertTrue(app.descendants(matching: .any)["settings.language"].exists, "Debe poder elegir el idioma")

        app.buttons["Listo"].tap()
        XCTAssertTrue(app.buttons["Ir a los temas"].waitForExistence(timeout: 5))
    }
}
