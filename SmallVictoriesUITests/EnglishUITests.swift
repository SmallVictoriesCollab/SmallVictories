//
//  EnglishUITests.swift
//  SmallVictoriesUITests
//
//  Un teléfono en inglés ve la interfaz y el contenido en inglés (en.lproj). Las filas de los ejercicios se
//  siguen identificando por su `title` en español, que es la clave del progreso, pero muestran el displayTitle.
//

import XCTest

final class EnglishUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testEnglishPhoneSeesEnglishContent() {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(en)", "-AppleLocale", "en_US", "-uiTesting", "-consentVersion", "1",
                                "-hasSeenTutorial", "YES", "-studyMode", "autonomy"]
        app.launch()

        let topics = app.buttons["Go to topics"]
        XCTAssertTrue(topics.waitForExistence(timeout: 5))
        topics.tap()
        let topic = app.buttons["topic.opcionales"]
        XCTAssertTrue(topic.waitForExistence(timeout: 5))
        XCTAssertTrue(topic.label.contains("Optionals"), "Título del tema en inglés: \(topic.label)")
        topic.tap()

        let row = app.buttons["guard let con salida temprana"]
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        XCTAssertTrue(row.label.contains("Guard let with an early exit"), "Fila en inglés: \(row.label)")
        row.tap()

        XCTAssertTrue(app.navigationBars["Exercise"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["exercise.prompt"].label, "Guard let with an early exit")
        // El ejercicio sale de la IA (en inglés) o, si no responde en 20 s (ExcerciseView.generationLimit),
        // de en.lproj/question_bank.json. En los dos casos no debe quedar texto en español.
        XCTAssertTrue(app.buttons["Show hint"].waitForExistence(timeout: 40))
        let spanish = app.staticTexts.matching(NSPredicate(format: "label CONTAINS '¿' OR label CONTAINS[c] 'imprime'"))
        XCTAssertEqual(spanish.count, 0, "Quedó texto en español: \(spanish.allElementsBoundByIndex.map(\.label))")
    }

    /// El selector de Configuración guarda el idioma y se aplica al volver a abrir la app.
    /// Sin `-AppleLanguages` en el relanzamiento, para que mande lo que se eligió; al final vuelve al del teléfono.
    @MainActor
    func testChoosingEnglishInSettingsAppliesOnNextLaunch() {
        let common = ["-uiTesting", "-consentVersion", "1", "-hasSeenTutorial", "YES", "-studyMode", "autonomy"]
        let app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(es)", "-AppleLocale", "es_MX"] + common
        app.launch()
        choose("English", in: app, settingsDone: "Listo")

        app.terminate()
        app.launchArguments = common
        app.launch()
        XCTAssertTrue(app.buttons["Go to topics"].waitForExistence(timeout: 5), "Debe abrir en inglés")

        // Deja el simulador como estaba.
        choose("Phone language", in: app, settingsDone: "Done")
    }

    private func choose(_ option: String, in app: XCUIApplication, settingsDone: String) {
        let settings = app.buttons["home.settings"]
        XCTAssertTrue(settings.waitForExistence(timeout: 5))
        settings.tap()
        let picker = app.buttons["settings.language"]
        XCTAssertTrue(picker.waitForExistence(timeout: 5))
        picker.tap()
        let item = app.buttons[option]
        XCTAssertTrue(item.waitForExistence(timeout: 5), "Falta la opción \(option)")
        item.tap()
        app.buttons[settingsDone].tap()
    }
}
