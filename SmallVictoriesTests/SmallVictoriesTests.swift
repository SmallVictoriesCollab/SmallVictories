//
//  SmallVictoriesTests.swift
//  SmallVictoriesTests
//
//  Created by Enrique Antonio Pires Rodríguez on 02/09/26.
//

import Testing
@testable import SmallVictories

struct ExerciseShuffleTests {

    private func makeExercise(correct: String = "let", wrong: [String] = ["var", "const", "set"]) -> Exercise {
        Exercise(question: "¿Cómo declaras una constante?", codeSnippet: "",
                 correctAnswer: correct, wrongAnswers: wrong,
                 hint: "", explanation: "")
    }

    @Test func correctIndexPointsToCorrectAnswer() {
        // Se repite porque la mezcla es aleatoria.
        for _ in 0..<50 {
            let exercise = makeExercise()
            #expect(exercise.options.count == 4)
            #expect(exercise.options[exercise.correctOptionIndex] == "let")
        }
    }

    @Test func correctAnswerAppearsInDifferentPositions() {
        let positions = Set((0..<100).map { _ in makeExercise().correctOptionIndex })
        #expect(positions.count > 1)
    }

    @Test func removesDuplicatesAndCopiesOfCorrectAnswer() {
        let exercise = makeExercise(correct: "let", wrong: ["var", " Let ", "var"])
        #expect(exercise.options.sorted() == ["let", "var"])
        #expect(exercise.options[exercise.correctOptionIndex] == "let")
    }

    @Test func removesLetterPrefixesButKeepsCode() {
        let exercise = makeExercise(correct: "C) while n < 5 { print(n) }",
                                    wrong: ["A) while n > 5", "b. repeat { } while n > 5", "a.count"])
        #expect(exercise.options[exercise.correctOptionIndex] == "while n < 5 { print(n) }")
        #expect(exercise.options.contains("while n > 5"))
        #expect(exercise.options.contains("repeat { } while n > 5"))
        #expect(exercise.options.contains("a.count"))
        #expect(exercise.isValid)
    }

    /// El caso real que salió: opciones dentro de la pregunta y la correcta era solo "C".
    @Test func rejectsMalformedExercise() {
        let letterOnly = makeExercise(correct: "C", wrong: ["B) repeat { print(n) } while n > 5", "A) while n > 5 { print(n) }", "D) while n <= 5 { print(n) }"])
        #expect(!letterOnly.isValid)

        let optionsInQuestion = Exercise(
            question: "¿Cuál es la sintaxis? A) while n > 5 B) repeat { } while n > 5",
            codeSnippet: "", correctAnswer: "while n < 5 { }", wrongAnswers: ["x", "y", "z"],
            hint: "", explanation: "")
        #expect(!optionsInQuestion.isValid)

        #expect(makeExercise().isValid)
    }
}
