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
/// y se sube a la tabla `attempts` cuando hay conexión; `uploadedAt == nil` = pendiente.
@Model
final class PendingAttempt {
    #Unique<PendingAttempt>([\.id])

    /// Lo genera el teléfono: si el envío se repite, Supabase no lo duplica.
    var id: UUID
    var userId: UUID
    var participantCode: String?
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
    var startedAt: Date
    var endedAt: Date
    var uploadedAt: Date?

    init(mode: StudyMode, topicId: String, prompt: String, difficulty: Difficulty,
         result: AttemptResult, livesLeft: Int?, hintUsed: Bool, docsOpened: Bool,
         promptsUsed: Int, source: String?, startedAt: Date, endedAt: Date = .now) {
        self.id = UUID()
        self.userId = ParticipantID.current
        self.participantCode = ParticipantID.code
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
        self.startedAt = startedAt
        self.endedAt = endedAt
    }
}
