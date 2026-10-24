//
//  UserSync.swift
//  SmallVictories
//

import Foundation
import Supabase

/// Identificador de este teléfono en el estudio. Se crea la primera vez y se reutiliza siempre,
/// para que las dos fases (A y B) queden con el mismo participante. Es anónimo: no se une con su nombre.
enum ParticipantID {
    static let storageKey = "participantID"

    static var current: UUID {
        let defaults = UserDefaults.standard
        if let saved = defaults.string(forKey: storageKey), let id = UUID(uuidString: saved) {
            return id
        }
        let new = UUID()
        defaults.set(new.uuidString, forKey: storageKey)
        return new
    }
}

/// Fila de la tabla `User`. `created_at` lo pone Supabase (sirve como fecha del consentimiento).
private struct RemoteUser: Encodable {
    let id: UUID
    let isParticipant: Bool

    enum CodingKeys: String, CodingKey {
        case id = "Id_user_from_ios"
        case isParticipant = "is_participant"
    }
}

enum UserSync {
    /// Crea la cuenta en Supabase, marcada como participante o no según la build (StudyConfig).
    /// Si ya existía, Supabase responde "duplicado" y se da por bueno.
    /// insert con `returning: .minimal` solo necesita permiso de insertar (upsert necesitaría leer la tabla).
    /// Devuelve false si no se pudo (p. ej. sin red).
    @discardableResult
    static func register() async -> Bool {
        // Los tests de UI no suben nada para no ensuciar la base de datos.
        guard !ProcessInfo.processInfo.arguments.contains("-uiTesting") else { return false }
        let user = RemoteUser(id: ParticipantID.current, isParticipant: StudyConfig.isParticipantBuild)
        do {
            try await client.from("User")
                .insert(user, returning: .minimal)
                .execute()
            print("Supabase: usuario \(user.id) registrado")
            return true
        } catch let error as PostgrestError where error.code == AttemptSync.duplicateKey {
            print("Supabase: usuario \(user.id) ya estaba registrado")
            return true
        } catch {
            print("Supabase: no se pudo registrar el usuario:", error)
            return false
        }
    }
}
