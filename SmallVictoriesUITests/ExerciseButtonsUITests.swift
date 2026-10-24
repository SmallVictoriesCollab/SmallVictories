//
//  ExerciseButtonsUITests.swift
//  SmallVictoriesUITests
//
//  Botones al responder: "Reintentar" tras perder en un difícil y "Salir" en fáciles e intermedios.
//  `-sampleExercise` usa un ejercicio fijo (correcta: "1, 2 y 3"; "1 y 2" es incorrecta).
//

import XCTest

final class ExerciseButtonsUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    private func launch() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(es)", "-AppleLocale", "es_MX", "-uiTesting", "-consentVersion", "1",
                                "-sampleExercise", "-hasSeenTutorial", "YES", "-studyMode", "autonomy"]
        app.launch()
        app.buttons["Ir a los temas"].tap()
        let topic = app.buttons["topic.opcionales"]
        XCTAssertTrue(topic.waitForExistence(timeout: 5))
        topic.tap()
        return app
    }

    /// Sin power-ups hay una sola vida: fallar es derrota y "Reintentar" empieza una ronda nueva.
    @MainActor
    func testHardDefeatCanBeRetried() {
        let app = launch()
        app.buttons["predecir la salida combinando if let, guard let y ??"].tap()

        let wrong = app.buttons["1 y 2"]
        XCTAssertTrue(wrong.waitForExistence(timeout: 5))
        wrong.tap()

        let retry = app.buttons["Reintentar"]
        XCTAssertTrue(retry.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Salir"].exists)
        retry.tap()

        // Ronda nueva: sin resultado en pantalla y otra vez en la pregunta 1 de 3.
        XCTAssertTrue(app.buttons["1, 2 y 3"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["Incorrecto"].exists)
        XCTAssertFalse(retry.exists)
        XCTAssertTrue(app.staticTexts["1/3"].exists)

        // Tras ganar o a media ronda no hay "Salir": solo tras la derrota.
        app.buttons["1, 2 y 3"].tap()
        XCTAssertTrue(app.buttons["Siguiente pregunta"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Salir"].exists)
    }

    @MainActor
    func testEasyExerciseCanExitToTheTopic() {
        let app = launch()
        let easy = app.buttons["qué significa Int? y nil"]
        XCTAssertTrue(easy.waitForExistence(timeout: 5))
        easy.tap()

        app.buttons["1, 2 y 3"].tap()
        let exit = app.buttons["Salir"]
        XCTAssertTrue(exit.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Otro ejercicio"].exists)
        // La pantalla baja sola hasta el resultado: los botones quedan a la vista sin desplazarse.
        let visible = expectation(for: NSPredicate(format: "isHittable == true"), evaluatedWith: exit)
        wait(for: [visible], timeout: 5)
        exit.tap()

        XCTAssertTrue(easy.waitForExistence(timeout: 5), "Debe volver a la lista del tema")
    }
}
