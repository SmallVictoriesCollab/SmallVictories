//
//  SavedExercise.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 16/10/26.
//

import Foundation
import SwiftData

/// Ejercicio que generó la IA y que el alumno ya respondió (bien o mal).
/// Sirve de respaldo cuando la IA tarda demasiado o falla (ver ExcerciseView.loadExercise).
@Model
final class SavedExercise {
    var id = UUID()
    var topicId: String
    /// Título del ejercicio dentro del tema: el respaldo siempre es del mismo ejercicio.
    var prompt: String
    var question: String
    var codeSnippet: String
    var correctAnswer: String
    var wrongAnswers: [String]
    var hint: String
    var explanation: String
    /// Fragmento de knowledge.json que se mostró como introducción (solo en los fáciles).
    var introChunkId: String?
    /// Resultado de la última vez que se respondió.
    var answeredCorrectly: Bool
    var timesShown = 1
    var createdAt = Date.now

    init(_ exercise: Exercise, topicId: String, prompt: String, answeredCorrectly: Bool) {
        self.topicId = topicId
        self.prompt = prompt
        question = exercise.question
        codeSnippet = exercise.codeSnippet
        correctAnswer = exercise.correctAnswer
        wrongAnswers = exercise.wrongAnswers
        hint = exercise.hint
        explanation = exercise.explanation
        introChunkId = exercise.sources.first?.id
        self.answeredCorrectly = answeredCorrectly
    }

    /// Ejercicio listo para mostrar; las opciones se vuelven a mezclar.
    var exercise: Exercise {
        var exercise = Exercise(question: question, codeSnippet: codeSnippet, correctAnswer: correctAnswer,
                                wrongAnswers: wrongAnswers, hint: hint, explanation: explanation)
        exercise.sources = introChunkId.flatMap(VectorIndex.shared.chunk(id:)).map { [$0] } ?? []
        return exercise
    }
}

extension SavedExercise {
    /// Guardado del mismo ejercicio para usar de respaldo: primero los que el alumno contestó mal
    /// (sirven de repaso) y luego los que se han mostrado menos veces. nil si no hay ninguno.
    static func fallback(topicId: String, prompt: String, in context: ModelContext) -> SavedExercise? {
        let descriptor = FetchDescriptor<SavedExercise>(
            predicate: #Predicate { $0.topicId == topicId && $0.prompt == prompt }
        )
        let saved = (try? context.fetch(descriptor)) ?? []
        return saved.min { a, b in
            if a.answeredCorrectly != b.answeredCorrectly { return !a.answeredCorrectly }
            if a.timesShown != b.timesShown { return a.timesShown < b.timesShown }
            return a.createdAt < b.createdAt
        }
    }
}
