//
//  ExerciseGenerator.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 01/10/26.
//

import Foundation
import FoundationModels

/// El modelo escribe los campos en el orden en que están declarados: primero el código, luego la explicación
/// paso a paso y hasta después la respuesta, así la correcta sale de lo que el código hace de verdad.
@Generable
struct GeneratedExercise {
    @Guide(description: "Fragmento de código Swift relacionado con la pregunta, en varias líneas. Cadena vacía si no hace falta")
    var codeSnippet: String

    @Guide(description: "Explicación paso a paso de qué hace el código y qué resultado da; de aquí sale la respuesta correcta")
    var explanation: String

    @Guide(description: "El texto completo de la única respuesta correcta, sin letra ni número delante. Nunca escribas solo una letra como 'C'")
    var correctAnswer: String

    @Guide(description: "Textos completos de respuestas claramente incorrectas pero creíbles, sin letra ni número delante, distintas entre sí y de la correcta", .count(3))
    var wrongAnswers: [String]

    @Guide(description: "Solo el enunciado de la pregunta en español, claro y corto. NO incluyas las opciones ni letras como A) o B), y no escribas código aquí")
    var question: String

    @Guide(description: "Pista breve que ayude sin revelar la respuesta")
    var hint: String
}

/// GeneratedExercise con las guías en inglés: si la guía pidiera «en español», la IA respondería en español.
@Generable
struct GeneratedExerciseEnglish {
    @Guide(description: "Swift code snippet related to the question, on several lines. Empty string if it isn't needed")
    var codeSnippet: String

    @Guide(description: "Step-by-step explanation of what the code does and what result it gives; the correct answer comes from here")
    var explanation: String

    @Guide(description: "The full text of the only correct answer, with no letter or number in front. Never write just a letter like 'C'")
    var correctAnswer: String

    @Guide(description: "Full texts of clearly wrong but believable answers, with no letter or number in front, different from each other and from the correct one", .count(3))
    var wrongAnswers: [String]

    @Guide(description: "Only the question statement in English, clear and short. Do NOT include the options or letters like A) or B), and don't write code here")
    var question: String

    @Guide(description: "Short hint that helps without revealing the answer")
    var hint: String
}

/// Lo que responde la sesión que comprueba la clave: primero la traza, así calcula antes de elegir.
@Generable
struct AnswerCheck {
    @Guide(description: "Brief trace: only the values that change and what it prints, without repeating")
    var trace: String

    @Guide(description: "Number of the correct option")
    var option: Int
}

/// Ejercicio listo para mostrar: la IA no decide la posición de la correcta,
/// las opciones se mezclan aquí una sola vez para evitar el sesgo de posición.
struct Exercise {
    let question: String
    let codeSnippet: String
    let options: [String]
    let correctOptionIndex: Int
    let hint: String
    let explanation: String
    /// false si el modelo no siguió el formato (p. ej. la correcta es solo "C"); el generador lo reintenta.
    let isValid: Bool
    /// Fragmentos de knowledge.json usados para generarlo; el primero es la introducción de los fáciles.
    var sources: [DocChunk] = []

    init(question: String, codeSnippet: String, correctAnswer: String, wrongAnswers: [String],
         hint: String, explanation: String) {
        let correct = Self.removingLetterPrefix(correctAnswer)

        // Quita incorrectas repetidas o iguales a la correcta, para que solo haya una opción válida.
        var seen: Set<String> = [Self.normalized(correct)]
        let uniqueWrong = wrongAnswers
            .map(Self.removingLetterPrefix)
            .filter { !$0.isEmpty && seen.insert(Self.normalized($0)).inserted }

        let options = ([correct] + uniqueWrong).shuffled()
        self.question = question
        self.codeSnippet = codeSnippet
        self.options = options
        self.correctOptionIndex = options.firstIndex(of: correct) ?? 0
        self.hint = hint
        self.explanation = explanation
        // Un enunciado con código o muy largo es que el modelo metió todo el ejercicio en la pregunta.
        self.isValid = !correct.isEmpty
            && correct.wholeMatch(of: /[A-Da-d]/) == nil  // solo la letra ("C"), no la respuesta
            && uniqueWrong.count >= 2
            && !Self.listsOptions(question)
            && !question.contains("```")
            && question.count <= Self.maxQuestionLength
            && !Self.hasUnclosedDelimiters(codeSnippet)
            && !Self.asksOutputWithoutPrint(question, codeSnippet: codeSnippet)
            && !codeSnippet.contains(/\$[A-Za-z_]/)  // "$nombre" en lugar de "\(nombre)"
    }

