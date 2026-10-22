//
//  TopicBoostModel.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 02/10/26.
//

import Foundation
import SwiftData

@Model
final class TopicBoost {
    #Unique<TopicBoost>([\.topicId])

    var topicId: String
    var extraLives: Int = 0
    var extraSeconds: Int = 0
    var guides: Int = 0
    var docsUnlocked: Bool = false

    // Progreso: para dar cada recompensa solo la primera vez.
    var completedEasy: [String] = []
    var completedMedium: [String] = []
    var completedHard: [String] = []
    var bossDefeated: Bool = false

    init(topicId: String) { self.topicId = topicId }
}

extension TopicBoost {
    /// Devuelve el TopicBoost del tema, o lo crea si todavía no existe.
    static func forTopic(_ topicId: String, in context: ModelContext) -> TopicBoost {
        let descriptor = FetchDescriptor<TopicBoost>(
            predicate: #Predicate { $0.topicId == topicId }
        )
        if let existing = try? context.fetch(descriptor).first {
            return existing
        }
        let new = TopicBoost(topicId: topicId)
        context.insert(new)
        return new
    }

    /// Difíciles del tema ya superados. Ignora los que ya no están en el banco de preguntas.
    func hardBeaten(in topic: TopicModels) -> Int {
        topic.listQuestionHard.filter(completedHard.contains).count
    }
}
