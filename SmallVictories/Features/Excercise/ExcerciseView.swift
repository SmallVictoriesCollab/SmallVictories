//
//  ExcerciseView.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 28/09/26.
//

import Foundation
import SwiftData
import SwiftUI

struct ExcerciseView:View {
    @Environment(Router.self) private var router
    @Environment(\.modelContext) private var context
    @Query private var players: [PlayerState]
    @AppStorage(StudyMode.storageKey) private var mode = StudyMode.initial
    let topicId: TopicModels.ID
    let prompt: String

    @State private var exercise: Exercise?
    @State private var errorMessage: String?
    @State private var selectedIndex: Int?
    @State private var showHint = false
    @State private var showDocs = false

    // Reto difícil
    @State private var boost: TopicBoost?
    @State private var livesLeft = 0
    @State private var secondsLeft = 0
    @State private var timedOut = false
    @State private var round = 0
    @State private var rewardMessage: String?

    // Prompts de IA
    @State private var doubt = ""
    @State private var aiAnswer: String?
    @State private var isAsking = false
    @State private var freePrompts = 0

    private static let baseLives = 1
    private static let baseSeconds = 45
    private static let basePrompts = 1

    private var topic: TopicModels? { TopicStore.topicById(id: topicId) }
    private var player: PlayerState? { players.first }
    private var difficulty: Difficulty { topic?.difficulty(of: prompt) ?? .easy }
    private var isHard: Bool { difficulty == .hard }
    private var isAnswered: Bool { selectedIndex != nil || timedOut }

    /// Prompt de entrada + prompts del tema (TopicBoost.guides) + permanentes (PlayerState.promptCount).
    private var availablePrompts: Int { freePrompts + (boost?.guides ?? 0) + (player?.promptCount ?? 0) }

