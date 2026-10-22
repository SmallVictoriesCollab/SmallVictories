//
//  ProgressOutcome.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 11/10/26.
//

import Foundation

/// Qué pasó al acertar un ejercicio. La vista solo lo convierte en mensaje,
/// así la lógica de premios se puede probar sin la interfaz.
enum ProgressOutcome: Equatable {
    /// Ya estaba completado: no hay nada nuevo que mostrar.
    case none
    case easyProgress(done: Int, total: Int)
    case docsUnlocked
    case powerUp(LocalPowerUp)
    /// Un difícil superado por primera vez (todavía quedan otros para vencer al jefe).
    case bossProgress(MilestoneReward, beaten: Int, total: Int)
    /// El último difícil del tema: su recompensa permanente y el jefe vencido.
    case bossDefeated(MilestoneReward)

    var symbol: String {
        switch self {
        case .none:           "checkmark"
        case .easyProgress:   "book"
        case .docsUnlocked:   "book.fill"
        case .powerUp:        "gift.fill"
        case .bossProgress:   "flame.fill"
        case .bossDefeated:   "crown.fill"
        }
    }

    var message: String? {
        switch self {
        case .none:
            nil
        case .easyProgress(let done, let total):
            String(localized: "Introducción (\(done)/\(total))")
        case .docsUnlocked:
            String(localized: "📖 ¡Documentación desbloqueada! Ábrela desde cualquier ejercicio del tema")
        case .powerUp(let powerUp):
            String(localized: "Power-up: \(powerUp.label)")
        case .bossProgress(let reward, let beaten, let total):
            String(localized: "Reto superado (\(beaten)/\(total)) · \(reward.label)")
        case .bossDefeated(let reward):
            String(localized: "¡Jefe vencido! 🏆 \(reward.label)")
        }
    }
}

extension Rewards {
    /// Registra un acierto y entrega el premio que toque según la dificultad:
    /// - Fácil: sin power-up; completar todos los fáciles desbloquea la documentación.
    /// - Intermedio: un power-up del tema la primera vez.
    /// - Difícil: una recompensa permanente la primera vez; superarlos todos vence al jefe.
    /// `player` son las recompensas del modo actual; su modo decide qué bolsas se usan.
    func recordCorrect(prompt: String, topic: TopicModels, boost: TopicBoost,
                       player: PlayerState) -> ProgressOutcome {
        switch topic.difficulty(of: prompt) {
        case .easy:
            if !boost.completedEasy.contains(prompt) {
                boost.completedEasy.append(prompt)
            }
            guard !boost.docsUnlocked else { return .none }
            let easyPrompts = topic.listQuestionEasy
            let done = easyPrompts.filter(boost.completedEasy.contains).count
            if done == easyPrompts.count {
                boost.docsUnlocked = true
                return .docsUnlocked
            }
            return .easyProgress(done: done, total: easyPrompts.count)

        case .medium:
            guard !boost.completedMedium.contains(prompt) else { return .none }
            boost.completedMedium.append(prompt)
            return .powerUp(grantLocal(to: boost, mode: player.mode))

        case .hard:
            guard !boost.completedHard.contains(prompt) else { return .none }
            boost.completedHard.append(prompt)
            let reward = grantMilestone(to: player)
            let beaten = boost.hardBeaten(in: topic)
            let total = topic.listQuestionHard.count
            if !boost.bossDefeated, beaten == total {
                boost.bossDefeated = true
                return .bossDefeated(reward)
            }
            return .bossProgress(reward, beaten: beaten, total: total)
        }
    }
}
