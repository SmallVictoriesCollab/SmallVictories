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
    /// El estudio empieza con la fase A; pasa a B en `StudyConfig.phaseBStart` o desde el panel oculto.
    static let initial = StudyMode.linear

    /// Ya se pasó a la fase B por fecha. Se hace una sola vez, para que después el panel pueda corregirlo.
    static let phaseBAppliedKey = "phaseBApplied"

    /// Pasa a la fase B si ya llegó `start`, una sola vez. true si cambió el modo (hay que volver a
    /// mostrar el tutorial); false si no ha llegado la fecha, ya se aplicó o ya estaba en B.
    static func applyPhaseBStart(_ start: Date? = StudyConfig.phaseBStartDate, now: Date = .now,
                                 defaults: UserDefaults = .standard) -> Bool {
        // Los tests de UI eligen el modo con `-studyMode`.
        guard !ProcessInfo.processInfo.arguments.contains("-uiTesting"),
              let start, now >= start, !defaults.bool(forKey: phaseBAppliedKey) else { return false }
        defaults.set(true, forKey: phaseBAppliedKey)
        guard defaults.string(forKey: storageKey) != StudyMode.autonomy.rawValue else { return false }
        defaults.set(StudyMode.autonomy.rawValue, forKey: storageKey)
        return true
    }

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
