//
//  PowerUpTests.swift
//  SmallVictoriesTests
//
//  Bolsa de power-ups (PowerUpBag), cómo se aplican y el reinicio de estadísticas.
//

import Foundation
import SwiftData
import Testing
@testable import SmallVictories

@MainActor
final class PowerUpTests {
    private let defaultsName = "PowerUpTests.\(UUID().uuidString)"
    private let defaults: UserDefaults
    private let container: ModelContainer

    init() throws {
        defaults = try #require(UserDefaults(suiteName: defaultsName))
        container = try ModelContainer(for: TopicBoost.self, PlayerState.self,
                                       configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: defaultsName)
    }

    private var context: ModelContext { container.mainContext }

    private func makeBag() -> PowerUpBag<LocalPowerUp> {
        PowerUpBag(key: "bag", defaults: defaults)
    }

    // MARK: - PowerUpBag

    @Test func bagGivesEveryPowerUpBeforeRepeating() {
        let bag = makeBag()
        let count = LocalPowerUp.allCases.count
        for _ in 0..<3 {
            let round = (0..<count).map { _ in bag.next() }
            #expect(Set(round) == Set(LocalPowerUp.allCases))
        }
    }

    @Test func bagRemembersWhatIsLeftAcrossInstances() {
        let first = makeBag().next()
        let rest = [makeBag().next(), makeBag().next()]
        #expect(Set([first] + rest) == Set(LocalPowerUp.allCases))
    }

    /// Versiones anteriores guardaban "docs" en la bolsa; ahora debe ignorarse.
    @Test func bagDiscardsPowerUpsThatNoLongerExist() {
        defaults.set(["docs", "life"], forKey: "bag")
        #expect(makeBag().next() == .life)

        defaults.set(["docs"], forKey: "bag")
        let round = (0..<LocalPowerUp.allCases.count).map { _ in makeBag().next() }
        #expect(Set(round) == Set(LocalPowerUp.allCases))
    }

    @Test func docsIsNoLongerARandomPowerUp() {
        #expect(LocalPowerUp(rawValue: "docs") == nil)
        #expect(LocalPowerUp.allCases.count == 3)
    }

    @Test func resetRefillsTheBag() {
        let bag = makeBag()
        _ = bag.next()
        bag.reset()
        #expect(defaults.stringArray(forKey: "bag") == nil)
        let round = (0..<LocalPowerUp.allCases.count).map { _ in bag.next() }
        #expect(Set(round) == Set(LocalPowerUp.allCases))
    }

    @Test func milestoneBagAlsoGivesEveryRewardBeforeRepeating() {
        let bag = PowerUpBag<MilestoneReward>(key: "milestones", defaults: defaults)
        let round = (0..<MilestoneReward.allCases.count).map { _ in bag.next() }
        #expect(Set(round) == Set(MilestoneReward.allCases))
    }

    // MARK: - Aplicar premios

    @Test func localPowerUpsChangeOnlyTheirTopicBonus() {
        let boost = TopicBoost.forTopic("while", in: context)
        boost.apply(.life)
        boost.apply(.time)
        boost.apply(.guide)
        #expect(boost.extraLives == 1)
        #expect(boost.extraSeconds == 30)
        #expect(boost.guides == 1)
        #expect(!boost.docsUnlocked)
    }

    @Test func milestonesChangePlayerStats() {
        let player = PlayerState()
        context.insert(player)
        player.apply(.lives)
        player.apply(.timeMulti)
        player.apply(.aiPrompts)
        #expect(player.lives == 1)
        #expect(abs(player.timeMultiplier - 1.1) < 0.0001)
        #expect(player.promptCount == 1)
    }

    @Test func grantLocalGivesEachPowerUpOncePerRound() {
        let rewards = Rewards(defaults: defaults)
        let boost = TopicBoost.forTopic("while", in: context)
        for _ in LocalPowerUp.allCases { rewards.grantLocal(to: boost, mode: .linear) }
        #expect(boost.extraLives == 1)
        #expect(boost.extraSeconds == 30)
        #expect(boost.guides == 1)
    }

    @Test func grantMilestoneGivesEachRewardOncePerRound() {
        let rewards = Rewards(defaults: defaults)
        let player = PlayerState()
        context.insert(player)
        for _ in MilestoneReward.allCases { rewards.grantMilestone(to: player) }
        #expect(player.lives == 1)
        #expect(player.promptCount == 1)
        #expect(abs(player.timeMultiplier - 1.1) < 0.0001)
    }

    // MARK: - TopicBoost y reinicio

    @Test func forTopicReusesTheSameBoost() throws {
        let first = TopicBoost.forTopic("while", in: context)
        let second = TopicBoost.forTopic("while", in: context)
        #expect(first === second)
        #expect(try context.fetchCount(FetchDescriptor<TopicBoost>()) == 1)
    }

    @Test func resetAllClearsProgressAndBonusesOfBothModes() throws {
        let rewards = Rewards(defaults: defaults)
        let players = [PlayerState(mode: .linear, lives: 2, promptCount: 3, timeMultiplier: 1.3),
                       PlayerState(mode: .autonomy, lives: 1, promptCount: 1, timeMultiplier: 1.1)]
        players.forEach(context.insert)
        let boost = TopicBoost.forTopic("while", in: context)
        boost.completedEasy = ["e1"]
        boost.docsUnlocked = true
        rewards.grantLocal(to: boost, mode: .linear)
        rewards.grantLocal(to: boost, mode: .autonomy)

        rewards.resetAll(in: context)

        #expect(try context.fetchCount(FetchDescriptor<TopicBoost>()) == 0)
        for player in players {
            #expect(player.lives == 0, "\(player.mode)")
            #expect(player.promptCount == 0, "\(player.mode)")
            #expect(player.timeMultiplier == 1.0, "\(player.mode)")
        }
        #expect(defaults.stringArray(forKey: "bag.localPowerUps.linear") == nil)
        #expect(defaults.stringArray(forKey: "bag.localPowerUps.autonomy") == nil)

        let fresh = TopicBoost.forTopic("while", in: context)
        #expect(fresh.completedEasy.isEmpty)
        #expect(!fresh.docsUnlocked)
    }
}
