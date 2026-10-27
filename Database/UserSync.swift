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
/// Solo las builds del estudio llegan aquí (StudyConfig.usesDatabase), así que todo usuario es participante.
private struct RemoteUser: Encodable {
    let id: UUID

    enum CodingKeys: String, CodingKey {
        case id = "Id_user_from_ios"
    }
}

enum UserSync {
    /// Crea la cuenta en Supabase. Si ya existía, Supabase responde "duplicado" y se da por bueno.
    /// insert con `returning: .minimal` solo necesita permiso de insertar (upsert necesitaría leer la tabla).
    /// Devuelve false si no se pudo (p. ej. sin red) o si la build no usa la base de datos.
    @discardableResult
    static func register() async -> Bool {
        // La build pública y los tests de UI no suben nada.
        guard StudyConfig.usesDatabase, !ProcessInfo.processInfo.arguments.contains("-uiTesting") else { return false }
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
