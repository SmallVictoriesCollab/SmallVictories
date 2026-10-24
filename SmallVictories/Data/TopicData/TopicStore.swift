//
//  TopicStore.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 30/09/26.
//

import Foundation

/// Todos los temas salen de question_bank.json. Cada modo del estudio ve un bloque distinto, así el progreso
/// de una fase no afecta a la otra (TopicBoost se guarda por id de tema y los ids no se repiten entre bloques).
enum TopicStore {
    static let bank = load("question_bank")
    /// Modo A (lineal).
    static let linear = topics(inBlock: block(for: .linear))
    /// Modo B (autonomía).
    static let autonomy = topics(inBlock: block(for: .autonomy))
    /// Los dos bloques juntos, para buscar por id.
    static let all = linear + autonomy

    /// Qué bloque ve cada modo. Para contrabalancear (B→A) basta con cambiar estos números.
    static func block(for mode: StudyMode) -> Int {
        switch mode {
        case .linear:   1
        case .autonomy: 2
        }
    }

    static func topics(for mode: StudyMode) -> [TopicModels] {
        switch mode {
        case .linear:   linear
        case .autonomy: autonomy
        }
    }

    static func topicById(id: String) -> TopicModels? {
        all.first { $0.id == id }
    }

    /// Ejercicio del banco al que corresponde un prompt (su título) dentro del tema.
    static func bankExercise(topicId: String, prompt: String) -> BankExercise? {
        bank.first { $0.id == topicId }?.exercises.first { $0.title == prompt }
    }

    /// Título que ve el alumno: `displayTitle` si el ejercicio lo tiene, si no el prompt.
    static func displayTitle(topicId: String, prompt: String) -> String {
        bankExercise(topicId: topicId, prompt: prompt)?.displayTitle ?? prompt.sentenceCased
    }

    private static func topics(inBlock block: Int) -> [TopicModels] {
        bank.filter { $0.block == block }.map(\.topicModel)
    }

    private static func load(_ name: String) -> [BankTopic] {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json") else {
            print("No se encontró \(name).json en el bundle")
            return []
        }
        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode([BankTopic].self, from: data)
        } catch {
            print("Error leyendo \(name).json:", error)
            return []
        }
    }
}
