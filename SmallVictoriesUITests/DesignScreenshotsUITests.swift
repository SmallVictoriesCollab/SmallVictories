//
//  DesignScreenshotsUITests.swift
//  SmallVictoriesUITests
//
//  No revisa nada: recorre las pantallas principales y guarda una captura de cada una
//  como adjunto del resultado del test, para revisar el diseño.
//

import XCTest

final class DesignScreenshotsUITests: XCTestCase {

    private func snap(_ name: String, _ app: XCUIApplication) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    /// `-sampleExercise` usa un ejercicio fijo en vez del banco al azar (solo en builds de desarrollo).
    private func launch(mode: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(es)", "-AppleLocale", "es_MX", "-uiTesting", "-consentVersion", "1",
                                "-sampleExercise", "-hasSeenTutorial", "YES", "-studyMode", mode]
        app.launch()
        return app
    }

    @MainActor
    func testTourAutonomy() {
        let app = launch(mode: "autonomy")
        _ = app.buttons["Ir a los temas"].waitForExistence(timeout: 5)
        snap("1-inicio", app)

        app.buttons["Ir a los temas"].tap()
        _ = app.buttons["topic.opcionales"].waitForExistence(timeout: 5)
        snap("2-temas", app)

        app.buttons["topic.opcionales"].tap()
        _ = app.buttons["qué significa Int? y nil"].waitForExistence(timeout: 5)
        snap("3-tema", app)

        app.buttons["qué significa Int? y nil"].tap()
        _ = app.buttons["1, 2 y 3"].waitForExistence(timeout: 5)
        snap("4-ejercicio-facil", app)

        app.buttons["1, 2 y 3"].tap()
        sleep(1)
        app.swipeUp()
        snap("5-correcto", app)

        app.navigationBars.buttons.firstMatch.tap()
        app.buttons["predecir la salida combinando if let, guard let y ??"].tap()
        _ = app.buttons["1 y 2"].waitForExistence(timeout: 5)
        snap("6-ejercicio-dificil", app)

        app.buttons["1 y 2"].tap()
        sleep(1)
        app.swipeUp()
        snap("7-incorrecto", app)
    }

    @MainActor
    func testTourLinearAndBonuses() {
        let app = launch(mode: "linear")
        app.buttons["Ir a los temas"].tap()
        _ = app.buttons["topic.constantes"].waitForExistence(timeout: 5)
        snap("8-temas-lineal", app)

        app.buttons["topic.constantes"].tap()
        _ = app.buttons["let vs var: cuál se puede cambiar"].waitForExistence(timeout: 5)
        snap("9-tema-lineal", app)

        app.navigationBars.buttons.firstMatch.tap()
        app.navigationBars.buttons.firstMatch.tap()
        app.buttons["Mis bonificaciones"].tap()
        sleep(1)
        snap("10-bonificaciones", app)
    }

    @MainActor
    func testTourConsent() {
        let app = XCUIApplication()
        // Sin `-consentVersion`: arranca en el consentimiento.
        app.launchArguments += ["-AppleLanguages", "(es)", "-AppleLocale", "es_MX", "-uiTesting"]
        app.launch()
        _ = app.buttons["consent.accept"].waitForExistence(timeout: 5)
        snap("0-consentimiento", app)

        app.swipeUp()
        app.buttons["consent.read"].tap()
        snap("0b-consentimiento-final", app)

        app.buttons["consent.decline"].tap()
        _ = app.buttons["consent.review"].waitForExistence(timeout: 5)
        snap("0c-consentimiento-rechazado", app)
    }

    @MainActor
    func testTourTutorial() {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(es)", "-AppleLocale", "es_MX", "-uiTesting", "-consentVersion", "1",
                                "-studyMode", "linear"]
        app.launch()
        if !app.buttons["Siguiente"].waitForExistence(timeout: 3) {
            app.buttons["Ver tutorial"].tap()
        }
        _ = app.buttons["Siguiente"].waitForExistence(timeout: 5)
        snap("11-tutorial", app)
    }
}
