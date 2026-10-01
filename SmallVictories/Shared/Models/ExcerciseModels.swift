//
//  Excercise.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 28/09/26.
//

import SwiftData
import Foundation

@Model
final class ExcerciseModels {
    var id: String
    var question: String
    var typeQuestion: String
    var answer: String
    var hint: String
    var timesUsed: Int
    var time: Int
    var createdAt: Date

    
    init(id: String, question: String, typeQuestion: String, answer: String, hint: String, timesUsed: Int, time: Int, createdAt: Date) {
        self.id = id
        self.question = question
        self.typeQuestion = typeQuestion
        self.answer = answer
        self.hint = hint
        self.timesUsed = timesUsed
        self.time = time
        self.createdAt = createdAt
    }
}