    private static let maxQuestionLength = 300

    /// La correcta y las incorrectas sin mezclar, para guardarlo (SavedExercise).
    var correctAnswer: String { options[correctOptionIndex] }
    var wrongAnswers: [String] { options.indices.filter { $0 != correctOptionIndex }.map { options[$0] } }

    init(_ generated: GeneratedExercise) {
        self.init(question: generated.question, codeSnippet: generated.codeSnippet,
                  correctAnswer: generated.correctAnswer, wrongAnswers: generated.wrongAnswers,
                  hint: generated.hint, explanation: generated.explanation)
    }

    init(_ generated: GeneratedExerciseEnglish) {
        self.init(question: generated.question, codeSnippet: generated.codeSnippet,
                  correctAnswer: generated.correctAnswer, wrongAnswers: generated.wrongAnswers,
                  hint: generated.hint, explanation: generated.explanation)
    }

    private static func normalized(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    /// "B) repeat { … }" → "repeat { … }". El punto o los dos puntos exigen un espacio después
    /// para no romper código como "a.count".
    private static func removingLetterPrefix(_ text: String) -> String {
        text.replacing(/^\s*[A-Da-d](\)|[.:]\s)\s*/, with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Detecta enunciados que listan las opciones, como "… A) while … B) repeat …".
    private static func listsOptions(_ question: String) -> Bool {
        question.matches(of: /\b[A-D]\)/).count >= 2
    }

    /// Código cortado, como "let precios = [": falta cerrar algún paréntesis, corchete, llave o comilla.
    private static func hasUnclosedDelimiters(_ code: String) -> Bool {
        let pairs: [(Character, Character)] = [("(", ")"), ("[", "]"), ("{", "}")]
        let unbalanced = pairs.contains { open, close in
            code.filter { $0 == open }.count != code.filter { $0 == close }.count
        }
        return unbalanced || code.filter { $0 == "\"" }.count % 2 != 0
    }

    /// "¿Qué imprime este código?" sobre un código sin print: ninguna opción puede ser la salida real.
    private static func asksOutputWithoutPrint(_ question: String, codeSnippet: String) -> Bool {
        question.contains(/(?i)imprim|print/)
            && !codeSnippet.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !codeSnippet.contains("print")
    }
}

#if DEBUG
extension Exercise {
    /// Ejercicio fijo para tests de UI y capturas de diseño (argumento `-sampleExercise`),
    /// así no dependen de Apple Intelligence. No existe en la versión de producción.
    static func sample(sources: [DocChunk]) -> Exercise {
        var exercise = Exercise(
            question: "¿Qué imprime este código?",
            codeSnippet: "var i = 1\nwhile i <= 3 {\n    print(i)\n    i += 1\n}",
            correctAnswer: "1, 2 y 3",
            wrongAnswers: ["1 y 2", "Nada, el ciclo no se ejecuta", "Se repite para siempre"],
            hint: "Revisa con qué valor de i deja de cumplirse la condición.",
            explanation: "La condición i <= 3 se cumple con 1, 2 y 3; cuando i vale 4 el ciclo termina.")
        exercise.sources = sources
        return exercise
    }
}
#endif

enum ExerciseGeneratorError: LocalizedError {
    case modelUnavailable(SystemLanguageModel.Availability.UnavailableReason)
    case timedOut
    case invalidExercise

