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
    /// Pregunta actual de la ronda del jefe (1…bossQuestions); las vidas se comparten entre ellas.
    @State private var step = 1
    /// Opciones falladas con vidas de sobra: se quedan en rojo y ya no se pueden elegir.
    @State private var struckOptions: Set<Int> = []
    /// Última vida perdida sin cerrar la pregunta (.wrong o .timeout), para avisar al alumno.
    @State private var lifeLost: AttemptResult?

    // «¿La pregunta está mal?»: el alumno pide que la IA revise la pregunta que falló.
    @State private var review: Review = .notAsked
    /// Vidas al cargar la pregunta, para devolverlas si la IA dice que la pregunta estaba mal.
    @State private var livesAtStart = 0
    /// Copia guardada como respaldo (SavedExercise) de esta pregunta, para borrarla si estaba mal.
    @State private var savedCopy: SavedExercise?

    // Prompts de IA
    @State private var doubt = ""
    @State private var aiAnswer: String?
    @State private var isAsking = false
    @State private var freePrompts = 0

    // Registro del intento para el estudio (PendingAttempt → Supabase)
    /// Cuándo apareció la pregunta; nil = no hay intento abierto (no se registra dos veces).
    @State private var startedAt: Date?
    /// Ronda actual: cambia en cada startRun(); con `step` dice a qué pregunta pertenece cada intento.
    @State private var runId = UUID()
    @State private var docsOpened = false
    @State private var promptsUsed = 0

    private static let baseLives = 1
    private static let baseSeconds = 90
    private static let basePrompts = 1
    /// Preguntas que hay que acertar en una misma ronda para superar un difícil.
    private static let bossQuestions = 3
    /// Si la IA no termina en este tiempo, se usa un ejercicio de respaldo.
    private static let generationLimit: Duration = .seconds(20)
    /// Qwen3.5 con la comprobación tarda unos 25 s en una Mac M4; en el iPhone, más.
    private static let qwenGenerationLimit: Duration = .seconds(60)

    private enum Review {
        case notAsked
        case checking
        /// La IA llegó a la misma respuesta que la clave.
        case keyConfirmed
        /// La IA llegó a otra respuesta: la pregunta no cuenta.
        case questionWrong
        case failed
    }

    /// De dónde salió el ejercicio: solo los de la IA se guardan como nuevos.
    private enum Origin {
        case ai
        case bank
        case saved(SavedExercise)

        /// Valor de `attempts.source` en Supabase.
        var source: String {
            switch self {
            case .ai: "ai"
            case .bank: "bank"
            case .saved: "saved"
            }
        }
    }

    private var topic: TopicModels? { TopicStore.topicById(id: topicId) }
    /// Recompensas permanentes del modo actual (cada fase del estudio tiene las suyas).
    private var player: PlayerState? { players.first { $0.mode == mode } }
    private var difficulty: Difficulty { topic?.difficulty(of: prompt) ?? .easy }
    private var isHard: Bool { difficulty == .hard }
    private var isAnswered: Bool { selectedIndex != nil || timedOut }
    /// En los difíciles el premio solo llega al acertar la última pregunta de la ronda.
    private var isLastStep: Bool { !isHard || step == Self.bossQuestions }

    /// Prompt de entrada + prompts del tema (TopicBoost.guides) + permanentes (PlayerState.promptCount).
    private var availablePrompts: Int { freePrompts + (boost?.guides ?? 0) + (player?.promptCount ?? 0) }

    /// Tiempo temporal (TopicBoost) escalado por el multiplicador permanente (PlayerState).
    private var timeLimit: Int {
        let seconds = Double(Self.baseSeconds + (boost?.extraSeconds ?? 0))
        return Int((seconds * (player?.timeMultiplier ?? 1)).rounded())
    }

    var body: some View {
        ScrollViewReader { proxy in
            exerciseScroll
                // Al responder, la explicación y los botones quedan abajo de las opciones: se baja hasta ellos.
                // En un Task para que la tarjeta del resultado ya esté en pantalla al desplazarse.
                .onChange(of: isAnswered) { _, answered in
                    guard answered else { return }
                    Task { withAnimation { proxy.scrollTo(Self.resultID, anchor: .bottom) } }
                }
        }
        .navigationTitle("Ejercicio")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // El tiempo del jefe NO se pausa aquí: la documentación es gratis e ilimitada.
            if boost?.docsUnlocked == true {
                Button("Documentación", systemImage: "book.fill") {
                    showDocs = true
                    docsOpened = true
                }
            }
        }
        .sheet(isPresented: $showDocs) {
            if let topic { DocsView(topic: topic) }
        }
        .sensoryFeedback(trigger: selectedIndex) { _, newValue in
            guard let newValue, let exercise else { return nil }
            return newValue == exercise.correctOptionIndex ? .success : .error
        }
        // Vida perdida con la pregunta abierta: selectedIndex no cambia, así que se avisa aquí.
        .sensoryFeedback(trigger: livesLeft) { old, new in new < old && !isAnswered ? .error : nil }
        .task { await setup() }
        .task(id: round) { await runTimer() }
        // Si sale con la pregunta sin responder cuenta como abandono; si ya respondió no hace nada.
        .onDisappear { record(.abandoned) }
    }

    /// Id de la tarjeta del resultado y sus botones, para desplazarse hasta ella.
    private static let resultID = "result"

    private var exerciseScroll: some View {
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
            Text(TopicStore.displayTitle(topicId: topicId, prompt: prompt))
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
            StatChip(text: "\(step)/\(Self.bossQuestions)", systemImage: "flag.fill", color: .orange)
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
            VStack(alignment: .leading, spacing: 20) {
                resultCard(exercise)
                if canReview(exercise) {
                    reviewSection(exercise)
                }
                if review == .questionWrong {
                    // No cuenta: otra pregunta del mismo ejercicio, en la misma ronda.
                    primaryButton("Otra pregunta", systemImage: "arrow.clockwise") { Task { await loadExercise() } }
                } else {
                    actionButtons(correct: selectedIndex == exercise.correctOptionIndex)
                }
            }
            .id(Self.resultID)
        } else if isHard {
            if let lifeLost {
                lifeLostNotice(lifeLost)
            }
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
    /// En los difíciles, las que se fallaron con vidas de sobra se quedan en rojo desde ese momento.
    private func optionButton(_ option: String, index: Int, correct: Int) -> some View {
        let state = optionState(index, correct: correct)
        return Button {
            choose(index, correct: correct)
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
        .allowsHitTesting(!isAnswered && !struckOptions.contains(index))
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
        if struckOptions.contains(index) { return .wrong }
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
            // Un difícil solo se cierra fallando al perder la última vida.
            if isHard && !correct {
                Text("Si tienes dificultad, puedes practicar en los ejercicios sencillos para entender y desbloquear ayudas que te pueden faltar.")
                    .font(.subheadline.bold())
            }
        }
        .card(tint: color)
    }

    /// Solo tras fallar eligiendo una opción (no por tiempo) y en preguntas de la IA: las del banco están verificadas.
    private func canReview(_ exercise: Exercise) -> Bool {
        guard selectedIndex != exercise.correctOptionIndex, !timedOut else { return false }
        if case .bank = origin { return false }
        return true
    }

    @ViewBuilder
    private func reviewSection(_ exercise: Exercise) -> some View {
        switch review {
        case .notAsked:
            Button { Task { await reviewQuestion(exercise) } } label: {
                Label("¿La pregunta está mal? Pide a la IA que la revise", systemImage: "exclamationmark.bubble")
            }
            .buttonStyle(.bordered)
            .tint(.purple)
        case .checking:
            HStack(spacing: 10) {
                ProgressView()
                Text("La IA está revisando la pregunta…")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .card(tint: .purple)
        case .keyConfirmed:
            Label("La IA revisó la pregunta y llegó a la misma respuesta marcada como correcta.",
                  systemImage: "checkmark.circle")
                .font(.subheadline)
                .card(tint: .purple)
        case .questionWrong:
            Label(isHard ? "Parece que esta pregunta tenía un error: no cuenta y recuperas tus vidas."
                         : "Parece que esta pregunta tenía un error: no cuenta en tu progreso.",
                  systemImage: "hand.thumbsup.fill")
                .font(.subheadline.bold())
                .card(tint: .green)
        case .failed:
            Label("No se pudo revisar la pregunta. Inténtalo más tarde.", systemImage: "exclamationmark.triangle")
                .font(.subheadline)
                .card(tint: .orange)
        }
    }

    /// La IA resuelve la pregunta sin ver la clave. La revisión también se equivoca a veces,
    /// así que no se le dice al alumno cuál era la correcta: solo se le quita el castigo.
    private func reviewQuestion(_ exercise: Exercise) async {
        review = .checking
        do {
            if try await ExerciseGenerator().modelAgrees(with: exercise) {
                review = .keyConfirmed
            } else {
                review = .questionWrong
                discardQuestion()
            }
        } catch {
            review = .failed
        }
    }

    /// La pregunta no cuenta: se devuelven las vidas que costó y se borra su copia de respaldo
    /// para que no vuelva a salir. El intento ya registrado para el estudio se queda como está.
    private func discardQuestion() {
        if isHard { livesLeft = livesAtStart }
        if let savedCopy {
            context.delete(savedCopy)
            self.savedCopy = nil
        }
    }

    /// Aviso de vida perdida mientras la pregunta sigue abierta.
    private func lifeLostNotice(_ result: AttemptResult) -> some View {
        Label {
            if result == .timeout {
                Text("Se acabó el tiempo: pierdes una vida y el reloj vuelve a empezar.")
            } else {
                Text("Incorrecto: pierdes una vida. Elige otra opción.")
            }
        } icon: {
            Image(systemName: "heart.slash.fill")
        }
        .font(.subheadline.bold())
        .foregroundStyle(.red)
        .card(tint: .red)
    }

    /// Botón principal según el resultado y, debajo, la salida al tema (igual en los dos modos).
    @ViewBuilder
    private func actionButtons(correct: Bool) -> some View {
        VStack(spacing: 10) {
            if correct && !isLastStep {
                primaryButton("Siguiente pregunta", systemImage: "arrow.right") {
                    step += 1
                    Task { await loadExercise() }
                }
            } else if correct && mode == .linear {
                linearNextButton
            } else if isHard && !correct {
                // Derrota: ronda nueva del jefe desde la primera pregunta, con las vidas completas.
                primaryButton("Reintentar", systemImage: "arrow.counterclockwise") { Task { await startRun() } }
            } else {
                // En los difíciles es una ronda nueva del jefe, con las vidas completas.
                primaryButton("Otro ejercicio", systemImage: "arrow.clockwise") { Task { await startRun() } }
            }

            if showsExit(correct: correct) {
                exitButton
            }
        }
    }

    /// "Salir" en fáciles e intermedios, y en los difíciles solo tras la derrota (a media ronda no).
    /// No se repite si el botón principal ya es "Volver al tema" (modo lineal con el tema terminado).
    private func showsExit(correct: Bool) -> Bool {
        let primaryGoesBack = correct && mode == .linear && topic?.nextPrompt(after: boost) == nil
        return (!isHard || !correct) && !primaryGoesBack
    }

    private var exitButton: some View {
        Button { router.back() } label: {
            Label("Salir", systemImage: "rectangle.portrait.and.arrow.right")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
        }
        .buttonStyle(.bordered)
        .controlSize(.large)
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
            promptsUsed += 1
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

    private func setup() async {
        boost = TopicBoost.forTopic(topicId, in: context)
        await startRun()
    }

    /// Ronda nueva del jefe desde la primera pregunta (en fáciles e intermedios solo carga otro ejercicio).
    /// Vidas = base + permanentes (PlayerState) + temporales del tema (TopicBoost).
    private func startRun() async {
        livesLeft = Self.baseLives + (player?.lives ?? 0) + (boost?.extraLives ?? 0)
        freePrompts = Self.basePrompts
        step = 1
        runId = UUID()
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
        struckOptions = []
        lifeLost = nil
        review = .notAsked
        livesAtStart = livesLeft
        savedCopy = nil
        showHint = false
        timedOut = false
        reward = nil
        aiAnswer = nil
        doubt = ""
        startedAt = nil
        docsOpened = false
        promptsUsed = 0
        secondsLeft = timeLimit
        // La IA genera un ejercicio nuevo cada vez (RAG sobre knowledge.json).
        // Si tarda demasiado o falla, se usa uno de respaldo del mismo ejercicio.
        do {
            let limit = await QuestionModel.isReady ? Self.qwenGenerationLimit : Self.generationLimit
            // Si ya se preparó mientras el alumno resolvía el anterior, se usa ese (listo o a medio camino).
            if let prepared = ExercisePrefetcher.shared.take(topicId: topic.id, prompt: prompt) {
                exercise = try await ExerciseGenerator.result(of: prepared, within: limit)
            } else {
                exercise = try await ExerciseGenerator().generate(topic: topic, prompt: prompt, within: limit)
            }
            origin = .ai
        } catch {
            // Si el alumno ya salió de la pantalla no hace falta respaldo.
            guard !Task.isCancelled else { return }
            guard loadFallback(topicId: topic.id) else {
                errorMessage = error.localizedDescription
                return
            }
        }
        startedAt = .now
        round += 1
        prefetchNext()
    }

    /// Prepara el ejercicio que probablemente sigue mientras el alumno resuelve este.
    /// Antes de responder se supone que acertará; al responder (`correct`) se corrige con lo que de verdad sigue.
    private func prefetchNext(answeredCorrectly correct: Bool? = nil) {
        guard let topic else { return }
        let next: String?
        if isHard && !(correct == true && isLastStep) {
            // Siguiente pregunta del jefe, o la ronda otra vez tras perder: el mismo ejercicio.
            next = prompt
        } else if mode == .linear && correct != false {
            // Lo que abre "Siguiente ejercicio": el primero sin completar, sin contar este si va a acertarlo.
            next = correct == nil
                ? topic.linearOrder.first { $0 != prompt && boost?.isCompleted($0) != true }
                : topic.nextPrompt(after: boost)
        } else {
            // "Otro ejercicio": el mismo.
            next = prompt
        }
        if let next { ExercisePrefetcher.shared.prefetch(topic: topic, prompt: next) }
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
            let saved = SavedExercise(exercise, topicId: topicId, prompt: prompt, answeredCorrectly: correct)
            context.insert(saved)
            savedCopy = saved
        case .saved(let saved):
            saved.answeredCorrectly = correct
            savedCopy = saved
        case .bank:
            break
        }
    }

    /// Cuenta atrás de los difíciles; arranca cuando ya hay pregunta generada.
    /// Se pausa mientras la IA responde un prompt, para no castigar su latencia.
    /// Con vidas de sobra, el tiempo agotado cuesta una vida y el reloj vuelve a empezar.
    private func runTimer() async {
        guard isHard, exercise != nil else { return }
        secondsLeft = timeLimit
        while true {
            while secondsLeft > 0 {
                try? await Task.sleep(for: .seconds(1))
                if Task.isCancelled || isAnswered { return }
                if !isAsking { secondsLeft -= 1 }
            }
            guard livesLeft > 1 else { break }
            loseLife(.timeout)
            secondsLeft = timeLimit
        }
        timedOut = true
        finish(correct: false)
    }

    /// En los difíciles, fallar con vidas de sobra solo tacha la opción y la pregunta sigue abierta.
    /// Con la última vida, el fallo cierra la pregunta (derrota).
    private func choose(_ index: Int, correct: Int) {
        if isHard, index != correct, livesLeft > 1 {
            struckOptions.insert(index)
            loseLife(.wrong)
            return
        }
        selectedIndex = index
        finish(correct: index == correct)
    }

    /// Pierde una vida sin cerrar la pregunta: registra el fallo y abre un intento nuevo
    /// para medir lo que tarda en volver a responder.
    private func loseLife(_ result: AttemptResult) {
        livesLeft -= 1
        lifeLost = result
        record(result)
        startedAt = .now
        docsOpened = false
        promptsUsed = 0
    }

    private func finish(correct: Bool) {
        // Al final, para que lives_left ya tenga la vida que se pierde aquí.
        defer { record(correct ? .correct : (timedOut ? .timeout : .wrong)) }
        // Al final, con el progreso ya actualizado, para saber qué abre el botón de seguir.
        defer { prefetchNext(answeredCorrectly: correct) }
        // Si perdió alguna vida en esta pregunta cuenta como fallada, para que el respaldo la repita.
        remember(correct: correct && lifeLost == nil)
        guard let boost, let topic else { return }
        if !correct {
            if isHard { livesLeft -= 1 }
            return
        }
        guard isLastStep else { return }
        let player = player ?? PlayerState.forMode(mode, in: context)
        reward = Rewards.shared.recordCorrect(prompt: prompt, topic: topic, boost: boost, player: player)
    }

    /// Guarda el intento en el teléfono; AttemptSync lo sube a Supabase cuando hay conexión.
    /// Solo una vez por pregunta: al registrar se cierra el intento (startedAt = nil).
    private func record(_ result: AttemptResult) {
        guard let startedAt else { return }
        self.startedAt = nil
        // En la build pública no se guarda: nunca se subiría.
        guard StudyConfig.usesDatabase else { return }
        context.insert(PendingAttempt(
            mode: mode, topicId: topicId, prompt: prompt, difficulty: difficulty, result: result,
            livesLeft: isHard ? livesLeft : nil, hintUsed: showHint, docsOpened: docsOpened,
            promptsUsed: promptsUsed, source: origin.source, runId: runId, step: step,
            exercise: exercise, startedAt: startedAt
        ))
        // Se guarda ya: si la app se cierra antes del autoguardado, el intento no se pierde.
        try? context.save()
        Task { await AttemptSync.upload(in: context) }
    }
}



#Preview {
    NavigationStack {
        ExcerciseView(topicId: "ciclos", prompt: "for-in con rango cerrado")
    }
    .environment(Router())
}
