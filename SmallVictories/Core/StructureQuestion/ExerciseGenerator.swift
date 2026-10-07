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
    @Guide(description: "Enunciado del ejercicio en español, claro y corto, no crees código, en el siguiente guide lo harás")
    var question: String

    @Guide(description: "Fragmento de código Swift relacionado con la pregunta. Cadena vacía si no hace falta")
    var codeSnippet: String

    @Guide(description: "Opciones de respuesta, solo una es correcta", .count(3))
    var options: [String]

    @Guide(description: "Índice de la opción correcta dentro de options", .range(0...2))
    var correctOptionIndex: Int

    @Guide(description: "Pista breve que ayude sin revelar la respuesta")
    var hint: String

    @Guide(description: "Explicación de por qué la respuesta correcta es correcta")
    var explanation: String
}

enum ExerciseGeneratorError: LocalizedError {
    case modelUnavailable(SystemLanguageModel.Availability.UnavailableReason)

    var errorDescription: String? {
        switch self {
        case .modelUnavailable(.deviceNotEligible):
            "Este dispositivo no es compatible con Apple Intelligence."
        case .modelUnavailable(.appleIntelligenceNotEnabled):
            "Apple Intelligence está desactivado. Actívalo en Ajustes > Apple Intelligence y Siri (en el simulador: en los Ajustes del Mac)."
        case .modelUnavailable(.modelNotReady):
            "El modelo de Apple Intelligence todavía se está descargando. Espera unos minutos y reintenta."
        case .modelUnavailable(let reason):
            "Apple Intelligence no está disponible: \(reason)"
        }
    }
}

/// RAG: busca contexto en VectorIndex y se lo pasa al modelo on-device.
struct ExerciseGenerator {
    var index: VectorIndex = .shared

    func generate(topic: TopicModels, prompt: String) async throws -> GeneratedExercise {
        if case .unavailable(let reason) = SystemLanguageModel.default.availability {
            throw ExerciseGeneratorError.modelUnavailable(reason)
        }

        // 1. Retrieval
        let context = index.search(prompt, topicId: topic.id, topK: 3)
            .map(\.text)
            .joined(separator: "\n---\n")

        // 2. Augmented prompt
        let session = LanguageModelSession(instructions: """
            Eres un tutor de Swift para principiantes que habla español.
            Crea ejercicios de opción múltiple basados SOLO en la información del CONTEXTO.
            El código debe ser Swift válido. No inventes funciones que no aparezcan en el contexto.
            """)

        let request = """
            CONTEXTO:
            \(context)

            TEMA: \(topic.title) — \(topic.descriptionTopic)
            Crea un ejercicio sobre: \(prompt)
            """

        // 3. Generation
        return try await session.respond(to: request, generating: GeneratedExercise.self).content
    }

    /// Prompt de IA (power-up): responde la duda del alumno sin revelar la opción correcta.
    func answerDoubt(_ doubt: String, about exercise: GeneratedExercise, topic: TopicModels) async throws -> String {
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
