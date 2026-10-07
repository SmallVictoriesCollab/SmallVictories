//
//  StatusUser.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 28/09/26.
//

import Foundation
import SwiftData

@Model
final class PlayerState {
    var lives: Int = 0
    var promptCount: Int = 0
    var timeMultiplier: Double = 1.0
    
    init(lives: Int = 0, promptCount: Int = 0, timeMultiplier: Double = 1.0) {
        self.lives = lives
        self.promptCount = promptCount
        self.timeMultiplier = timeMultiplier
    }
}