    var errorDescription: String? {
        switch self {
        case .timedOut:
            String(localized: "La IA tardó demasiado en crear el ejercicio.")
        case .invalidExercise:
            String(localized: "La IA no pudo crear un ejercicio válido.")
        case .modelUnavailable(.deviceNotEligible):
            String(localized: "Este dispositivo no es compatible con Apple Intelligence.")
        case .modelUnavailable(.appleIntelligenceNotEnabled):
            String(localized: "Apple Intelligence está desactivado. Actívalo en Ajustes > Apple Intelligence y Siri (en el simulador: en los Ajustes del Mac).")
        case .modelUnavailable(.modelNotReady):
            String(localized: "El modelo de Apple Intelligence todavía se está descargando. Espera unos minutos y reintenta.")
        case .modelUnavailable(let reason):
            String(localized: "Apple Intelligence no está disponible: \(String(describing: reason))")
        }
    }
}

/// RAG: busca contexto en VectorIndex y se lo pasa al modelo on-device.
/// Genera los ejercicios y responde las dudas del alumno en los jefes.
struct ExerciseGenerator {
    var index: VectorIndex = .shared
    /// Idioma de las instrucciones y de lo que responde la IA: el mismo de los JSON cargados.
    var language: AppLanguage = .current

    func generate(topic: TopicModels, prompt: String) async throws -> Exercise {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-sampleExercise") {
            return .sample(sources: Array(index.chunks(for: topic.id).prefix(1)))
        }
        #endif

        // Qwen3.5 si ya está en el teléfono; si no, el modelo de Apple.
        let usesQwen = await QuestionModel.isReady
        if !usesQwen, case .unavailable(let reason) = SystemLanguageModel.default.availability {
            throw ExerciseGeneratorError.modelUnavailable(reason)
        }
        
        // El ejercicio del banco: da la introducción (docChunk) y los ejemplos del prompt.
        let bankExercise = TopicStore.bankExercise(topicId: topic.id, prompt: prompt)

        // 1. Retrieval: el fragmento de introducción del ejercicio (docChunk) va primero,
        // así la pregunta trata de lo mismo que la tarjeta "Introducción" de los fáciles.
        var sources = index.search(subject(of: prompt, in: topic), topicId: topic.id, topK: 3)
        if let intro = bankExercise?.docChunk.flatMap(index.chunk(id:)) {
            sources = Array(([intro] + sources.filter { $0.id != intro.id }).prefix(3))
        }
        
        let context = sources
            .map(\.text)
            .joined(separator: "\n---\n")


        // 2. Augmented prompt: reglas, nivel y ejemplos están en PromtSystemQuestion.
        let instructions = PromtSystemQuestion.instructions(for: bankExercise,
                                                            difficulty: topic.difficulty(of: prompt))

        let request = switch language {
        case .spanish:
            """
            CONTEXTO:
            \(context)

            TEMA: \(topic.title) — \(topic.descriptionTopic)
            Crea una variante NUEVA de: \(prompt)
            """
        case .english:
            """
            CONTEXT:
            \(context)

            TOPIC: \(topic.title) — \(topic.descriptionTopic)
            Create a NEW variant of: \(subject(of: prompt, in: topic))
            """
        }

        // 3. Generation: si el modelo devuelve un ejercicio mal formado o falla (p. ej. se cicló
        // y llegó al tope de tokens), se reintenta con una sesión nueva.
        func attempt() async throws -> Exercise {
            let session = Self.session(usesQwen: usesQwen, instructions: instructions)
            let options = usesQwen ? Self.qwenOptions : Self.options
            let contextOptions = usesQwen ? Self.qwenContextOptions : ContextOptions(includeSchemaInPrompt: true)
            switch language {
            case .spanish:
                let response = try await session.respond(to: request, generating: GeneratedExercise.self,
                                                         options: options, contextOptions: contextOptions)
                return Exercise(response.content)
            case .english:
                let response = try await session.respond(to: request, generating: GeneratedExerciseEnglish.self,
                                                         options: options, contextOptions: contextOptions)
                return Exercise(response.content)
            }
        }

