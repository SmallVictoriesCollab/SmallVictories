//
//  ExerciseGenerator.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 01/10/26.
//

import Foundation
import FoundationModels

@Generable
struct GeneratedExercise {
    @Guide(description: "Solo el enunciado de la pregunta en español, claro y corto. NO incluyas las opciones ni letras como A) o B), y no escribas código aquí")
    var question: String

    @Guide(description: "Fragmento de código Swift relacionado con la pregunta. Cadena vacía si no hace falta")
    var codeSnippet: String

    @Guide(description: "El texto completo de la única respuesta correcta, sin letra ni número delante. Nunca escribas solo una letra como 'C'")
    var correctAnswer: String

    @Guide(description: "Textos completos de respuestas claramente incorrectas pero creíbles, sin letra ni número delante, distintas entre sí y de la correcta", .count(3))
    var wrongAnswers: [String]

    @Guide(description: "Pista breve que ayude sin revelar la respuesta")
    var hint: String

    @Guide(description: "Explicación de por qué la respuesta correcta es correcta")
    var explanation: String
}

/// Ejercicio listo para mostrar: la IA no decide la posición de la correcta,
/// las opciones se mezclan aquí una sola vez para evitar el sesgo de posición.
struct Exercise {
    let question: String
    let codeSnippet: String
    let options: [String]
    let correctOptionIndex: Int
    let hint: String
    let explanation: String
    /// false si el modelo no siguió el formato (p. ej. la correcta es solo "C"); el generador lo reintenta.
    let isValid: Bool
    /// Fragmentos de knowledge.json usados para generarlo; el primero es la introducción de los fáciles.
    var sources: [DocChunk] = []

    init(question: String, codeSnippet: String, correctAnswer: String, wrongAnswers: [String],
         hint: String, explanation: String) {
        let correct = Self.removingLetterPrefix(correctAnswer)

        // Quita incorrectas repetidas o iguales a la correcta, para que solo haya una opción válida.
        var seen: Set<String> = [Self.normalized(correct)]
        let uniqueWrong = wrongAnswers
            .map(Self.removingLetterPrefix)
            .filter { !$0.isEmpty && seen.insert(Self.normalized($0)).inserted }

        let options = ([correct] + uniqueWrong).shuffled()
        self.question = question
        self.codeSnippet = codeSnippet
        self.options = options
        self.correctOptionIndex = options.firstIndex(of: correct) ?? 0
        self.hint = hint
        self.explanation = explanation
        self.isValid = correct.count > 1
            && uniqueWrong.count >= 2
            && !Self.listsOptions(question)
    }

    init(_ generated: GeneratedExercise) {
        self.init(question: generated.question, codeSnippet: generated.codeSnippet,
                  correctAnswer: generated.correctAnswer, wrongAnswers: generated.wrongAnswers,
                  hint: generated.hint, explanation: generated.explanation)
    }

    private static func normalized(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    /// "B) repeat { … }" → "repeat { … }". El punto o los dos puntos exigen un espacio después
    /// para no romper código como "a.count".
    private static func removingLetterPrefix(_ text: String) -> String {
        text.replacing(/^\s*[A-Da-d](\)|[.:]\s)\s*/, with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Detecta enunciados que listan las opciones, como "… A) while … B) repeat …".
    private static func listsOptions(_ question: String) -> Bool {
        question.matches(of: /\b[A-D]\)/).count >= 2
    }
}

enum ExerciseGeneratorError: LocalizedError {
    case modelUnavailable(SystemLanguageModel.Availability.UnavailableReason)

    var errorDescription: String? {
        switch self {
        case .modelUnavailable(.deviceNotEligible):
            String(localized: "Este dispositivo no es compatible con Apple Intelligence.")
        case .modelUnavailable(.appleIntelligenceNotEnabled):
            String(localized: "Apple Intelligence está desactivado. Actívalo en Ajustes > Apple Intelligence y Siri (en el simulador: en los Ajustes del Mac).")
        case .modelUnavailable(.modelNotReady):
            String(localized: "El modelo de Apple Intelligence todavía se está descargando. Espera unos minutos y reintenta.")
        case .modelUnavailable(let reason):
            String(localized: "Apple Intelligence no está disponible: \(String(describing: reason))")
        }
    }
}

/// RAG: busca contexto en VectorIndex y se lo pasa al modelo on-device.
struct ExerciseGenerator {
    var index: VectorIndex = .shared

    func generate(topic: TopicModels, prompt: String) async throws -> Exercise {
        if case .unavailable(let reason) = SystemLanguageModel.default.availability {
            throw ExerciseGeneratorError.modelUnavailable(reason)
        }

        // 1. Retrieval
        let sources = index.search(prompt, topicId: topic.id, topK: 3)
        let context = sources
            .map(\.text)
            .joined(separator: "\n---\n")

        // 2. Augmented prompt
        let instructions = """
            Eres un tutor de Swift para principiantes que habla español.
            Crea ejercicios de opción múltiple basados SOLO en la información del CONTEXTO.
            El código debe ser Swift válido. No inventes funciones que no aparezcan en el contexto.
            Solo UNA opción puede ser correcta: cada incorrecta debe tener un error claro de sintaxis o de lógica.
            Las opciones van solo en correctAnswer y wrongAnswers, nunca dentro de la pregunta.
            """

        let request = """
            CONTEXTO:
            \(context)

            TEMA: \(topic.title) — \(topic.descriptionTopic)
            Crea un ejercicio sobre: \(prompt)
            """

        // 3. Generation: si el modelo devuelve un ejercicio mal formado, se reintenta con una sesión nueva.
        func attempt() async throws -> Exercise {
            let session = LanguageModelSession(instructions: instructions)
            return Exercise(try await session.respond(to: request, generating: GeneratedExercise.self).content)
        }

        var exercise = try await attempt()
        var attempts = 1
        while !exercise.isValid && attempts < Self.maxAttempts {
            exercise = try await attempt()
            attempts += 1
        }
        exercise.sources = sources
        return exercise
    }

    private static let maxAttempts = 3

    /// Prompt de IA (power-up): responde la duda del alumno sin revelar la opción correcta.
    func answerDoubt(_ doubt: String, about exercise: Exercise, topic: TopicModels) async throws -> String {
        if case .unavailable(let reason) = SystemLanguageModel.default.availability {
            throw ExerciseGeneratorError.modelUnavailable(reason)
        }

        let context = index.search(doubt, topicId: topic.id, topK: 3)
            .map(\.text)
            .joined(separator: "\n---\n")

        let session = LanguageModelSession(instructions: """
            Eres un tutor de Swift para principiantes que habla español.
            El alumno está resolviendo un ejercicio y te hace una pregunta.
            Responde en 2 o 3 frases usando el CONTEXTO para que razone por sí mismo.
            NUNCA digas cuál opción es la correcta ni cuál es incorrecta.
            """)

        let request = """
            CONTEXTO:
            \(context)

            EJERCICIO: \(exercise.question)
            \(exercise.codeSnippet)
            OPCIONES: \(exercise.options.joined(separator: " | "))

            PREGUNTA DEL ALUMNO: \(doubt)
            """

        return try await session.respond(to: request).content
    }
}
