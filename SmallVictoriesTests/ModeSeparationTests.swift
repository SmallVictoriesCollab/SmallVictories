//
//  ModeSeparationTests.swift
//  SmallVictoriesTests
//
//  Lo que se gana en un modo del estudio no debe ayudar en el otro:
//  recompensas permanentes (PlayerState) y bolsas de premios van por separado.
//  (Que los temas no se compartan lo revisa TopicDataTests.modesDoNotShareTopics.)
//

import Foundation
import SwiftData
import Testing
@testable import SmallVictories

@MainActor
final class ModeSeparationTests {
    private let container: ModelContainer
    private let defaultsName = "ModeSeparationTests.\(UUID().uuidString)"
    private let rewards: Rewards

    init() throws {
        container = try ModelContainer(for: TopicBoost.self, PlayerState.self,
                                       configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        rewards = Rewards(defaults: try #require(UserDefaults(suiteName: defaultsName)))
    }

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: defaultsName)
    }

    private var context: ModelContext { container.mainContext }

    private func player(_ mode: StudyMode) -> PlayerState {
        PlayerState.forMode(mode, in: context)
    }

    /// Cuántas recompensas permanentes tiene el jugador.
    private func milestones(_ player: PlayerState) -> Int {
        player.lives + player.promptCount + Int(((player.timeMultiplier - 1) * 10).rounded())
    }

    // MARK: - Un PlayerState por modo

    @Test func eachModeHasItsOwnPlayer() throws {
        #expect(player(.linear) === player(.linear))
        #expect(player(.linear) !== player(.autonomy))
        #expect(player(.linear).mode == .linear)
        #expect(player(.autonomy).mode == .autonomy)
        #expect(try context.fetchCount(FetchDescriptor<PlayerState>()) == 2)
    }

    /// Los datos de antes de separar por modo (sin modeRaw) quedan en la fase A.
    @Test func oldPlayerDataBelongsToLinear() {
        #expect(PlayerState().mode == .linear)
        let corrupted = PlayerState()
        corrupted.modeRaw = "desconocido"
        #expect(corrupted.mode == StudyMode.initial)
    }

    @Test func bossRewardInOneModeDoesNotHelpTheOther() {
        let topic = TopicModels(id: "t", difficultRate: 1, title: "", descriptionTopic: "",
                                listQuestionEasy: ["e"], listQuestionMedium: ["m"], listQuestionHard: ["h"],
                                status: false)
        let boost = TopicBoost.forTopic(topic.id, in: context)

        let outcome = rewards.recordCorrect(prompt: "h", topic: topic, boost: boost, player: player(.linear))

        guard case .bossDefeated = outcome else {
            Issue.record("Se esperaba vencer al jefe, llegó \(outcome)")
            return
        }
        #expect(milestones(player(.linear)) == 1)
        #expect(milestones(player(.autonomy)) == 0)
    }

    // MARK: - Bolsas por modo

    /// Aunque en A ya salieron 2 de las 3 recompensas del jefe, B empieza con la bolsa llena.
    @Test func milestoneBagsAreIndependent() {
        rewards.grantMilestone(to: player(.linear))
        rewards.grantMilestone(to: player(.linear))

        let autonomy = player(.autonomy)
        for _ in MilestoneReward.allCases { rewards.grantMilestone(to: autonomy) }
        #expect(autonomy.lives == 1)
        #expect(autonomy.promptCount == 1)
        #expect(abs(autonomy.timeMultiplier - 1.1) < 0.0001)
    }

    @Test func localPowerUpBagsAreIndependent() {
        let linearBoost = TopicBoost.forTopic("if-else", in: context)
        rewards.grantLocal(to: linearBoost, mode: .linear)
        rewards.grantLocal(to: linearBoost, mode: .linear)

        let autonomyBoost = TopicBoost.forTopic("while", in: context)
        for _ in LocalPowerUp.allCases { rewards.grantLocal(to: autonomyBoost, mode: .autonomy) }
        #expect(autonomyBoost.extraLives == 1)
        #expect(autonomyBoost.extraSeconds == 30)
        #expect(autonomyBoost.guides == 1)
    }
}