        var lastError: (any Error)?
        for _ in 0..<Self.maxAttempts {
            try Task.checkCancellation()
            do {
                var exercise = try await attempt()
                guard exercise.isValid else { continue }
                exercise.sources = sources
                return exercise
            } catch is CancellationError {
                throw CancellationError()
            } catch {
                lastError = error
            }
        }
        throw lastError ?? ExerciseGeneratorError.invalidExercise
    }

    /// El ejercicio, como se le nombra a la IA y al buscador. En español es el prompt (el `title`, aunque revele
    /// la respuesta: a la IA le sirve). En inglés `title` sigue en español porque es la clave del progreso,
    /// así que se usa el `displayTitle` en inglés.
    private func subject(of prompt: String, in topic: TopicModels) -> String {
        switch language {
        case .spanish: prompt
        case .english: TopicStore.displayTitle(topicId: topic.id, prompt: prompt)
        }
    }

    private static let maxAttempts = 3
    /// Un ejercicio normal cabe de sobra. Si el modelo se cicla (p. ej. escribe espacios sin parar),
    /// corta en segundos en vez de seguir hasta llenar el contexto.
    private static let options = GenerationOptions(maximumResponseTokens: 800)
    /// Muestreo que recomienda Qwen sin razonamiento (temperatura 0.7, top-k 20).
    private static let qwenOptions = GenerationOptions(samplingMode: .random(top: 20), temperature: 0.7,
                                                       maximumResponseTokens: 800)
    /// Con MLX el razonamiento solo se apaga con "no_think" ("none" lo deja encendido).
    private static let qwenContextOptions = ContextOptions(includeSchemaInPrompt: true,
                                                           reasoningLevel: .custom("no_think"))

    private static func session(usesQwen: Bool, instructions: String) -> LanguageModelSession {
        usesQwen ? LanguageModelSession(model: QuestionModel.model, instructions: instructions)
                 : LanguageModelSession(instructions: instructions)
    }

    /// La IA a veces calcula mal la clave («5 + 7 + 8» → 30): otra sesión resuelve el ejercicio sin ver
    /// la clave, siguiendo el código paso a paso, y dice si llega a la misma opción.
    /// No se usa al generar (duplicaba el tiempo): la pide el alumno con «¿La pregunta está mal?».
    /// En las pruebas atrapó 2 de cada 3 claves mal calculadas, pero también rechaza ~15% de las buenas.
    func modelAgrees(with exercise: Exercise) async throws -> Bool {
        let usesQwen = await QuestionModel.isReady
        let options = exercise.options.enumerated()
            .map { "\($0.offset + 1). \($0.element)" }
            .joined(separator: "\n")
        let (instructions, request) = switch language {
        case .spanish:
            ("""
            Eres un revisor de ejercicios de Swift. Resuelve el ejercicio tú mismo: sigue el código \
            línea por línea, anota el valor de cada variable y lo que imprime, y después elige la opción correcta.
            """, """
            PREGUNTA: \(exercise.question)
            CÓDIGO:
            \(exercise.codeSnippet)
            OPCIONES:
            \(options)
            """)
        case .english:
            ("""
            You review Swift exercises. Solve the exercise yourself: follow the code \
            line by line, write down the value of each variable and what it prints, then choose the correct option.
            """, """
            QUESTION: \(exercise.question)
            CODE:
            \(exercise.codeSnippet)
            OPTIONS:
            \(options)
            """)
        }
        let session = Self.session(usesQwen: usesQwen, instructions: instructions)
        // Traza breve y temperatura baja con top-k: en greedy el revisor a veces se ciclaba («100}100}…»)
        // hasta el tope de tokens. En las pruebas escribió 3 veces menos y falló 3 veces en lugar de 15.
        let check = try await session.respond(
            to: request, generating: AnswerCheck.self,
            options: GenerationOptions(samplingMode: .random(top: 20), temperature: 0.3, maximumResponseTokens: 600),
            contextOptions: usesQwen ? Self.qwenContextOptions : ContextOptions(includeSchemaInPrompt: true)
        ).content
        return check.option - 1 == exercise.correctOptionIndex
    }

