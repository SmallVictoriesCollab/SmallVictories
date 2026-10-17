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
    @State private var origin: Origin = .ai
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
    @State private var reward: ProgressOutcome?

    // Prompts de IA
    @State private var doubt = ""
    @State private var aiAnswer: String?
    @State private var isAsking = false
    @State private var freePrompts = 0

    private static let baseLives = 1
    private static let baseSeconds = 45
    private static let basePrompts = 1
    /// Si la IA no termina en este tiempo, se usa un ejercicio de respaldo.
    private static let generationLimit: Duration = .seconds(20)

    /// De dónde salió el ejercicio: solo los de la IA se guardan como nuevos.
    private enum Origin {
        case ai
        case bank
        case saved(SavedExercise)
    }

    private var topic: TopicModels? { TopicStore.topicById(id: topicId) }
    /// Recompensas permanentes del modo actual (cada fase del estudio tiene las suyas).
    private var player: PlayerState? { players.first { $0.mode == mode } }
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
            VStack(alignment: .leading, spacing: 20) {
                header

                if isHard {
                    statsBar
                }

                if let exercise {
                    exerciseContent(exercise)
                } else if let errorMessage {
                    VStack(alignment: .leading, spacing: 12) {
                        Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(.red)
                        Button("Reintentar") { Task { await loadExercise() } }
                            .buttonStyle(.bordered)
                    }
                    .card(tint: .red)
                } else {
                    loading
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Ejercicio")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // El tiempo del jefe NO se pausa aquí: la documentación es gratis e ilimitada.
            if boost?.docsUnlocked == true {
                Button("Documentación", systemImage: "book.fill") { showDocs = true }
            }
        }
        .sheet(isPresented: $showDocs) {
            if let topic { DocsView(topic: topic) }
        }
        .sensoryFeedback(trigger: selectedIndex) { _, newValue in
            guard let newValue, let exercise else { return nil }
            return newValue == exercise.correctOptionIndex ? .success : .error
        }
        .task { await setup() }
        .task(id: round) { await runTimer() }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                DifficultyBadge(difficulty: difficulty)
                Spacer()
                Text(topic?.title ?? topicId)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Text(prompt.sentenceCased)
                .font(.title2.bold())
                .accessibilityIdentifier("exercise.prompt")
        }
    }

    private var loading: some View {
        VStack(spacing: 14) {
            Image(systemName: "sparkles")
                .font(.system(size: 36))
                .foregroundStyle(.purple)
                .symbolEffect(.pulse)
            Text("Cargando ejercicio…")
                .font(.headline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .card()
    }

    private var statsBar: some View {
        HStack(spacing: 8) {
            StatChip(text: "\(livesLeft)", systemImage: "heart.fill", color: .red)
            StatChip(text: "\(secondsLeft) s", systemImage: isAsking ? "pause.circle.fill" : "timer",
                     color: isAsking ? .blue : (secondsLeft <= 10 ? .orange : .secondary))
            StatChip(text: "\(availablePrompts)", systemImage: "sparkles", color: .purple)
        }
    }

    @ViewBuilder
    private func exerciseContent(_ exercise: Exercise) -> some View {
        // Los fáciles son introducción: primero se lee el fragmento de documentación del ejercicio.
        if difficulty == .easy, let intro = exercise.sources.first {
            VStack(alignment: .leading, spacing: 8) {
                Label("Introducción", systemImage: "book.fill")
                    .font(.subheadline.bold())
                    .foregroundStyle(.blue)
                Text(intro.text)
                    .font(.callout)
            }
            .card(tint: .blue)
        }

        VStack(alignment: .leading, spacing: 14) {
            Text(exercise.question)
                .font(.headline)

            if !exercise.codeSnippet.isEmpty {
                Text(exercise.codeSnippet)
                    .font(.system(.callout, design: .monospaced))
                    .foregroundStyle(.white)
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(red: 0.12, green: 0.13, blue: 0.17), in: .rect(cornerRadius: 14))
                    .overlay {
                        // Borde sutil para que el bloque no se funda con la tarjeta en modo oscuro.
                        RoundedRectangle(cornerRadius: 14).strokeBorder(.white.opacity(0.1))
                    }
            }
        }
        .card()

        VStack(spacing: 10) {
            ForEach(Array(exercise.options.enumerated()), id: \.offset) { index, option in
                optionButton(option, index: index, correct: exercise.correctOptionIndex)
            }
        }

        if isAnswered {
            resultCard(exercise)
            actionButtons(correct: selectedIndex == exercise.correctOptionIndex)
        } else if isHard {
            aiHelp(exercise)
        } else if showHint {
            Label(exercise.hint, systemImage: "lightbulb.fill")
                .foregroundStyle(.primary)
                .card(tint: .yellow)
        } else {
            Button { showHint = true } label: {
                Label("Ver pista", systemImage: "lightbulb")
            }
            .buttonStyle(.bordered)
            .tint(.orange)
        }
    }

    /// Opción con su letra; al responder se marca en verde la correcta y en rojo la elegida si falló.
    private func optionButton(_ option: String, index: Int, correct: Int) -> some View {
        let state = optionState(index, correct: correct)
        return Button {
            selectedIndex = index
            finish(correct: index == correct)
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle().fill(state.color.opacity(state == .idle || state == .dimmed ? 0.12 : 1))
                    if let symbol = state.symbol {
                        Image(systemName: symbol).font(.caption.bold()).foregroundStyle(.white)
                    } else {
                        Text(String(UnicodeScalar(65 + index) ?? "?"))
                            .font(.subheadline.bold())
                            .foregroundStyle(state.color)
                    }
                }
                .frame(width: 30, height: 30)

                Text(option)
                    .multilineTextAlignment(.leading)
                    .foregroundStyle(.primary)
                Spacer(minLength: 0)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(state == .idle || state == .dimmed
                          ? Color(.secondarySystemGroupedBackground) : state.color.opacity(0.12))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(state == .idle || state == .dimmed ? .clear : state.color, lineWidth: 2)
            }
            .opacity(state == .dimmed ? 0.5 : 1)
        }
        .buttonStyle(.plain)
        .allowsHitTesting(!isAnswered)
        .accessibilityLabel(option)
    }

    private enum OptionState {
        case idle, correct, wrong, dimmed

        var color: Color {
            switch self {
            case .idle, .dimmed: .accentColor
            case .correct: .green
            case .wrong: .red
            }
        }

        var symbol: String? {
            switch self {
            case .correct: "checkmark"
            case .wrong: "xmark"
            case .idle, .dimmed: nil
            }
        }
    }

    private func optionState(_ index: Int, correct: Int) -> OptionState {
        guard isAnswered else { return .idle }
        if index == correct { return .correct }
        if index == selectedIndex { return .wrong }
        return .dimmed
    }

    private func resultCard(_ exercise: Exercise) -> some View {
        let correct = selectedIndex == exercise.correctOptionIndex
        let color: Color = correct ? .green : (timedOut ? .orange : .red)
        return VStack(alignment: .leading, spacing: 10) {
            Label(correct ? "¡Correcto! 🎉" : (timedOut ? "¡Se acabó el tiempo! ⏱" : "Incorrecto"),
                  systemImage: correct ? "checkmark.seal.fill" : (timedOut ? "timer" : "xmark.octagon.fill"))
                .font(.headline)
                .foregroundStyle(color)
            Text(exercise.explanation)
                .font(.callout)
            if let reward, let message = reward.message {
                Label(message, systemImage: reward.symbol)
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.accentColor, in: .capsule)
            }
            if isHard && !correct {
                if livesLeft > 0 {
                    Label("Te quedan \(livesLeft) vida(s)", systemImage: "heart.fill")
                        .font(.subheadline.bold())
                        .foregroundStyle(.red)
                } else {
                    Text("Derrota 💀 Practica los intermedios para conseguir más ayudas.")
                        .font(.subheadline.bold())
                }
            }
        }
        .card(tint: color)
    }

    @ViewBuilder
    private func actionButtons(correct: Bool) -> some View {
        Group {
            if correct && mode == .linear {
                linearNextButton
            } else if !isHard || correct {
                primaryButton("Otro ejercicio", systemImage: "arrow.clockwise") { Task { await loadExercise() } }
            } else if livesLeft > 0 {
                primaryButton("Siguiente intento", systemImage: "arrow.clockwise") { Task { await loadExercise() } }
            } else {
                primaryButton("Volver al tema", systemImage: "chevron.left") { router.back() }
            }
        }
    }

    private func primaryButton(_ title: LocalizedStringKey, systemImage: String,
                               action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
    }

    /// En modo lineal la app decide qué sigue: el primer ejercicio sin completar del tema.
    @ViewBuilder
    private var linearNextButton: some View {
        if let next = topic?.nextPrompt(after: boost) {
            primaryButton("Siguiente ejercicio", systemImage: "arrow.right") {
                router.replaceLast(with: .exercise(topicId: topicId, prompt: next))
            }
        } else {
            primaryButton("Volver al tema", systemImage: "chevron.left") { router.back() }
        }
    }

    /// En los difíciles no hay pista fija: el alumno gasta prompts para preguntarle a la IA.
    private func aiHelp(_ exercise: Exercise) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            if let aiAnswer {
                Label(aiAnswer, systemImage: "sparkles")
                    .font(.callout)
            }

            if isAsking {
                HStack(spacing: 10) {
                    ProgressView()
                    Text("La IA está pensando… (tiempo congelado ⏸)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            } else {
                HStack {
                    TextField("Pregúntale a la IA…", text: $doubt)
                        .textFieldStyle(.roundedBorder)
                    Button("Preguntar (\(availablePrompts))") {
                        Task { await ask(about: exercise) }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.purple)
                    .disabled(availablePrompts == 0 || doubt.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .card(tint: .purple)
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
        reward = nil
        aiAnswer = nil
        doubt = ""
        secondsLeft = timeLimit
        // La IA genera un ejercicio nuevo cada vez (RAG sobre knowledge.json).
        // Si tarda demasiado o falla, se usa uno de respaldo del mismo ejercicio.
        do {
            exercise = try await ExerciseGenerator().generate(topic: topic, prompt: prompt,
                                                              within: Self.generationLimit)
            origin = .ai
        } catch {
            // Si el alumno ya salió de la pantalla no hace falta respaldo.
            guard !Task.isCancelled else { return }
            guard loadFallback(topicId: topic.id) else {
                errorMessage = error.localizedDescription
                return
            }
        }
        round += 1
    }

    /// Respaldo del mismo ejercicio, en este orden:
    /// 1. Una variante del banco que todavía no haya salido (están escritas y verificadas).
    /// 2. Uno de la IA guardado en este teléfono (SavedExercise.fallback decide cuál).
    /// 3. Una variante del banco aunque ya haya salido.
    /// false si no hay ninguno.
    private func loadFallback(topicId: String) -> Bool {
        let picker = QuestionPicker.shared
        if let variant = picker.nextExercise(topicId: topicId, prompt: prompt, refill: false) {
            exercise = variant
            origin = .bank
        } else if let saved = SavedExercise.fallback(topicId: topicId, prompt: prompt, in: context) {
            saved.timesShown += 1
            exercise = saved.exercise
            origin = .saved(saved)
        } else if let variant = picker.nextExercise(topicId: topicId, prompt: prompt) {
            exercise = variant
            origin = .bank
        } else {
            return false
        }
        return true
    }

    /// Guarda el ejercicio de la IA (bien o mal) para usarlo de respaldo más adelante.
    /// Los del banco no se guardan, y uno que ya estaba guardado solo actualiza su resultado.
    private func remember(correct: Bool) {
        guard let exercise else { return }
        switch origin {
        case .ai:
            context.insert(SavedExercise(exercise, topicId: topicId, prompt: prompt, answeredCorrectly: correct))
        case .saved(let saved):
            saved.answeredCorrectly = correct
        case .bank:
            break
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
        remember(correct: correct)
        guard let boost, let topic else { return }
        if !correct {
            if isHard { livesLeft -= 1 }
            return
        }
        let player = player ?? PlayerState.forMode(mode, in: context)
        reward = Rewards.shared.recordCorrect(prompt: prompt, topic: topic, boost: boost, player: player)
    }
}



#Preview {
    NavigationStack {
        ExcerciseView(topicId: "ciclos", prompt: "for-in con rango cerrado")
    }
    .environment(Router())
}
