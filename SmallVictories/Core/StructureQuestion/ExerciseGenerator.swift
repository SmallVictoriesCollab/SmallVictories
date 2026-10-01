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
    @Guide(description: "Enunciado del ejercicio en español, claro y corto")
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
    case modelUnavailable(String)

    var errorDescription: String? {
        switch self {
        case .modelUnavailable(let reason): "Apple Intelligence no está disponible: \(reason)"
        }
    }
}

/// RAG: busca contexto en VectorIndex y se lo pasa al modelo on-device.
struct ExerciseGenerator {
    var index: VectorIndex = .shared

    func generate(topic: TopicModels, prompt: String) async throws -> GeneratedExercise {
        if case .unavailable(let reason) = SystemLanguageModel.default.availability {
            throw ExerciseGeneratorError.modelUnavailable(String(describing: reason))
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
}
