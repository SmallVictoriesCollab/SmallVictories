//
//  ProgressTests.swift
//  SmallVictoriesTests
//
//  Reglas de premios al acertar (Rewards.recordCorrect):
//  fáciles → documentación, intermedios → power-ups, difíciles → recompensa permanente y jefe.
//

import Foundation
import SwiftData
import Testing
@testable import SmallVictories

@MainActor
final class ProgressTests {
    private let container: ModelContainer
    private let defaultsName = "ProgressTests.\(UUID().uuidString)"
    private let rewards: Rewards
    private let boost: TopicBoost
    private let player: PlayerState

    private let topic = TopicModels(
        id: "test", difficultRate: 1, title: "Tema de prueba", descriptionTopic: "",
        listQuestionEasy: ["e1", "e2", "e3"],
        listQuestionMedium: ["m1", "m2"],
        listQuestionHard: ["h1", "h2"],
        status: false)

    // Swift Testing crea una instancia nueva por test: cada uno empieza sin progreso.
    init() throws {
        container = try ModelContainer(for: TopicBoost.self, PlayerState.self,
                                       configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        rewards = Rewards(defaults: try #require(UserDefaults(suiteName: defaultsName)))
        boost = TopicBoost.forTopic(topic.id, in: container.mainContext)
        player = PlayerState()
        container.mainContext.insert(player)
    }

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: defaultsName)
    }

    @discardableResult
    private func correct(_ prompt: String) -> ProgressOutcome {
        rewards.recordCorrect(prompt: prompt, topic: topic, boost: boost, player: player)
    }

    /// Cuántos power-ups locales tiene el tema (cada .time suma 30 s).
    private var localPowerUps: Int { boost.extraLives + boost.extraSeconds / 30 + boost.guides }

    /// Cuántas recompensas permanentes tiene el jugador.
    private var milestones: Int {
        player.lives + player.promptCount + Int(((player.timeMultiplier - 1) * 10).rounded())
    }

    // MARK: - Fáciles

    @Test func easyGivesProgressButNoPowerUp() {
        #expect(correct("e1") == .easyProgress(done: 1, total: 3))
        #expect(localPowerUps == 0)
        #expect(!boost.docsUnlocked)
    }

    @Test func completingAllEasiesUnlocksDocs() {
        #expect(correct("e1") == .easyProgress(done: 1, total: 3))
        #expect(correct("e2") == .easyProgress(done: 2, total: 3))
        #expect(correct("e3") == .docsUnlocked)
        #expect(boost.docsUnlocked)
        #expect(localPowerUps == 0)
    }

    @Test func easyOrderDoesNotMatter() {
        correct("e3")
        correct("e1")
        #expect(correct("e2") == .docsUnlocked)
    }

    @Test func repeatingAnEasyDoesNotCountTwice() {
        correct("e1")
        #expect(correct("e1") == .easyProgress(done: 1, total: 3))
        #expect(boost.completedEasy == ["e1"])
    }

    @Test func afterUnlockingDocsEasiesShowNothing() {
        ["e1", "e2", "e3"].forEach { correct($0) }
        #expect(correct("e1") == .none)
        #expect(boost.docsUnlocked)
    }

    /// Si se cambia topics.json, los prompts viejos guardados no deben contar.
    @Test func removedEasyPromptsDoNotCount() {
        boost.completedEasy = ["prompt que ya no existe", "e1"]
        #expect(correct("e2") == .easyProgress(done: 2, total: 3))
    }

    /// Progreso de antes del cambio: fáciles completos pero docs sin desbloquear.
    @Test func oldProgressUnlocksDocsOnNextEasy() {
        boost.completedEasy = ["e1", "e2", "e3"]
        #expect(correct("e1") == .docsUnlocked)
    }

    // MARK: - Intermedios

    @Test func firstMediumGrantsOnePowerUp() throws {
        let outcome = correct("m1")
        guard case .powerUp(let powerUp) = outcome else {
            Issue.record("Se esperaba un power-up, llegó \(outcome)")
            return
        }
        #expect(localPowerUps == 1)
        #expect(boost.completedMedium == ["m1"])
        // El power-up que se anuncia es el que se aplicó.
        switch powerUp {
        case .life:  #expect(boost.extraLives == 1)
        case .time:  #expect(boost.extraSeconds == 30)
        case .guide: #expect(boost.guides == 1)
        }
    }

    @Test func repeatingAMediumGivesNothing() {
        correct("m1")
        #expect(correct("m1") == .none)
        #expect(localPowerUps == 1)
    }

    @Test func eachMediumGrantsItsOwnPowerUp() {
        correct("m1")
        correct("m2")
        #expect(localPowerUps == 2)
    }

    @Test func mediumsDoNotUnlockDocsNorCountAsEasies() {
        correct("m1")
        correct("m2")
        #expect(!boost.docsUnlocked)
        #expect(boost.completedEasy.isEmpty)
    }

    // MARK: - Difíciles (jefe)

    @Test func eachHardGrantsAPermanentReward() {
        guard case .bossProgress(_, beaten: 1, total: 2) = correct("h1") else {
            Issue.record("Se esperaba progreso del jefe con recompensa")
            return
        }
        #expect(!boost.bossDefeated)
        #expect(milestones == 1)
    }

    @Test func repeatingAHardGivesNothing() {
        correct("h1")
        #expect(correct("h1") == .none)
        #expect(milestones == 1)
    }

    @Test func beatingAllHardsDefeatsTheBossOnce() {
        correct("h1")
        guard case .bossDefeated = correct("h2") else {
            Issue.record("Se esperaba vencer al jefe")
            return
        }
        #expect(boost.bossDefeated)
        // Una por cada difícil: el jefe no da una extra.
        #expect(milestones == 2)

        // Repetir un difícil ya no da otra recompensa permanente.
        #expect(correct("h1") == .none)
        #expect(milestones == 2)
    }

    @Test func removedHardPromptsDoNotCount() {
        boost.completedHard = ["un difícil que ya no está en el banco"]
        guard case .bossProgress(_, beaten: 1, total: 2) = correct("h1") else {
            Issue.record("Se esperaba 1/2")
            return
        }
    }

    @Test func hardsGiveNoLocalPowerUps() {
        correct("h1")
        correct("h2")
        #expect(localPowerUps == 0)
        #expect(!boost.docsUnlocked)
    }

    // MARK: - Mensajes

    @Test func everyOutcomeExceptNoneHasAMessage() {
        #expect(ProgressOutcome.none.message == nil)
        let outcomes: [ProgressOutcome] = [
            .easyProgress(done: 2, total: 3), .docsUnlocked, .powerUp(.life),
            .bossProgress(.lives, beaten: 1, total: 2), .bossDefeated(.lives),
        ]
        for outcome in outcomes {
            #expect(outcome.message?.isEmpty == false, "\(outcome)")
        }
        #expect(ProgressOutcome.easyProgress(done: 2, total: 3).message?.contains("2/3") == true)
    }
}
