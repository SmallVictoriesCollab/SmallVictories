//
//  SavedExerciseTests.swift
//  SmallVictoriesTests
//
//  Ejercicios de la IA guardados como respaldo (SavedExercise), la bolsa del banco sin rellenar
//  y la validación de lo que devuelve el modelo.
//

import Foundation
import SwiftData
import Testing
@testable import SmallVictories

@MainActor
final class SavedExerciseTests {
    private let container: ModelContainer

    init() throws {
        container = try ModelContainer(for: SavedExercise.self,
                                       configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private var context: ModelContext { container.mainContext }

    private func makeExercise(question: String = "¿Qué imprime este código?") -> Exercise {
        Exercise(question: question, codeSnippet: "print(1)", correctAnswer: "1",
                 wrongAnswers: ["0", "2", "Nada"], hint: "pista", explanation: "explicación")
    }

    @discardableResult
    private func save(topicId: String = "ciclos", prompt: String = "for-in", correct: Bool = true,
                      timesShown: Int = 1, question: String = "q") -> SavedExercise {
        let saved = SavedExercise(makeExercise(question: question), topicId: topicId, prompt: prompt,
                                  answeredCorrectly: correct)
        saved.timesShown = timesShown
        context.insert(saved)
        return saved
    }

    // MARK: - Guardar

    @Test func savingKeepsTheCorrectAndWrongAnswers() {
        let exercise = makeExercise()
        #expect(exercise.correctAnswer == "1")
        #expect(Set(exercise.wrongAnswers) == ["0", "2", "Nada"])

        let restored = SavedExercise(exercise, topicId: "ciclos", prompt: "for-in", answeredCorrectly: false).exercise
        #expect(restored.options[restored.correctOptionIndex] == "1")
        #expect(Set(restored.options) == Set(exercise.options))
        #expect(restored.question == exercise.question)
    }

    // MARK: - Respaldo

    @Test func fallbackOnlyUsesTheSameExercise() {
        save(topicId: "ciclos", prompt: "while", question: "otro ejercicio")
        save(topicId: "condicionales", prompt: "for-in", question: "otro tema")
        let mine = save(topicId: "ciclos", prompt: "for-in", question: "el mío")

        #expect(SavedExercise.fallback(topicId: "ciclos", prompt: "for-in", in: context) === mine)
        #expect(SavedExercise.fallback(topicId: "ciclos", prompt: "repeat", in: context) == nil)
    }

    @Test func fallbackPrefersWrongAnswersThenLeastShown() {
        save(correct: true, timesShown: 1, question: "bien")
        let wrongOften = save(correct: false, timesShown: 5, question: "mal, muchas veces")
        let wrongOnce = save(correct: false, timesShown: 2, question: "mal, pocas veces")

        #expect(SavedExercise.fallback(topicId: "ciclos", prompt: "for-in", in: context) === wrongOnce)
        wrongOnce.answeredCorrectly = true
        #expect(SavedExercise.fallback(topicId: "ciclos", prompt: "for-in", in: context) === wrongOften)
    }

    // MARK: - Banco sin rellenar

    private func pool(size: Int) -> BankExercise {
        BankExercise(id: "pool", title: "pool", docChunk: nil, variants: (1...size).map {
            BankVariant(id: "v\($0)", question: "q", codeSnippet: nil, correctAnswer: "a",
                        wrongAnswers: ["b", "c"], hint: "h", explanation: "e")
        })
    }

    @Test func pickerWithoutRefillStopsWhenTheBagIsEmpty() {
        let picker = QuestionPicker()
        let exercise = pool(size: 3)
        let firstRound = (0..<3).compactMap { _ in picker.next(from: exercise, refill: false)?.id }
        #expect(Set(firstRound).count == 3)
        #expect(picker.next(from: exercise, refill: false) == nil)
        // Con refill (lo normal) la bolsa vuelve a empezar.
        #expect(picker.next(from: exercise) != nil)
    }

    // MARK: - Validación de lo que genera la IA

    @Test func singleCharacterAnswersAreValidButALoneLetterIsNot() {
        #expect(makeExercise().isValid)  // la correcta es "1"
        let letter = Exercise(question: "¿Cuál es correcta?", codeSnippet: "", correctAnswer: "C",
                              wrongAnswers: ["A", "B", "D"], hint: "", explanation: "")
        #expect(!letter.isValid)
    }

    @Test func questionWithTheWholeExerciseInsideIsInvalid() {
        #expect(makeExercise().isValid)
        #expect(!makeExercise(question: "¿Qué imprime?\n```swift\nprint(1)\n```").isValid)
        #expect(!makeExercise(question: String(repeating: "a", count: 301)).isValid)
    }
}
