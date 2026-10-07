//
//  BagPoweruUps.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 28/09/26.
//

import Foundation
import SwiftData

/// Ayudas locales: se ganan en retos fáciles y solo valen para el tema (TopicBoost).
enum LocalPowerUp: CaseIterable {
    case life
    case time
    case guide
    case docs
}

/// Recompensas de hito: se ganan al vencer a un jefe y valen para todo el curso (PlayerState).
enum MilestoneReward: CaseIterable {
    case lives
    case timeMulti
    case aiPrompts
}

/// Bolsa al azar: reparte todos los casos antes de repetir alguno.
struct PowerUpBag<Item: CaseIterable> {
    private var remaining: [Item] = []

    mutating func next() -> Item {
        if remaining.isEmpty {
            remaining = Array(Item.allCases).shuffled()
        }
        return remaining.removeLast()
    }
}

extension LocalPowerUp {
    var label: String {
        switch self {
        case .life:  "+1 vida en este tema"
        case .time:  "+30 s en este tema"
        case .guide: "+1 prompt de IA en este tema"
        case .docs:  "Documentación desbloqueada"
        }
    }
}

extension MilestoneReward {
    var label: String {
        switch self {
        case .lives:     "+1 vida permanente"
        case .timeMulti: "+10 % de tiempo permanente"
        case .aiPrompts: "+1 prompt de IA permanente"
        }
    }
}

extension TopicBoost {
    func apply(_ powerUp: LocalPowerUp) {
        switch powerUp {
        case .life:  extraLives += 1
        case .time:  extraSeconds += 30
        case .guide: guides += 1
        case .docs:  docsUnlocked = true
        }
    }
}

extension PlayerState {
    func apply(_ reward: MilestoneReward) {
        switch reward {
        case .lives:     lives += 1
        case .timeMulti: timeMultiplier += 0.1
        case .aiPrompts: promptCount += 1
        }
    }
}

/// Reemplaza a getUser: guarda las bolsas y aplica los premios a los modelos de SwiftData.
@MainActor
final class Rewards {
    static let shared = Rewards()

    private var localBag = PowerUpBag<LocalPowerUp>()
    private var milestoneBag = PowerUpBag<MilestoneReward>()

    /// Llamar al completar un reto fácil por primera vez.
    @discardableResult
    func grantLocal(topicId: String, in context: ModelContext) -> LocalPowerUp {
        let boost = TopicBoost.forTopic(topicId, in: context)
        var powerUp = localBag.next()
        if powerUp == .docs && boost.docsUnlocked {
            powerUp = localBag.next()
        }
        boost.apply(powerUp)
        return powerUp
    }

    /// Llamar al vencer al jefe de un tema por primera vez.
    @discardableResult
    func grantMilestone(to player: PlayerState) -> MilestoneReward {
        let reward = milestoneBag.next()
        player.apply(reward)
        return reward
    }
}
