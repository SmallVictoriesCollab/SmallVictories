//
//  AttemptSync.swift
//  SmallVictories
//

import Foundation
import Supabase
import SwiftData

/// Fila de la tabla `attempts`. `uploaded_at` lo pone Supabase.
/// El código del participante no va aquí: está en `User` y se une por `user_id`.
private struct RemoteAttempt: Encodable {
    let id: UUID
    let userId: UUID
    let mode: String
    let topicId: String
    let prompt: String
    let difficulty: String
    let result: String
    let livesLeft: Int?
    let hintUsed: Bool
    let docsOpened: Bool
    let promptsUsed: Int
    let source: String?
    let startedAt: Date
    let endedAt: Date

    enum CodingKeys: String, CodingKey {
        case id, mode, prompt, difficulty, result, source
        case userId = "user_id"
        case topicId = "topic_id"
        case livesLeft = "lives_left"
        case hintUsed = "hint_used"
        case docsOpened = "docs_opened"
        case promptsUsed = "prompts_used"
        case startedAt = "started_at"
        case endedAt = "ended_at"
    }

    init(_ attempt: PendingAttempt) {
        id = attempt.id
        userId = attempt.userId
        mode = attempt.modeRaw
        topicId = attempt.topicId
        prompt = attempt.prompt
        difficulty = attempt.difficultyRaw
        result = attempt.resultRaw
        livesLeft = attempt.livesLeft
        hintUsed = attempt.hintUsed
        docsOpened = attempt.docsOpened
        promptsUsed = attempt.promptsUsed
        source = attempt.source
        startedAt = attempt.startedAt
        endedAt = attempt.endedAt
    }
}

/// Fila de la tabla `attempt_details` (uno a uno con `attempts`). `uploaded_at` lo pone Supabase.
struct RemoteAttemptDetail: Encodable {
    let attemptId: UUID
    let runId: UUID
    let step: Int
    let question: String
    let codeSnippet: String?
    let correctAnswer: String
    let appVersion: String?

    enum CodingKeys: String, CodingKey {
        case step, question
        case attemptId = "attempt_id"
        case runId = "run_id"
        case codeSnippet = "code_snippet"
        case correctAnswer = "correct_answer"
        case appVersion = "app_version"
    }

    /// nil si el intento no tiene detalle (se guardó con una versión anterior de la app).
    init?(_ attempt: PendingAttempt) {
        guard let runId = attempt.runId, let step = attempt.step,
              let question = attempt.question, let correctAnswer = attempt.correctAnswer else { return nil }
        attemptId = attempt.id
        self.runId = runId
        self.step = step
        self.question = question
        codeSnippet = attempt.codeSnippet
        self.correctAnswer = correctAnswer
        appVersion = attempt.appVersion
    }
}

enum AttemptSync {
    /// Evita dos envíos a la vez (p. ej. termina un intento justo cuando la app vuelve al frente).
    private static var isUploading = false

    /// Código de Postgres para "ya existe una fila con ese id".
    static let duplicateKey = "23505"

    /// true si el error es de conexión (sin red o servidor caído): los siguientes también fallarían,
    /// así que se corta y se reintenta la próxima vez.
    /// false si Supabase rechazó este intento: se deja pendiente y se sigue con los demás,
    /// para que un intento con problema no detenga la cola.
    static func isConnectionError(_ error: Error) -> Bool {
        if error is URLError { return true }
        if let error = error as? HTTPError { return error.response.statusCode >= 500 }
        return false
    }

    /// Sube los intentos pendientes uno por uno, en orden. Sin conexión se detiene y el resto se queda
    /// pendiente para la próxima vez; si Supabase rechaza uno, ese se queda pendiente y se sigue con los demás.
    /// Se usa insert y no upsert: upsert necesita leer la tabla y la app solo tiene permiso de insertar.
    static func upload(in context: ModelContext) async {
        // La build pública y los tests de UI no suben nada.
        guard StudyConfig.usesDatabase, !ProcessInfo.processInfo.arguments.contains("-uiTesting"),
              !isUploading else { return }
        // Sin consentimiento no se sube ni se registra nada.
        guard ConsentContent.isAccepted else { return }
        isUploading = true
        defer { isUploading = false }

        let descriptor = FetchDescriptor<PendingAttempt>(
            predicate: #Predicate { $0.uploadedAt == nil },
            sortBy: [SortDescriptor(\.startedAt)]
        )
        guard let pending = try? context.fetch(descriptor), !pending.isEmpty else { return }

        // attempts.user_id apunta a User: si el registro del usuario falló sin red, se reintenta aquí.
        guard await UserSync.register() else { return }

        var uploaded = 0
        var rejected = 0
        for attempt in pending {
            // Primero el intento y luego su detalle (attempt_details.attempt_id apunta a attempts).
            // Solo se marca como subido cuando entraron los dos; si se corta la red en medio,
            // la próxima vez el intento responde "ya existe" y se sube el detalle que faltaba.
            do {
                try await insert(RemoteAttempt(attempt), into: "attempts")
                if let detail = RemoteAttemptDetail(attempt) {
                    try await insert(detail, into: "attempt_details")
                }
            } catch {
                print("Supabase: no se pudo subir el intento \(attempt.id):", error)
                if isConnectionError(error) { break }
                // Sin marcarlo como subido: se reintenta la próxima vez.
                rejected += 1
                continue
            }
            attempt.uploadedAt = .now
            try? context.save()
            uploaded += 1
        }
        print("Supabase: \(uploaded) de \(pending.count) intento(s) subido(s), \(rejected) rechazado(s)")
    }

    /// Inserta una fila; si ya estaba (un envío anterior llegó pero no se alcanzó a marcar), no es error.
    private static func insert(_ row: some Encodable, into table: String) async throws {
        do {
            try await client.from(table)
                .insert(row, returning: .minimal)
                .execute()
        } catch let error as PostgrestError where error.code == duplicateKey {
            // Ya estaba en Supabase.
        }
    }
}
