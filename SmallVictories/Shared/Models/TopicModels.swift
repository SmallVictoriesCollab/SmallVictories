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
    var listQuestionHard: [String]
    var status: Bool
}
