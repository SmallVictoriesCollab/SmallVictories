//
//  StudyModeUITests.swift
//  SmallVictoriesUITests
//
//  Modo A (lineal) y el panel oculto del investigador. Cada test empieza sin progreso (`-uiTesting`).
//

import XCTest

final class StudyModeUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    /// `mode` nil: sin forzar el modo, para poder cambiarlo desde el panel.
    private func launch(mode: String?) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(es)", "-AppleLocale", "es_MX", "-uiTesting",
                                "-hasSeenTutorial", "YES"]
        if let mode {
            app.launchArguments += ["-studyMode", mode]
        }
        app.launch()
        return app
    }

    private func topicRow(_ id: String, in app: XCUIApplication) -> XCUIElement {
        app.buttons["topic.\(id)"]
    }

    private func openTopics(_ app: XCUIApplication) {
        app.buttons["Ir a los temas"].tap()
        XCTAssertTrue(topicRow("while", in: app).waitForExistence(timeout: 5))
    }

    private func selectModeInHiddenPanel(_ label: String, in app: XCUIApplication) {
        app.staticTexts["home.title"].press(forDuration: 2.5)
        let segment = app.buttons[label]
        XCTAssertTrue(segment.waitForExistence(timeout: 5), "No se abrió el panel del investigador")
        segment.tap()
        app.buttons["Listo"].tap()
        XCTAssertTrue(app.buttons["Ir a los temas"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testLinearLocksExercisesAhead() {
        let app = launch(mode: "linear")
        openTopics(app)
        topicRow("while", in: app).tap()

        let first = app.buttons["sintaxis básica de while"]
        XCTAssertTrue(first.waitForExistence(timeout: 5))
        XCTAssertTrue(first.isEnabled, "El primer fácil debe estar abierto")
        XCTAssertFalse(app.buttons["contar del 1 al 10 con while"].isEnabled)
        XCTAssertFalse(app.buttons["encontrar el error que causa un ciclo infinito en un while"].isEnabled)
        XCTAssertFalse(app.buttons["programa complejo con while y condiciones anidadas"].isEnabled)
    }

    @MainActor
    func testLinearLocksTopicsUntilTheBossIsDefeated() {
        let app = launch(mode: "linear")
        openTopics(app)

        XCTAssertTrue(topicRow("while", in: app).isEnabled)
        XCTAssertFalse(topicRow("for-in", in: app).isEnabled)
    }

    @MainActor
    func testAutonomyOpensEverything() {
        let app = launch(mode: "autonomy")
        openTopics(app)
        XCTAssertTrue(topicRow("for-in", in: app).isEnabled)

        topicRow("while", in: app).tap()
        let boss = app.buttons["programa complejo con while y condiciones anidadas"]
        XCTAssertTrue(boss.waitForExistence(timeout: 5))
        XCTAssertTrue(boss.isEnabled, "En autonomía se puede ir directo al jefe")
    }

    @MainActor
    func testHiddenPanelSwitchesBetweenModes() {
        let app = launch(mode: nil)

        selectModeInHiddenPanel("A · Lineal", in: app)
        openTopics(app)
        XCTAssertFalse(topicRow("for-in", in: app).isEnabled)
        app.navigationBars.buttons.firstMatch.tap()

        selectModeInHiddenPanel("B · Autonomía", in: app)
        openTopics(app)
        XCTAssertTrue(topicRow("for-in", in: app).isEnabled)
    }
}
