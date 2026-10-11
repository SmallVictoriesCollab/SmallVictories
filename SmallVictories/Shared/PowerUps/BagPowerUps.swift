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

/// Recompensas de hito: se ganan al vencer a un jefe y valen para todo el curso (PlayerState).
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

    private let localBag: PowerUpBag<LocalPowerUp>
    private let milestoneBag: PowerUpBag<MilestoneReward>

    /// `defaults` se puede cambiar en los tests para no tocar las bolsas reales de la app.
    init(defaults: UserDefaults = .standard) {
        localBag = PowerUpBag(key: "bag.localPowerUps", defaults: defaults)
        milestoneBag = PowerUpBag(key: "bag.milestoneRewards", defaults: defaults)
    }

    /// Llamar al completar un reto medio por primera vez.
    @discardableResult
    func grantLocal(to boost: TopicBoost) -> LocalPowerUp {
        let powerUp = localBag.next()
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

    /// Deja todo como recién instalado: progreso de temas, recompensas permanentes y bolsas.
    func resetAll(player: PlayerState?, in context: ModelContext) {
        // Uno por uno y no con delete(model:): el borrado masivo solo ve lo que ya está guardado,
        // así que el progreso pendiente de autoguardado sobrevivía al reinicio.
        for boost in (try? context.fetch(FetchDescriptor<TopicBoost>())) ?? [] {
            context.delete(boost)
        }
        player?.lives = 0
        player?.promptCount = 0
        player?.timeMultiplier = 1.0
        localBag.reset()
        milestoneBag.reset()
        try? context.save()
    }
}
