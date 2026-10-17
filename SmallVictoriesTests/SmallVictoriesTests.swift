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
}
