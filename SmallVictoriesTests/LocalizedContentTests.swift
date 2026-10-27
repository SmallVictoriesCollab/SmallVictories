//
//  LocalizedContentTests.swift
//  SmallVictoriesTests
//
//  El contenido existe en español (es.lproj) y en inglés (en.lproj). Los dos idiomas deben tener los mismos ids,
//  los mismos `title` (son la clave del progreso y el `prompt` que se sube a Supabase) y los mismos docChunk,
//  para que el progreso y los datos se puedan comparar entre idiomas. Estos tests cargan los dos idiomas a la vez,
//  sin importar el idioma del simulador.
//

import Foundation
import Testing
@testable import SmallVictories

@MainActor
struct LocalizedContentTests {
    private func url(_ name: String, _ language: String) throws -> URL {
        try #require(Bundle.main.url(forResource: name, withExtension: "json", subdirectory: nil,
                                     localization: language), "Falta \(language).lproj/\(name).json")
    }

    private func bank(_ language: String) throws -> [BankTopic] {
        try JSONDecoder().decode([BankTopic].self, from: Data(contentsOf: url("question_bank", language)))
    }

    private func chunks(_ language: String) throws -> [DocChunk] {
        try JSONDecoder().decode([DocChunk].self, from: Data(contentsOf: url("knowledge", language)))
    }

    private func variants(_ bank: [BankTopic]) -> [BankVariant] {
        bank.flatMap(\.exercises).flatMap(\.variants)
    }

    // MARK: - Mismo contenido en los dos idiomas

    @Test func appLoadsTheBankOfItsLanguage() throws {
        #expect(TopicStore.bank.map(\.title) == (try bank(AppLanguage.current.rawValue)).map(\.title))
    }

    @Test func englishKeepsTheIdsAndTheProgressKeys() throws {
        let es = try bank("es"), en = try bank("en")
        #expect(es.map(\.id) == en.map(\.id))
        #expect(es.map(\.block) == en.map(\.block))
        for (topicES, topicEN) in zip(es, en) {
            // `title` sin traducir: el progreso (TopicBoost) y Supabase usan el mismo valor en los dos idiomas.
            #expect(topicES.easy.map(\.title) == topicEN.easy.map(\.title), "\(topicES.id) fáciles")
            #expect(topicES.medium.map(\.title) == topicEN.medium.map(\.title), "\(topicES.id) intermedios")
            #expect(topicES.hard.map(\.title) == topicEN.hard.map(\.title), "\(topicES.id) difíciles")
            #expect(topicES.exercises.map(\.id) == topicEN.exercises.map(\.id), "\(topicES.id)")
            #expect(topicES.exercises.map(\.docChunk) == topicEN.exercises.map(\.docChunk), "\(topicES.id)")
            #expect(variants([topicES]).map(\.id) == variants([topicEN]).map(\.id), "\(topicES.id)")
        }
    }

    /// En inglés `title` sigue en español, así que el alumno siempre tiene que ver el displayTitle.
    @Test func everyEnglishExerciseHasAnEnglishTitle() throws {
        for exercise in try bank("en").flatMap(\.exercises) {
            let display = exercise.displayTitle ?? ""
            #expect(!display.trimmingCharacters(in: .whitespaces).isEmpty, "\(exercise.id) sin displayTitle")
            #expect(display != exercise.title, "\(exercise.id): displayTitle igual al title en español")
        }
    }

    @Test func docsHaveTheSameChunksInBothLanguages() throws {
        let es = try chunks("es"), en = try chunks("en")
        #expect(es.map(\.id) == en.map(\.id))
        #expect(es.map(\.topicId) == en.map(\.topicId))
        #expect(en.allSatisfy { !$0.text.isEmpty })
    }

    /// La misma regla de TopicDataTests, para los dos idiomas (TopicDataTests solo ve el idioma del simulador).
    @Test(arguments: ["es", "en"])
    func everyVariantHasOneCorrectAndDistinctOptions(language: String) throws {
        for variant in variants(try bank(language)) {
            let options = ([variant.correctAnswer] + variant.wrongAnswers)
                .map { $0.trimmingCharacters(in: .whitespaces).lowercased() }
            #expect(variant.wrongAnswers.count >= 2, "\(language) \(variant.id) necesita al menos 2 incorrectas")
            #expect(Set(options).count == options.count, "\(language) \(variant.id) tiene opciones repetidas")
            #expect(!variant.question.isEmpty && !variant.explanation.isEmpty, "\(language) \(variant.id) incompleta")
        }
    }

    // MARK: - Elegir idioma

    @Test func choosingALanguageOverridesThePhoneLanguage() throws {
        let name = "LocalizedContentTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { UserDefaults.standard.removePersistentDomain(forName: name) }

        #expect(AppLanguage.choice(in: defaults) == nil)
        AppLanguage.choose(.english, in: defaults)
        #expect(AppLanguage.choice(in: defaults) == .english)
        #expect(defaults.stringArray(forKey: AppLanguage.systemKey) == ["en"])

        AppLanguage.choose(nil, in: defaults)
        #expect(AppLanguage.choice(in: defaults) == nil)
        #expect(defaults.persistentDomain(forName: name)?[AppLanguage.systemKey] == nil)
    }

    // MARK: - IA

    @Test func aiInstructionsFollowTheLanguage() throws {
        let exercise = try #require(bank("en").first?.easy.first)
        let english = PromtSystemQuestion.instructions(for: exercise, difficulty: .easy, language: .english)
        let spanish = PromtSystemQuestion.instructions(for: nil, difficulty: .easy, language: .spanish)
        #expect(english.contains("speaks English"))
        #expect(english.contains("EXAMPLES:"))
        #expect(!english.contains("español"))
        #expect(spanish.hasPrefix("Eres un tutor de Swift para principiantes que habla español."))
        #expect(spanish.contains("NIVEL: fácil."))
    }
}
