//
//  PendingAttempt.swift
//  SmallVictories
//

import Foundation
import SwiftData

/// Cómo terminó un intento. Los valores coinciden con el check de `attempts.result` en Supabase.
enum AttemptResult: String {
    case correct
    case wrong
    case timeout
    /// Salió del ejercicio sin responder.
    case abandoned
}

/// Un intento de ejercicio guardado en el teléfono. Se crea al terminar el intento
/// y se sube a las tablas `attempts` y `attempt_details` cuando hay conexión; `uploadedAt == nil` = pendiente.
@Model
final class PendingAttempt {
    #Unique<PendingAttempt>([\.id])

    /// Lo genera el teléfono: si el envío se repite, Supabase no lo duplica.
    var id: UUID
    var userId: UUID
    var modeRaw: String
    var topicId: String
    var prompt: String
    var difficultyRaw: String
    var resultRaw: String
    /// Solo en los difíciles (jefe).
    var livesLeft: Int?
    var hintUsed: Bool
    var docsOpened: Bool
    var promptsUsed: Int
    var source: String?

    // Detalle (tabla `attempt_details`). Opcionales para que los intentos guardados
    // con una versión anterior de la app se migren solos (quedan en nil y no suben detalle).
    /// Ronda del ejercicio: todas las respuestas de una ronda del jefe comparten este id.
    var runId: UUID?
    /// Pregunta de la ronda (1…3 en el jefe; 1 en fáciles e intermedios).
    var step: Int?
    /// Versión de la app que generó el intento, p. ej. "0.6.0 (1)".
    var appVersion: String?
    /// El ejercicio tal como lo vio el alumno, para revisar si la IA se equivocó.
    var question: String?
    var codeSnippet: String?
    var correctAnswer: String?

    var startedAt: Date
    var endedAt: Date
    var uploadedAt: Date?

    init(mode: StudyMode, topicId: String, prompt: String, difficulty: Difficulty,
         result: AttemptResult, livesLeft: Int?, hintUsed: Bool, docsOpened: Bool,
         promptsUsed: Int, source: String?, runId: UUID?, step: Int?, exercise: Exercise?,
         startedAt: Date, endedAt: Date = .now) {
        self.id = UUID()
        self.userId = ParticipantID.current
        self.modeRaw = mode.rawValue
        self.topicId = topicId
        self.prompt = prompt
        self.difficultyRaw = difficulty.rawValue
        self.resultRaw = result.rawValue
        self.livesLeft = livesLeft
        self.hintUsed = hintUsed
        self.docsOpened = docsOpened
        self.promptsUsed = promptsUsed
        self.source = source
        self.runId = runId
        self.step = step
        self.appVersion = Bundle.main.appVersion
        self.question = exercise?.question
        // Sin código se guarda nil y no "", para que en Supabase quede vacío.
        self.codeSnippet = exercise.flatMap { $0.codeSnippet.isEmpty ? nil : $0.codeSnippet }
        self.correctAnswer = exercise?.correctAnswer
        self.startedAt = startedAt
        self.endedAt = endedAt
    }
}

extension Bundle {
    /// "0.6.0 (1)": versión visible (MARKETING_VERSION) + número de build (CURRENT_PROJECT_VERSION).
    var appVersion: String {
        let version = infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"
        let build = infoDictionary?["CFBundleVersion"] as? String ?? "?"
        return "\(version) (\(build))"
    }
}
