//
//  StudyModeTests.swift
//  SmallVictoriesTests
//
//  Reglas de cada condición del estudio: A (lineal) decide el orden, B (autonomía) deja todo abierto.
//

import Foundation
import SwiftData
import Testing
@testable import SmallVictories

@MainActor
final class StudyModeTests {
    private let container: ModelContainer
    private let boost: TopicBoost

    private let topic = TopicModels(
        id: "t1", difficultRate: 1, title: "Tema 1", descriptionTopic: "",
        listQuestionEasy: ["e1", "e2"],
        listQuestionMedium: ["m1", "m2"],
        listQuestionHard: ["h1", "h2"],
        status: false)

    private let topics = ["t1", "t2", "t3"].map {
        TopicModels(id: $0, difficultRate: 1, title: $0, descriptionTopic: "",
                    listQuestionEasy: ["e"], listQuestionMedium: ["m"], listQuestionHard: ["h"], status: false)
    }

    init() throws {
        container = try ModelContainer(for: TopicBoost.self, PlayerState.self,
                                       configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        boost = TopicBoost.forTopic(topic.id, in: container.mainContext)
    }

    /// Prompts del tema que se pueden abrir en ese modo.
    private func openPrompts(_ mode: StudyMode, boost: TopicBoost? = nil) -> [String] {
        topic.linearOrder.filter { mode.canOpen($0, in: topic, boost: boost ?? self.boost) }
    }

    private func openTopics(_ mode: StudyMode, boosts: [TopicBoost]) -> [String] {
        topics.filter { mode.canOpen($0, in: topics, boosts: boosts) }.map(\.id)
    }

    private func defeatedBoss(_ topicId: String) -> TopicBoost {
        let boost = TopicBoost.forTopic(topicId, in: container.mainContext)
        boost.bossDefeated = true
        return boost
    }

    // MARK: - Orden lineal

    @Test func linearOrderIsEasyThenMediumThenHard() {
        #expect(topic.linearOrder == ["e1", "e2", "m1", "m2", "h1", "h2"])
    }

    @Test func nextPromptFollowsTheLinearOrder() {
        #expect(topic.nextPrompt(after: nil) == "e1")
        #expect(topic.nextPrompt(after: boost) == "e1")
        boost.completedEasy = ["e1", "e2"]
        #expect(topic.nextPrompt(after: boost) == "m1")
        boost.completedMedium = ["m1", "m2"]
        boost.completedHard = ["h1"]
        #expect(topic.nextPrompt(after: boost) == "h2")
        boost.completedHard = ["h1", "h2"]
        #expect(topic.nextPrompt(after: boost) == nil)
    }

    @Test func isCompletedLooksInEveryDifficulty() {
        boost.completedEasy = ["e1"]
        boost.completedMedium = ["m1"]
        boost.completedHard = ["h1"]
        #expect(boost.isCompleted("e1") && boost.isCompleted("m1") && boost.isCompleted("h1"))
        #expect(!boost.isCompleted("e2"))
    }

    // MARK: - A: ejercicios uno por uno

    @Test func linearStartsWithOnlyTheFirstEasyOpen() {
        #expect(openPrompts(.linear) == ["e1"])
    }

    @Test func linearWithoutProgressStillOpensTheFirstEasy() {
        #expect(StudyMode.linear.canOpen("e1", in: topic, boost: nil))
        #expect(!StudyMode.linear.canOpen("e2", in: topic, boost: nil))
    }

    @Test func linearOpensTheNextExerciseAndKeepsCompletedOnesForReview() {
        boost.completedEasy = ["e1"]
        #expect(openPrompts(.linear) == ["e1", "e2"])
    }

    @Test func linearOpensMediumsOnlyAfterAllEasies() {
        boost.completedEasy = ["e1"]
        #expect(!StudyMode.linear.canOpen("m1", in: topic, boost: boost))
        boost.completedEasy = ["e1", "e2"]
        #expect(openPrompts(.linear) == ["e1", "e2", "m1"])
    }

    @Test func linearOpensTheBossOneChallengeAtATime() {
        boost.completedEasy = ["e1", "e2"]
        boost.completedMedium = ["m1", "m2"]
        #expect(openPrompts(.linear).last == "h1")
        boost.completedHard = ["h1"]
        #expect(openPrompts(.linear).last == "h2")
    }

    /// Completar algo fuera de orden (p. ej. datos de la fase B) no salta los pendientes.
    @Test func linearDoesNotSkipPendingExercises() {
        boost.completedEasy = ["e2"]
        boost.completedMedium = ["m1"]
        #expect(openPrompts(.linear) == ["e1"])
    }

    @Test func linearRejectsPromptsOutsideTheTopic() {
        #expect(!StudyMode.linear.canOpen("otro", in: topic, boost: boost))
    }

    // MARK: - A: temas en orden

    @Test func linearOpensOnlyTheFirstTopicAtStart() {
        #expect(openTopics(.linear, boosts: []) == ["t1"])
    }

    @Test func linearOpensTheNextTopicWhenTheBossIsDefeated() {
        #expect(openTopics(.linear, boosts: [defeatedBoss("t1")]) == ["t1", "t2"])
    }

    @Test func linearNeedsEveryPreviousBoss() {
        // Vencer al jefe del tema 2 sin el del tema 1 no abre el tema 3.
        #expect(openTopics(.linear, boosts: [defeatedBoss("t2")]) == ["t1"])
    }

    @Test func linearDoesNotOpenTopicsForBeatingOnlySomeChallenges() {
        let boost = TopicBoost.forTopic("t1", in: container.mainContext)
        boost.completedEasy = ["e"]
        boost.completedMedium = ["m"]
        #expect(openTopics(.linear, boosts: [boost]) == ["t1"])
    }

    // MARK: - B: autonomía

    @Test func autonomyOpensEveryExercise() {
        #expect(openPrompts(.autonomy) == topic.linearOrder)
        #expect(StudyMode.autonomy.canOpen("h2", in: topic, boost: nil))
    }

    @Test func autonomyOpensEveryTopic() {
        #expect(openTopics(.autonomy, boosts: []) == ["t1", "t2", "t3"])
    }

    // MARK: - Configuración

    @Test func studyStartsInLinearMode() {
        #expect(StudyMode.initial == .linear)
    }

    /// El valor se guarda en UserDefaults: cambiar los rawValue rompería la configuración guardada.
    @Test func rawValuesAreStable() {
        #expect(StudyMode(rawValue: "linear") == .linear)
        #expect(StudyMode(rawValue: "autonomy") == .autonomy)
    }
}
