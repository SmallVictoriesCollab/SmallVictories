//
//  StudyMode.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 11/10/26.
//

import Foundation

/// Condición del experimento. Lo único que cambia entre modos es quién decide el orden:
/// premios, vidas, tiempo y prompts son iguales en los dos.
enum StudyMode: String, CaseIterable, Identifiable {
    /// A: la app decide. Ejercicios uno por uno y temas en orden.
    case linear
    /// B: el alumno decide. Todo está abierto.
    case autonomy

    static let storageKey = "studyMode"
    /// El estudio empieza con la fase A; el investigador cambia a B desde el panel oculto.
    static let initial = StudyMode.linear

    var id: Self { self }

    var label: String {
        switch self {
        case .linear:   String(localized: "A · Lineal")
        case .autonomy: String(localized: "B · Autonomía")
        }
    }

    /// Si el alumno puede abrir este ejercicio. En lineal: ya completado (repaso) o el siguiente.
    func canOpen(_ prompt: String, in topic: TopicModels, boost: TopicBoost?) -> Bool {
        switch self {
        case .autonomy:
            return true
        case .linear:
            guard let index = topic.linearOrder.firstIndex(of: prompt) else { return false }
            return topic.linearOrder[..<index].allSatisfy { boost?.isCompleted($0) == true }
        }
    }

    /// Si el alumno puede abrir este tema. En lineal: hay que vencer al jefe de los anteriores.
    func canOpen(_ topic: TopicModels, in topics: [TopicModels], boosts: [TopicBoost]) -> Bool {
        switch self {
        case .autonomy:
            return true
        case .linear:
            guard let index = topics.firstIndex(of: topic) else { return false }
            return topics[..<index].allSatisfy { previous in
                boosts.first { $0.topicId == previous.id }?.bossDefeated == true
            }
        }
    }
}

extension TopicModels {
    /// Orden fijo del modo lineal: fáciles → intermedios → difíciles, como están en topics.json.
    var linearOrder: [String] { listQuestionEasy + listQuestionMedium + listQuestionHard }

    /// Primer ejercicio sin completar en el orden lineal; nil si el tema está terminado.
    func nextPrompt(after boost: TopicBoost?) -> String? {
        linearOrder.first { boost?.isCompleted($0) != true }
    }
}

extension TopicBoost {
    func isCompleted(_ prompt: String) -> Bool {
        completedEasy.contains(prompt) || completedMedium.contains(prompt) || completedHard.contains(prompt)
    }
}
