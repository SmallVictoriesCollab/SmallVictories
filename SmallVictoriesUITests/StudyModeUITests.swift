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
    /// `-sampleExercise` usa un ejercicio fijo (correcta: "1, 2 y 3") en vez del banco al azar.
    private func launch(mode: String?) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(es)", "-AppleLocale", "es_MX", "-uiTesting", "-consentVersion", "1",
                                "-sampleExercise", "-hasSeenTutorial", "YES"]
        if let mode {
            app.launchArguments += ["-studyMode", mode]
        }
        app.launch()
        return app
    }

    private func topicRow(_ id: String, in app: XCUIApplication) -> XCUIElement {
        app.buttons["topic.\(id)"]
    }

    /// Cada modo tiene su propio bloque: A (lineal) empieza con constantes, B (autonomía) con opcionales.
    private func openTopics(_ app: XCUIApplication, firstTopic: String) {
        app.buttons["Ir a los temas"].tap()
        XCTAssertTrue(topicRow(firstTopic, in: app).waitForExistence(timeout: 5))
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
        openTopics(app, firstTopic: "constantes")
        topicRow("constantes", in: app).tap()

        let first = app.buttons["let vs var: cuál se puede cambiar"]
        XCTAssertTrue(first.waitForExistence(timeout: 5))
        XCTAssertTrue(first.isEnabled, "El primer fácil debe estar abierto")
        XCTAssertFalse(app.buttons["inferencia de tipos: qué tipo tiene let x = 3.5"].isEnabled)
        XCTAssertFalse(app.buttons["encontrar el error al reasignar una constante"].isEnabled)
        XCTAssertFalse(app.buttons["predecir el valor final tras +=, -=, *=, / y %"].isEnabled)
    }

    @MainActor
    func testLinearLocksTopicsUntilTheBossIsDefeated() {
        let app = launch(mode: "linear")
        openTopics(app, firstTopic: "constantes")

        XCTAssertTrue(topicRow("constantes", in: app).isEnabled)
        XCTAssertFalse(topicRow("condicionales", in: app).isEnabled)
        // Los temas del modo B no aparecen en el modo A.
        XCTAssertFalse(topicRow("opcionales", in: app).exists)
    }

    @MainActor
    func testAutonomyOpensEverything() {
        let app = launch(mode: "autonomy")
        openTopics(app, firstTopic: "opcionales")
        XCTAssertTrue(topicRow("funciones", in: app).isEnabled)
        XCTAssertFalse(topicRow("constantes", in: app).exists)

        topicRow("opcionales", in: app).tap()
        let boss = app.buttons["predecir la salida combinando if let, guard let y ??"]
        XCTAssertTrue(boss.waitForExistence(timeout: 5))
        XCTAssertTrue(boss.isEnabled, "En autonomía se puede ir directo al jefe")
    }

    /// El ID del participante y "Restablecer" están en el panel oculto, no a la vista del alumno.
    @MainActor
    func testHiddenPanelHasTheIdAndTheReset() {
        let app = launch(mode: "linear")
        app.buttons["Mis bonificaciones"].tap()
        XCTAssertTrue(app.navigationBars["Mis bonificaciones"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Restablecer estadísticas"].exists)
        app.navigationBars.buttons.firstMatch.tap()

        app.staticTexts["home.title"].press(forDuration: 2.5)
        XCTAssertTrue(app.staticTexts["researcher.id"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Restablecer estadísticas"].exists)
    }

    @MainActor
    func testHiddenPanelSwitchesBetweenModes() {
        let app = launch(mode: nil)

        selectModeInHiddenPanel("A · Lineal", in: app)
        openTopics(app, firstTopic: "constantes")
        XCTAssertFalse(topicRow("condicionales", in: app).isEnabled)
        app.navigationBars.buttons.firstMatch.tap()

        selectModeInHiddenPanel("B · Autonomía", in: app)
        openTopics(app, firstTopic: "opcionales")
        XCTAssertTrue(topicRow("funciones", in: app).isEnabled)
    }

    /// Recorrido completo del modo A: "Siguiente ejercicio" sigue el orden fijo, terminar los fáciles
    /// desbloquea la documentación y el primer intermedio da un power-up.
    @MainActor
    func testLinearFlowUnlocksDocsAndGivesPowerUps() {
        let app = launch(mode: "linear")
        openTopics(app, firstTopic: "constantes")
        topicRow("constantes", in: app).tap()
        app.buttons["let vs var: cuál se puede cambiar"].tap()

        let correct = app.buttons["1, 2 y 3"]
        let next = app.buttons["Siguiente ejercicio"]

        /// Espera a que la pantalla muestre ese ejercicio (al cambiar hay una animación).
        func waitForExercise(_ expected: String) {
            let shown = app.staticTexts.matching(
                NSPredicate(format: "identifier == 'exercise.prompt' AND label == %@", expected)).firstMatch
            XCTAssertTrue(shown.waitForExistence(timeout: 5), "No se abrió: \(expected)")
            XCTAssertTrue(correct.waitForExistence(timeout: 5))
        }

        let easies = ["Let vs var: cuál se puede cambiar", "Inferencia de tipos: qué tipo tiene let x = 3.5",
                      "Interpolación de strings con \\(…)"]
        for (index, expected) in easies.enumerated() {
            waitForExercise(expected)
            XCTAssertFalse(app.buttons["Documentación"].exists, "La documentación se abre al terminar los fáciles")
            correct.tap()
            if index < easies.count - 1 { next.tap() }
        }

        let unlocked = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Documentación desbloqueada'"))
        XCTAssertTrue(unlocked.firstMatch.waitForExistence(timeout: 5))
        app.buttons["Documentación"].tap()
        XCTAssertTrue(app.navigationBars["Documentación: Constantes, variables y tipos"].waitForExistence(timeout: 5))
        app.buttons["Cerrar"].tap()

        next.tap()
        // Este ejercicio muestra su displayTitle (el título original revelaría la respuesta).
        waitForExercise("Encuentra la línea que no compila")
        correct.tap()
        let powerUp = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Power-up:'"))
        XCTAssertTrue(powerUp.firstMatch.waitForExistence(timeout: 5))
    }
}
