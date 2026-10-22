//
//  BagPoweruUps.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 28/09/26.
//

import Foundation
import SwiftData

/// Ayudas locales: se ganan en retos medios y solo valen para el tema (TopicBoost).
/// La documentación no está aquí: se desbloquea al completar todos los fáciles.
enum LocalPowerUp: String, CaseIterable {
    case life
    case time
    case guide
}

/// Recompensas permanentes: se ganan al superar cada difícil por primera vez y valen para todos los temas del modo (PlayerState).
enum MilestoneReward: String, CaseIterable {
    case lives
    case timeMulti
    case aiPrompts
}

/// Bolsa al azar: reparte todos los casos antes de repetir alguno.
/// Lo que queda en la bolsa se guarda en UserDefaults para que no se reinicie al cerrar la app.
struct PowerUpBag<Item: CaseIterable & RawRepresentable> where Item.RawValue == String {
    let key: String
    var defaults: UserDefaults = .standard

    func next() -> Item {
        var remaining = (defaults.stringArray(forKey: key) ?? []).compactMap(Item.init(rawValue:))
        if remaining.isEmpty {
            remaining = Array(Item.allCases).shuffled()
        }
        let item = remaining.removeLast()
        defaults.set(remaining.map(\.rawValue), forKey: key)
        return item
    }

    /// Vacía la bolsa (útil al cambiar de participante).
    func reset() {
        defaults.removeObject(forKey: key)
    }
}

extension LocalPowerUp {
    var label: String {
        switch self {
        case .life:  String(localized: "+1 vida en este tema")
        case .time:  String(localized: "+30 s en este tema")
        case .guide: String(localized: "+1 prompt de IA en este tema")
        }
    }
}

extension MilestoneReward {
    var label: String {
        switch self {
        case .lives:     String(localized: "+1 vida permanente")
        case .timeMulti: String(localized: "+\(10) % de tiempo permanente")
        case .aiPrompts: String(localized: "+1 prompt de IA permanente")
        }
    }
}

extension TopicBoost {
    func apply(_ powerUp: LocalPowerUp) {
        switch powerUp {
        case .life:  extraLives += 1
        case .time:  extraSeconds += 30
        case .guide: guides += 1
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

    private let defaults: UserDefaults

    /// `defaults` se puede cambiar en los tests para no tocar las bolsas reales de la app.
    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    // Una bolsa por modo: el orden de los premios de una fase no depende de la otra.
    private func localBag(_ mode: StudyMode) -> PowerUpBag<LocalPowerUp> {
        PowerUpBag(key: "bag.localPowerUps.\(mode.rawValue)", defaults: defaults)
    }

    private func milestoneBag(_ mode: StudyMode) -> PowerUpBag<MilestoneReward> {
        PowerUpBag(key: "bag.milestoneRewards.\(mode.rawValue)", defaults: defaults)
    }

    /// Llamar al completar un reto medio por primera vez.
    @discardableResult
    func grantLocal(to boost: TopicBoost, mode: StudyMode) -> LocalPowerUp {
        let powerUp = localBag(mode).next()
        boost.apply(powerUp)
        return powerUp
    }

    /// Llamar al superar un difícil por primera vez. Usa la bolsa del modo del jugador.
    @discardableResult
    func grantMilestone(to player: PlayerState) -> MilestoneReward {
        let reward = milestoneBag(player.mode).next()
        player.apply(reward)
        return reward
    }

    /// Deja todo como recién instalado en los dos modos: progreso de temas, recompensas permanentes y bolsas.
    func resetAll(in context: ModelContext) {
        // Uno por uno y no con delete(model:): el borrado masivo solo ve lo que ya está guardado,
        // así que el progreso pendiente de autoguardado sobrevivía al reinicio.
        for boost in (try? context.fetch(FetchDescriptor<TopicBoost>())) ?? [] {
            context.delete(boost)
        }
        for player in (try? context.fetch(FetchDescriptor<PlayerState>())) ?? [] {
            player.lives = 0
            player.promptCount = 0
            player.timeMultiplier = 1.0
        }
        for mode in StudyMode.allCases {
            localBag(mode).reset()
            milestoneBag(mode).reset()
        }
        try? context.save()
    }
}
