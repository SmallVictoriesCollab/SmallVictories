//
//  UserSync.swift
//  SmallVictories
//

import Foundation
import Supabase

/// Identificador de este teléfono en el estudio. Se crea la primera vez y se reutiliza siempre,
/// para que las dos fases (A y B) queden con el mismo participante.
enum ParticipantID {
    static let storageKey = "participantID"
    /// Código del participante (P01, P02…) que pone el investigador en el panel oculto.
    static let codeKey = "participantCode"

    /// nil si el investigador todavía no lo puso.
    static var code: String? {
        let code = UserDefaults.standard.string(forKey: codeKey)?.trimmingCharacters(in: .whitespaces)
        return code?.isEmpty == false ? code : nil
    }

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

/// Fila de la tabla `User`. `created_at` lo pone Supabase.
private struct RemoteUser: Encodable {
    let id: UUID

    enum CodingKeys: String, CodingKey {
        case id = "Id_user_from_ios"
    }
}

enum UserSync {
    /// Registra al participante en Supabase. Si ya existía, Supabase responde "duplicado" y se da por bueno.
    /// insert con `returning: .minimal` solo necesita permiso de insertar (upsert necesitaría leer la tabla).
    /// Devuelve false si no se pudo (p. ej. sin red).
    @discardableResult
    static func register() async -> Bool {
        let user = RemoteUser(id: ParticipantID.current)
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
