//
//  TopicModels.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 28/09/26.
//

import Foundation

struct TopicModels: Identifiable, Codable, Hashable {
    var id: String
    var difficultRate: Int
    var title: String
    var descriptionTopic: String
    var listQuestionEasy: [String]
    var listQuestionMedium: [String]
    var listQuestionHard: [String]
    var status: Bool
}

/// Los valores coinciden con el check de `attempts.difficulty` en Supabase.
enum Difficulty: String {
    case easy
    case medium
    case hard
}

extension TopicModels {
    /// Dificultad de un prompt según la lista del tema en la que aparece.
    func difficulty(of prompt: String) -> Difficulty {
        if listQuestionHard.contains(prompt) { return .hard }
        if listQuestionMedium.contains(prompt) { return .medium }
        return .easy
    }
}
