//
//  TopicDataTests.swift
//  SmallVictoriesTests
//
//  Revisa el banco de preguntas (question_bank.json: bloque 1 para A, bloque 2 para B)
//  y la documentación (knowledge.json).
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

    // MARK: - Temas

    @Test func topicsJSONLoads() {
        // Si falta una clave (p. ej. listQuestionMedium), el decode falla y ese banco queda vacío.
        #expect(!topics.isEmpty)
        #expect(topics.count == TopicStore.linear.count + TopicStore.autonomy.count)
    }

    @Test func topicIdsAreUnique() {
        let ids = topics.map(\.id)
        #expect(Set(ids).count == ids.count)
    }

    // MARK: - Un banco por modo

    @Test func eachModeHasItsOwnTopics() {
        #expect(!TopicStore.linear.isEmpty)
        #expect(!TopicStore.autonomy.isEmpty)
        #expect(TopicStore.topics(for: .linear) == TopicStore.linear)
        #expect(TopicStore.topics(for: .autonomy) == TopicStore.autonomy)
    }

    /// El progreso (TopicBoost) se guarda por id: un id compartido mezclaría las dos fases.
    @Test func modesDoNotShareTopics() {
        let linearIds = Set(TopicStore.linear.map(\.id))
        let autonomyIds = Set(TopicStore.autonomy.map(\.id))
        #expect(linearIds.isDisjoint(with: autonomyIds))
    }

    /// Para comparar A y B, los dos bancos deben pedir la misma cantidad de trabajo.
    @Test func bothModesHaveTheSameAmountOfExercises() {
        func counts(_ bank: [TopicModels]) -> [Int] {
            [bank.map(\.listQuestionEasy.count).reduce(0, +),
             bank.map(\.listQuestionMedium.count).reduce(0, +),
             bank.map(\.listQuestionHard.count).reduce(0, +)]
        }
        #expect(TopicStore.linear.count == TopicStore.autonomy.count, "Mismo número de temas")
        #expect(counts(TopicStore.linear) == counts(TopicStore.autonomy), "Fáciles/intermedios/difíciles")
    }

    @Test func topicByIdSearchesBothModes() {
        #expect(TopicStore.topicById(id: "constantes") != nil)
        #expect(TopicStore.topicById(id: "opcionales") != nil)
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

    // MARK: - question_bank.json

    private var bankExercises: [BankExercise] { TopicStore.bank.flatMap(\.exercises) }

    @Test func eachModeSeesOnlyItsBlock() {
        #expect(TopicStore.linear.allSatisfy { $0.difficultRate == TopicStore.block(for: .linear) })
        #expect(TopicStore.autonomy.allSatisfy { $0.difficultRate == TopicStore.block(for: .autonomy) })
        #expect(TopicStore.block(for: .linear) != TopicStore.block(for: .autonomy))
    }

    /// Sin variantes, el ejercicio se abriría con el error "todavía no tiene preguntas".
    @Test func everyExerciseHasVariants() {
        for exercise in bankExercises {
            #expect(!exercise.variants.isEmpty, "\(exercise.id) sin variantes")
        }
    }

    @Test func everyPromptFindsItsBankExercise() {
        for topic in topics {
            for prompt in topic.listQuestionEasy + topic.listQuestionMedium + topic.listQuestionHard {
                #expect(TopicStore.bankExercise(topicId: topic.id, prompt: prompt) != nil, "\(prompt)")
            }
        }
    }

    @Test func exerciseAndVariantIdsAreUnique() {
        let ids = bankExercises.map(\.id) + bankExercises.flatMap(\.variants).map(\.id)
        #expect(Set(ids).count == ids.count)
    }

    /// Una opción repetida o igual a la correcta haría la pregunta injusta.
    @Test func everyVariantHasOneCorrectAndDistinctOptions() {
        for variant in bankExercises.flatMap(\.variants) {
            let options = ([variant.correctAnswer] + variant.wrongAnswers)
                .map { $0.trimmingCharacters(in: .whitespaces).lowercased() }
            #expect(variant.wrongAnswers.count >= 2, "\(variant.id) necesita al menos 2 incorrectas")
            #expect(Set(options).count == options.count, "\(variant.id) tiene opciones repetidas")
            #expect(!variant.question.isEmpty && !variant.explanation.isEmpty, "\(variant.id) incompleta")
        }
    }

    /// El alumno ve `displayTitle` cuando existe; si no, el título del ejercicio con mayúscula inicial.
    @Test func displayTitleReplacesTheTitleOnlyWhenItExists() throws {
        let withDisplay = try #require(TopicStore.bank.flatMap(\.exercises).first { $0.displayTitle != nil })
        let topicId = try #require(TopicStore.bank.first { $0.exercises.contains { $0.id == withDisplay.id } }?.id)
        #expect(TopicStore.displayTitle(topicId: topicId, prompt: withDisplay.title) == withDisplay.displayTitle)

        #expect(TopicStore.displayTitle(topicId: "constantes", prompt: "let vs var: cuál se puede cambiar")
                == "Let vs var: cuál se puede cambiar")
    }

    @Test func displayTitlesAreNotEmptyAndDifferFromTheTitle() {
        for exercise in bankExercises {
            guard let display = exercise.displayTitle else { continue }
            #expect(!display.trimmingCharacters(in: .whitespaces).isEmpty, "\(exercise.id) con displayTitle vacío")
            #expect(display != exercise.title, "\(exercise.id): displayTitle igual al title")
        }
    }

    @Test func docChunksExistInTheirTopic() {
        for topic in TopicStore.bank {
            for exercise in topic.exercises {
                guard let id = exercise.docChunk else { continue }
                #expect(VectorIndex.shared.chunk(id: id)?.topicId == topic.id, "\(exercise.id) → \(id)")
            }
        }
    }

    @Test func exerciseFromVariantKeepsTheCorrectAnswer() throws {
        let variant = try #require(bankExercises.first?.variants.first)
        let exercise = Exercise(variant)
        #expect(exercise.options[exercise.correctOptionIndex] == variant.correctAnswer)
        #expect(exercise.question == variant.question)
    }

    // MARK: - QuestionPicker

    private func poolExercise(size: Int) -> BankExercise {
        BankExercise(id: "pool", title: "pool", docChunk: nil, variants: (1...size).map {
            BankVariant(id: "v\($0)", question: "q", codeSnippet: nil, correctAnswer: "a",
                        wrongAnswers: ["b", "c"], hint: "", explanation: "")
        })
    }

    /// Al reintentar sale otra pregunta: ninguna se repite hasta agotar la bolsa.
    @Test func pickerDoesNotRepeatUntilTheBagIsEmpty() {
        let picker = QuestionPicker()
        let exercise = poolExercise(size: 10)
        let firstRound = (0..<10).compactMap { _ in picker.next(from: exercise)?.id }
        #expect(Set(firstRound).count == 10)
    }

    @Test func pickerNeverRepeatsBackToBackWhenRefilling() {
        let picker = QuestionPicker()
        let exercise = poolExercise(size: 3)
        let ids = (0..<60).compactMap { _ in picker.next(from: exercise)?.id }
        #expect(ids.count == 60)
        #expect(zip(ids, ids.dropFirst()).allSatisfy { $0 != $1 })
    }

    @Test func pickerReturnsNilWithoutVariants() {
        let empty = BankExercise(id: "vacío", title: "vacío", docChunk: nil, variants: [])
        #expect(QuestionPicker().next(from: empty) == nil)
    }

    @Test func pickerBuildsTheExerciseWithItsIntroduction() throws {
        let topic = try #require(TopicStore.bank.first { $0.id == "ciclos" })
        let easy = try #require(topic.easy.first)
        let exercise = try #require(QuestionPicker().nextExercise(topicId: topic.id, prompt: easy.title))
        #expect(exercise.sources.first?.id == easy.docChunk)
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
        let expected = try knowledgeChunks().filter { $0.topicId == "ciclos" }.map(\.id)
        #expect(VectorIndex.shared.chunks(for: "ciclos").map(\.id) == expected)
    }

    @Test func searchOnlyReturnsChunksOfTheTopic() {
        let results = VectorIndex.shared.search("contar con un ciclo", topicId: "ciclos", topK: 2)
        #expect(!results.isEmpty)
        #expect(results.count <= 2)
        #expect(results.allSatisfy { $0.topicId == "ciclos" })
    }
}
