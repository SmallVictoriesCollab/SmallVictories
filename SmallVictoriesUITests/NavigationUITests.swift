//
//  NavigationUITests.swift
//  SmallVictoriesUITests
//
//  Recorre la app como un alumno. No responde ejercicios (salen al azar del banco),
//  solo revisa la navegación y los textos.
//

import XCTest

final class NavigationUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    /// En español para buscar los textos originales, con datos en memoria (`-uiTesting`).
    /// Estos tests revisan la navegación libre, así que por defecto usan el modo B.
    private func launch(skipTutorial: Bool, mode: String = "autonomy") -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(es)", "-AppleLocale", "es_MX", "-uiTesting", "-consentVersion", "1",
                                "-studyMode", mode]
        if skipTutorial {
            app.launchArguments += ["-hasSeenTutorial", "YES"]
        }
        app.launch()
        return app
    }

    /// Los encabezados de sección pueden salir en mayúsculas o con emoji (p. ej. "Fáciles 📖").
    private func header(_ text: String, in app: XCUIApplication) -> XCUIElement {
        app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH[cd] %@", text)).firstMatch
    }

    private func openOptionalsTopic(_ app: XCUIApplication) {
        app.buttons["Ir a los temas"].tap()
        let topic = app.buttons["topic.opcionales"]
        XCTAssertTrue(topic.waitForExistence(timeout: 5))
        topic.tap()
    }

    @MainActor
    func testTopicShowsEasyMediumAndHardSections() {
        let app = launch(skipTutorial: true)
        openOptionalsTopic(app)

        XCTAssertTrue(header("Fáciles", in: app).waitForExistence(timeout: 5))
        XCTAssertTrue(header("Intermedios", in: app).exists)
        XCTAssertTrue(header("Difíciles", in: app).exists)
        XCTAssertTrue(app.buttons["guard let con salida temprana"].exists)
    }

    @MainActor
    func testMediumExerciseOpens() {
        let app = launch(skipTutorial: true)
        openOptionalsTopic(app)

        let prompt = "guard let con salida temprana"
        let row = app.buttons[prompt]
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        row.tap()

        XCTAssertTrue(app.navigationBars["Ejercicio"].waitForExistence(timeout: 5))
        // En pantalla el prompt sale con mayúscula inicial.
        XCTAssertEqual(app.staticTexts["exercise.prompt"].label, "Guard let con salida temprana")
    }

    @MainActor
    func testBonusesSayPowerUpsComeFromMediumExercises() {
        let app = launch(skipTutorial: true)
        app.buttons["Mis bonificaciones"].tap()

        let footer = app.staticTexts["Se ganan en los ejercicios intermedios y solo valen dentro de su tema."]
        XCTAssertTrue(footer.waitForExistence(timeout: 5))
    }

    /// Funciona tanto si el tutorial sale al abrir como si ya se había visto.
    @MainActor
    func testTutorialExplainsMediumAndCanBeFinished() {
        let app = launch(skipTutorial: false, mode: "linear")

        let next = app.buttons["Siguiente"]
        if !next.waitForExistence(timeout: 3) {
            app.buttons["Ver tutorial"].tap()
            XCTAssertTrue(next.waitForExistence(timeout: 5))
        }

        var sawMedium = false
        var sawLinearRules = false
        let start = app.buttons["Empezar"]
        for _ in 0..<12 where !start.exists {
            sawMedium = sawMedium || app.staticTexts["Practica con los intermedios"].exists
            sawLinearRules = sawLinearRules || app.staticTexts["Sigue el camino"].exists
            next.tap()
            _ = start.waitForExistence(timeout: 1)
        }
        sawLinearRules = sawLinearRules || app.staticTexts["Sigue el camino"].exists
        XCTAssertTrue(sawMedium, "El tutorial no tiene el paso de los intermedios")
        XCTAssertTrue(sawLinearRules, "El tutorial no explica las reglas del modo lineal")

        start.tap()
        XCTAssertTrue(app.buttons["Ir a los temas"].waitForExistence(timeout: 5))
    }
}
