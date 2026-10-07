//
//  Route.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 27/09/26.
//

import Foundation

enum Route: Hashable{
    /*case topic(Topic.ID)
    case exercise(Exercise.ID)
    case survey(Topic.ID)
     
    case leaderboard
    case trophies
     */
    case topics
    case topicById(TopicModels.ID)
    case exercise(topicId: TopicModels.ID, prompt: String)
    case bonuses
}