    /// Tiempo temporal (TopicBoost) escalado por el multiplicador permanente (PlayerState).
    private var timeLimit: Int {
        let seconds = Double(Self.baseSeconds + (boost?.extraSeconds ?? 0))
        return Int((seconds * (player?.timeMultiplier ?? 1)).rounded())
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Tema: \(topic?.title ?? topicId)")
                    .font(.title)
                Text(prompt)
                    .font(.title3)
                    .foregroundStyle(.secondary)

                if isHard {
                    statsBar
                }

                if let exercise {
                    exerciseContent(exercise)
                } else if let errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                    Button("Reintentar") { Task { await loadExercise() } }
                } else {
                    ProgressView("Generando ejercicio…")
                        .frame(maxWidth: .infinity)
                        .padding(.top, 40)
                }
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationTitle("Ejercicio")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // El tiempo del jefe NO se pausa aquí: la documentación es gratis e ilimitada.
            if boost?.docsUnlocked == true {
                Button("Documentación", systemImage: "doc.text.fill") { showDocs = true }
            }
        }
        .sheet(isPresented: $showDocs) {
            if let topic { DocsView(topic: topic) }
        }
        .task { await setup() }
        .task(id: round) { await runTimer() }
    }

    private var statsBar: some View {
        HStack(spacing: 20) {
            Label("\(livesLeft)", systemImage: "heart.fill")
                .foregroundStyle(.red)
            Label("\(secondsLeft) s", systemImage: isAsking ? "pause.circle.fill" : "timer")
                .foregroundStyle(isAsking ? .blue : (secondsLeft <= 10 ? .orange : .primary))
            Label("\(availablePrompts)", systemImage: "sparkles")
                .foregroundStyle(.purple)
        }
        .font(.headline)
        .monospacedDigit()
    }

    @ViewBuilder
    private func exerciseContent(_ exercise: Exercise) -> some View {
        // Los fáciles son introducción: primero se lee el fragmento de documentación del ejercicio.
        if difficulty == .easy, let intro = exercise.sources.first {
            VStack(alignment: .leading, spacing: 6) {
                Label("Introducción", systemImage: "book.fill")
                    .font(.subheadline.bold())
                    .foregroundStyle(.blue)
                Text(intro.text)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.blue.opacity(0.1), in: .rect(cornerRadius: 8))
        }

        Text(exercise.question)
            .font(.headline)

        if !exercise.codeSnippet.isEmpty {
            Text(exercise.codeSnippet)
                .font(.system(.body, design: .monospaced))
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.gray.opacity(0.15), in: .rect(cornerRadius: 8))            
        }

        ForEach(Array(exercise.options.enumerated()), id: \.offset) { index, option in
            Button {
                selectedIndex = index
                finish(correct: index == exercise.correctOptionIndex)
            } label: {
                Text(option)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(optionColor(index, correct: exercise.correctOptionIndex),
                                in: .rect(cornerRadius: 8))
            }
            .buttonStyle(.plain)
            .disabled(isAnswered)
        }

        if isAnswered {
            let correct = selectedIndex == exercise.correctOptionIndex
            Text(correct ? "¡Correcto! 🎉" : (timedOut ? "¡Se acabó el tiempo! ⏱" : "Incorrecto"))
                .font(.headline)
            Text(exercise.explanation)
            if let rewardMessage {
                Text(rewardMessage)
                    .font(.headline)
                    .foregroundStyle(.green)
            }

            if correct && mode == .linear {
                linearNextButton
            } else if !isHard || correct {
                Button("Otro ejercicio") { Task { await loadExercise() } }
            } else if livesLeft > 0 {
                Text("Te quedan \(livesLeft) vida(s)")
                Button("Siguiente intento") { Task { await loadExercise() } }
            } else {
                Text("Derrota 💀 Practica los intermedios para conseguir más ayudas.")
                Button("Volver al tema") { router.back() }
            }
        } else if isHard {
            aiHelp(exercise)
        } else {
            Button { showHint = true } label: {
                if showHint { Text(exercise.hint) } else { Text("Ver pista") }
            }
        }
    }

    /// En modo lineal la app decide qué sigue: el primer ejercicio sin completar del tema.
    @ViewBuilder
    private var linearNextButton: some View {
        if let next = topic?.nextPrompt(after: boost) {
            Button("Siguiente ejercicio") {
                router.replaceLast(with: .exercise(topicId: topicId, prompt: next))
            }
        } else {
            Button("Volver al tema") { router.back() }
        }
    }

    /// En los difíciles no hay pista fija: el alumno gasta prompts para preguntarle a la IA.
    @ViewBuilder
    private func aiHelp(_ exercise: Exercise) -> some View {
        if let aiAnswer {
            Text(aiAnswer)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.purple.opacity(0.1), in: .rect(cornerRadius: 8))
        }

        if isAsking {
            ProgressView("La IA está pensando… (tiempo congelado ⏸)")
        } else {
            HStack {
                TextField("Pregúntale a la IA…", text: $doubt)
                    .textFieldStyle(.roundedBorder)
                Button("Preguntar (\(availablePrompts))") {
                    Task { await ask(about: exercise) }
                }
                .disabled(availablePrompts == 0 || doubt.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
    }

    /// Solo se gasta el prompt si la IA respondió. Orden: entrada → tema → permanentes.
    private func ask(about exercise: Exercise) async {
        guard let topic else { return }
        isAsking = true
        defer { isAsking = false }
        do {
            aiAnswer = try await ExerciseGenerator().answerDoubt(doubt, about: exercise, topic: topic)
            doubt = ""
            if freePrompts > 0 {
                freePrompts -= 1
            } else if let boost, boost.guides > 0 {
                boost.guides -= 1
            } else {
                player?.promptCount -= 1
            }
        } catch {
            aiAnswer = error.localizedDescription
        }
    }

    private func optionColor(_ index: Int, correct: Int) -> Color {
        guard let selectedIndex else { return .gray.opacity(0.1) }
        if index == correct { return .green.opacity(0.3) }
        if index == selectedIndex { return .red.opacity(0.3) }
        return .gray.opacity(0.1)
    }

    /// Vidas = base + permanentes (PlayerState) + temporales del tema (TopicBoost).
    private func setup() async {
        let boost = TopicBoost.forTopic(topicId, in: context)
        self.boost = boost
        livesLeft = Self.baseLives + (player?.lives ?? 0) + boost.extraLives
        freePrompts = Self.basePrompts
        await loadExercise()
    }

    private func loadExercise() async {
        guard let topic else {
            errorMessage = String(localized: "No se encontró el tema \(topicId)")
            return
        }
        exercise = nil
        errorMessage = nil
        selectedIndex = nil
        showHint = false
        timedOut = false
        rewardMessage = nil
        aiAnswer = nil
        doubt = ""
        // Mostrar el tiempo completo mientras se genera (antes se veía 0 s o el del intento anterior).
        secondsLeft = timeLimit
        do {
            exercise = try await ExerciseGenerator().generate(topic: topic, prompt: prompt)
            round += 1
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Cuenta atrás de los difíciles; arranca cuando ya hay pregunta generada.
    /// Se pausa mientras la IA responde un prompt, para no castigar su latencia.
    private func runTimer() async {
        guard isHard, exercise != nil else { return }
        secondsLeft = timeLimit
        while secondsLeft > 0 {
            try? await Task.sleep(for: .seconds(1))
            if Task.isCancelled || isAnswered { return }
            if !isAsking { secondsLeft -= 1 }
        }
        timedOut = true
        finish(correct: false)
    }

    private func finish(correct: Bool) {
        guard let boost, let topic else { return }
        if !correct {
            if isHard { livesLeft -= 1 }
            return
        }
        let outcome = Rewards.shared.recordCorrect(prompt: prompt, topic: topic, boost: boost, player: player)
        rewardMessage = outcome.message
    }
}



#Preview {
    NavigationStack {
        ExcerciseView(topicId: "while", prompt: "contar del 1 al 10 con while")
    }
    .environment(Router())
}
