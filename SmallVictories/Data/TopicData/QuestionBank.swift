//
//  QuestionBank.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 13/10/26.
//

import Foundation

/// Formato de question_bank.json: cada ejercicio tiene una bolsa de variantes ya escritas y revisadas,
/// así todos los alumnos ven preguntas equivalentes (antes las generaba la IA y cada uno veía otra distinta).
struct BankTopic: Decodable {
    let id: String
    /// Bloque del estudio: cada modo ve un bloque distinto (TopicStore.block(for:)).
    let block: Int
    let title: String
    let descriptionTopic: String
    let easy: [BankExercise]
    let medium: [BankExercise]
    let hard: [BankExercise]

    var exercises: [BankExercise] { easy + medium + hard }

    /// El resto de la app (TopicView, StudyMode, Rewards) sigue usando los títulos como "prompts".
    var topicModel: TopicModels {
        TopicModels(id: id, difficultRate: block, title: title, descriptionTopic: descriptionTopic,
                    listQuestionEasy: easy.map(\.title), listQuestionMedium: medium.map(\.title),
                    listQuestionHard: hard.map(\.title), status: false)
    }
}

struct BankExercise: Decodable {
    let id: String
    /// Clave del ejercicio: el progreso se guarda con él y la IA lo recibe como prompt. No cambiarlo.
    let title: String
    /// Lo que ve el alumno, cuando `title` revelaría la respuesta. nil = se muestra `title`.
    var displayTitle: String?
    /// Fragmento de knowledge.json que se muestra como introducción (solo en los fáciles).
    let docChunk: String?
    let variants: [BankVariant]
}

struct BankVariant: Decodable {
    let id: String
    let question: String
    let codeSnippet: String?
    let correctAnswer: String
    let wrongAnswers: [String]
    let hint: String
    let explanation: String
}

extension Exercise {
    init(_ variant: BankVariant) {
        self.init(question: variant.question, codeSnippet: variant.codeSnippet ?? "",
                  correctAnswer: variant.correctAnswer, wrongAnswers: variant.wrongAnswers,
                  hint: variant.hint, explanation: variant.explanation)
    }
}

/// Saca variantes al azar sin repetir: una variante no vuelve a salir hasta agotar la bolsa del ejercicio.
/// Así, al reintentar (p. ej. al perder una vida en el jefe) siempre sale una pregunta nueva.
final class QuestionPicker {
    static let shared = QuestionPicker()

    private var bags: [String: [BankVariant]] = [:]
    private var lastShown: [String: String] = [:]

    /// Siguiente ejercicio de un prompt del tema, con su introducción si tiene una. nil si no tiene variantes.
    /// Con `refill: false` también es nil cuando ya salieron todas las variantes de la bolsa.
    func nextExercise(topicId: String, prompt: String, refill: Bool = true) -> Exercise? {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-sampleExercise") {
            return .sample(sources: Array(VectorIndex.shared.chunks(for: topicId).prefix(1)))
        }
        #endif
        guard let bankExercise = TopicStore.bankExercise(topicId: topicId, prompt: prompt),
              let variant = next(from: bankExercise, refill: refill) else { return nil }
        var exercise = Exercise(variant)
        exercise.sources = bankExercise.docChunk.flatMap(VectorIndex.shared.chunk(id:)).map { [$0] } ?? []
        return exercise
    }

    func next(from exercise: BankExercise, refill: Bool = true) -> BankVariant? {
        var bag = bags[exercise.id] ?? []
        if bag.isEmpty {
            // La bolsa ya se vació una vez: sin refill no queda ninguna variante nueva.
            if !refill && bags[exercise.id] != nil { return nil }
            bag = exercise.variants.shuffled()
            // Al rellenar la bolsa, que no salga dos veces seguidas la misma variante.
            if bag.count > 1, bag.last?.id == lastShown[exercise.id] {
                bag.swapAt(0, bag.count - 1)
            }
        }
        guard let variant = bag.popLast() else { return nil }
        bags[exercise.id] = bag
        lastShown[exercise.id] = variant.id
        return variant
    }
}
