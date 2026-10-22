//
//  AttemptSync.swift
//  SmallVictories
//

import Foundation
import Supabase
import SwiftData

/// Fila de la tabla `attempts`. `uploaded_at` lo pone Supabase.
private struct RemoteAttempt: Encodable {
    let id: UUID
    let userId: UUID
    let participantCode: String?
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
        case participantCode = "participant_code"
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
        participantCode = attempt.participantCode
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

enum AttemptSync {
    /// Evita dos envíos a la vez (p. ej. termina un intento justo cuando la app vuelve al frente).
    private static var isUploading = false

    /// Código de Postgres para "ya existe una fila con ese id".
    static let duplicateKey = "23505"

    /// Sube los intentos pendientes uno por uno, en orden. Si uno falla (p. ej. sin red), ese y los
    /// siguientes se quedan pendientes para la próxima vez.
    /// Se usa insert y no upsert: upsert necesita leer la tabla y la app solo tiene permiso de insertar.
    static func upload(in context: ModelContext) async {
        // Los tests de UI no suben nada para no ensuciar la base de datos.
        guard !ProcessInfo.processInfo.arguments.contains("-uiTesting"), !isUploading else { return }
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
        for attempt in pending {
            do {
                try await client.from("attempts")
                    .insert(RemoteAttempt(attempt), returning: .minimal)
                    .execute()
            } catch let error as PostgrestError where error.code == duplicateKey {
                // Ya estaba en Supabase: un envío anterior llegó pero no se alcanzó a marcar.
            } catch {
                print("Supabase: no se pudieron subir los intentos:", error)
                break
            }
            attempt.uploadedAt = .now
            try? context.save()
            uploaded += 1
        }
        print("Supabase: \(uploaded) de \(pending.count) intento(s) subido(s)")
    }
}