    /// Igual que `generate`, pero si no termina en `limit` la cancela y lanza `.timedOut`
    /// sin esperar al modelo: si se cicló, podría tardar mucho en soltar.
    func generate(topic: TopicModels, prompt: String, within limit: Duration) async throws -> Exercise {
        try await Self.result(of: Task { try await generate(topic: topic, prompt: prompt) }, within: limit)
    }

    /// Espera una generación ya lanzada (p. ej. la que preparó ExercisePrefetcher) como mucho `limit`;
    /// si no termina, la cancela y lanza `.timedOut`.
    static func result(of generation: Task<Exercise, any Error>, within limit: Duration) async throws -> Exercise {
        try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { continuation in
                let first = FirstResult(continuation)
                let timer = Task {
                    try await Task.sleep(for: limit)
                    generation.cancel()
                    first.resume(with: .failure(ExerciseGeneratorError.timedOut))
                }
                Task {
                    let result = await generation.result
                    timer.cancel()
                    first.resume(with: result)
                }
            }
        } onCancel: {
            generation.cancel()
        }
    }

    /// Prompt de IA (power-up): responde la duda del alumno sin revelar la opción correcta.
    func answerDoubt(_ doubt: String, about exercise: Exercise, topic: TopicModels) async throws -> String {
        if case .unavailable(let reason) = SystemLanguageModel.default.availability {
            throw ExerciseGeneratorError.modelUnavailable(reason)
        }

        let context = index.search(doubt, topicId: topic.id, topK: 3)
            .map(\.text)
            .joined(separator: "\n---\n")

        let instructions = switch language {
        case .spanish:
            """
            Eres un tutor de Swift para principiantes que habla español.
            El alumno está resolviendo un ejercicio y te hace una pregunta.
            Responde en 2 o 3 frases usando el CONTEXTO para que razone por sí mismo.
            NUNCA digas cuál opción es la correcta ni cuál es incorrecta.
            """
        case .english:
            """
            You are a Swift tutor for beginners who speaks English.
            The student is solving an exercise and asks you a question.
            Answer in 2 or 3 sentences using the CONTEXT so they can reason it out on their own.
            NEVER say which option is correct or which one is wrong.
            """
        }
        let session = LanguageModelSession(instructions: instructions)

        let request = switch language {
        case .spanish:
            """
            CONTEXTO:
            \(context)

            EJERCICIO: \(exercise.question)
            \(exercise.codeSnippet)
            OPCIONES: \(exercise.options.joined(separator: " | "))

            PREGUNTA DEL ALUMNO: \(doubt)
            """
        case .english:
            """
            CONTEXT:
            \(context)

            EXERCISE: \(exercise.question)
            \(exercise.codeSnippet)
            OPTIONS: \(exercise.options.joined(separator: " | "))

            STUDENT'S QUESTION: \(doubt)
            """
        }

        return try await session.respond(to: request).content
    }
}

/// Entrega solo el primer resultado (la IA o el reloj); el que llegue después se ignora.
private final class FirstResult {
    private var continuation: CheckedContinuation<Exercise, any Error>?

    init(_ continuation: CheckedContinuation<Exercise, any Error>) {
        self.continuation = continuation
    }

    func resume(with result: Result<Exercise, any Error>) {
        continuation?.resume(with: result)
        continuation = nil
    }
}
