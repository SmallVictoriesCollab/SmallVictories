//
//  StatusUser.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 28/09/26.
//

import Foundation
import SwiftData

/// Recompensas permanentes (las que dan los difíciles). Hay una por modo del estudio,
/// así lo ganado en la fase A no ayuda en la fase B.
@Model
final class PlayerState {
    /// rawValue de StudyMode. Los datos de antes de separar por modo quedan en "linear".
    var modeRaw: String = "linear"
    var lives: Int = 0
    var promptCount: Int = 0
    var timeMultiplier: Double = 1.0

    var mode: StudyMode { StudyMode(rawValue: modeRaw) ?? .initial }

    init(mode: StudyMode = .initial, lives: Int = 0, promptCount: Int = 0, timeMultiplier: Double = 1.0) {
        self.modeRaw = mode.rawValue
        self.lives = lives
        self.promptCount = promptCount
        self.timeMultiplier = timeMultiplier
    }
}

extension PlayerState {
    /// Devuelve las recompensas del modo, o las crea si todavía no existen.
    static func forMode(_ mode: StudyMode, in context: ModelContext) -> PlayerState {
        let raw = mode.rawValue
        let descriptor = FetchDescriptor<PlayerState>(
            predicate: #Predicate { $0.modeRaw == raw }
        )
        if let existing = try? context.fetch(descriptor).first {
            return existing
        }
        let new = PlayerState(mode: mode)
        context.insert(new)
        return new
    }
}

