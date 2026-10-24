//
//  ConsentContent.swift
//  SmallVictories
//

import SwiftUI

struct ConsentSection: Identifiable {
    let id: String
    let symbol: String
    let title: LocalizedStringResource
    let message: LocalizedStringResource
}

/// Textos del consentimiento informado. Si cambias algo importante del texto, sube `version`:
/// la app volverá a pedir el consentimiento a todos antes de dejarlos entrar.
enum ConsentContent {
    static let version = 1
    /// Versión que aceptó el alumno (0 = todavía no acepta).
    static let versionKey = "consentVersion"
    /// Cuándo aceptó (segundos desde 1970).
    static let acceptedAtKey = "consentAcceptedAt"

    // TODO: completar antes del piloto.
    static let researcher = "Enrique Antonio Pires Rodríguez"
    static let institution = "Tec de Monterrey"
    static let contact = "A01424547@tec.mx"

    static var isAccepted: Bool {
        UserDefaults.standard.integer(forKey: versionKey) >= version
    }

    /// Como recién instalada (lo usan los tests de UI).
    static func reset() {
        UserDefaults.standard.removeObject(forKey: versionKey)
        UserDefaults.standard.removeObject(forKey: acceptedAtKey)
    }

    static let sections: [ConsentSection] = [
        ConsentSection(
            id: "what",
            symbol: "iphone",
            title: "Qué harás",
            message: "Usarás la app durante unas tres semanas para resolver ejercicios de Swift y contestarás algunos cuestionarios breves y anónimos. No se evalúa a ti: se estudia la app."
        ),
        ConsentSection(
            id: "data",
            symbol: "chart.bar.doc.horizontal",
            title: "Qué datos se guardan",
            message: "Un identificador anónimo que crea la app y cada intento: qué ejercicio hiciste, si acertaste, cuánto tardaste y si usaste pistas, documentación o preguntas a la IA."
        ),
        ConsentSection(
            id: "notSaved",
            symbol: "eye.slash",
            title: "Qué no se guarda",
            message: "Tu nombre, tu correo, tu ubicación ni tus contactos. Tampoco el texto de lo que le preguntas a la IA: eso se procesa solo en tu teléfono."
        ),
        ConsentSection(
            id: "use",
            symbol: "lock.shield",
            title: "Para qué se usan",
            message: "Solo para esta investigación. Se guardan en un servidor protegido al que solo accede el investigador, y los resultados se publican en conjunto, nunca de forma individual."
        ),
        ConsentSection(
            id: "voluntary",
            symbol: "hand.raised",
            title: "Es voluntario",
            message: "Participar no afecta tus calificaciones. Puedes dejar de participar cuando quieras: escríbele al investigador (\(contact)) con tu identificador, que ves en Configuración, y él borrará todos tus datos."
        ),
        ConsentSection(
            id: "contact",
            symbol: "envelope",
            title: "Contacto",
            message: "\(researcher) · \(institution) · \(contact)"
        ),
    ]
}
