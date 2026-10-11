//
//  TopicDataTests.swift
//  SmallVictoriesTests
//
//  Revisa el banco de preguntas (topics.json) y la documentación (knowledge.json).
//  Si alguien edita los JSON y rompe algo, estos tests lo detectan antes del estudio.
//

import Foundation
import Testing
@testable import SmallVictories

@MainActor
struct TopicDataTests {
    private let topics = TopicStore.all

    private func knowledgeChunks() throws -> [DocChunk] {
        let url = try #require(Bundle.main.url(forResource: "knowledge", withExtension: "json"))
        return try JSONDecoder().decode([DocChunk].self, from: Data(contentsOf: url))
    }

    // MARK: - topics.json

    @Test func topicsJSONLoads() {
        // Si falta una clave (p. ej. listQuestionMedium), el decode falla y la lista queda vacía.
        #expect(!topics.isEmpty)
    }

    @Test func topicIdsAreUnique() {
        let ids = topics.map(\.id)
        #expect(Set(ids).count == ids.count)
    }

    @Test func everyTopicHasEasyMediumAndHard() {
        for topic in topics {
            #expect(!topic.listQuestionEasy.isEmpty, "\(topic.id) sin fáciles")
            #expect(!topic.listQuestionMedium.isEmpty, "\(topic.id) sin intermedios")
            #expect(!topic.listQuestionHard.isEmpty, "\(topic.id) sin difíciles")
        }
    }

    /// Un prompt repetido en dos listas tendría una dificultad ambigua.
    @Test func promptsAreUniqueWithinATopic() {
        for topic in topics {
            let all = topic.listQuestionEasy + topic.listQuestionMedium + topic.listQuestionHard
            #expect(Set(all).count == all.count, "\(topic.id) tiene prompts repetidos")
        }
    }

    @Test func everyPromptGetsTheDifficultyOfItsList() {
        for topic in topics {
            for prompt in topic.listQuestionEasy { #expect(topic.difficulty(of: prompt) == .easy, "\(prompt)") }
            for prompt in topic.listQuestionMedium { #expect(topic.difficulty(of: prompt) == .medium, "\(prompt)") }
            for prompt in topic.listQuestionHard { #expect(topic.difficulty(of: prompt) == .hard, "\(prompt)") }
        }
    }

    @Test func topicByIdFindsEveryTopic() {
        for topic in topics {
            #expect(TopicStore.topicById(id: topic.id) == topic)
        }
        #expect(TopicStore.topicById(id: "no-existe") == nil)
    }

    // MARK: - difficulty(of:)

    @Test func difficultyDependsOnTheList() {
        let topic = TopicModels(id: "t", difficultRate: 1, title: "", descriptionTopic: "",
                                listQuestionEasy: ["a"], listQuestionMedium: ["b"], listQuestionHard: ["c"],
                                status: false)
        #expect(topic.difficulty(of: "a") == .easy)
        #expect(topic.difficulty(of: "b") == .medium)
        #expect(topic.difficulty(of: "c") == .hard)
        #expect(topic.difficulty(of: "desconocido") == .easy)
    }

    // MARK: - knowledge.json y VectorIndex

    /// Sin fragmentos, la introducción de los fáciles y la documentación saldrían vacías.
    @Test func everyTopicHasDocumentation() {
        for topic in topics {
            #expect(!VectorIndex.shared.chunks(for: topic.id).isEmpty, "\(topic.id) sin documentación")
        }
    }

    @Test func everyChunkBelongsToAKnownTopic() throws {
        let topicIds = Set(topics.map(\.id))
        for chunk in try knowledgeChunks() {
            #expect(topicIds.contains(chunk.topicId), "\(chunk.id) apunta a \(chunk.topicId)")
        }
    }

    @Test func chunkIdsAreUnique() throws {
        let ids = try knowledgeChunks().map(\.id)
        #expect(Set(ids).count == ids.count)
    }

    @Test func docsShowOnlyTheTopicInJSONOrder() throws {
        let expected = try knowledgeChunks().filter { $0.topicId == "while" }.map(\.id)
        #expect(VectorIndex.shared.chunks(for: "while").map(\.id) == expected)
    }

    @Test func searchOnlyReturnsChunksOfTheTopic() {
        let results = VectorIndex.shared.search("contar con un ciclo", topicId: "for-in", topK: 2)
        #expect(!results.isEmpty)
        #expect(results.count <= 2)
        #expect(results.allSatisfy { $0.topicId == "for-in" })
    }
}
