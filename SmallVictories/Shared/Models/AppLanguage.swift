//
//  AppLanguage.swift
//  SmallVictories
//

import Foundation
import NaturalLanguage

/// Idioma de la app. La interfaz (Localizable.xcstrings) y el contenido (question_bank.json y knowledge.json,
/// uno por idioma en es.lproj / en.lproj) se cargan en el idioma del teléfono, salvo que el alumno elija otro
/// en Configuración. iOS decide el idioma al abrir la app, así que un cambio se ve la próxima vez que se abra.
enum AppLanguage: String, CaseIterable, Identifiable {
    case spanish = "es"
    case english = "en"

    /// Lo que eligió el alumno en Configuración. Sin valor = el idioma del teléfono.
    static let choiceKey = "appLanguage"
    /// Lista de idiomas que iOS consulta al abrir la app. Guardada en los ajustes de la app, solo cambia esta app.
    static let systemKey = "AppleLanguages"

    /// Idioma con el que se cargó la app: el de los JSON que se leyeron y el que habla la IA.
    static let current = AppLanguage(rawValue: Bundle.main.preferredLocalizations.first ?? "") ?? .spanish

    var id: Self { self }

    /// En su propio idioma, para que se reconozca aunque la app esté en el otro.
    var name: String {
        switch self {
        case .spanish: "Español"
        case .english: "English"
        }
    }

    /// Para los embeddings de VectorIndex: el mismo idioma que knowledge.json.
    var naturalLanguage: NLLanguage {
        switch self {
        case .spanish: .spanish
        case .english: .english
        }
    }

    static func choice(in defaults: UserDefaults = .standard) -> AppLanguage? {
        defaults.string(forKey: choiceKey).flatMap(AppLanguage.init(rawValue:))
    }

    /// Guarda la elección para la próxima vez que se abra la app. nil vuelve al idioma del teléfono.
    static func choose(_ language: AppLanguage?, in defaults: UserDefaults = .standard) {
        if let language {
            defaults.set(language.rawValue, forKey: choiceKey)
            defaults.set([language.rawValue], forKey: systemKey)
        } else {
            defaults.removeObject(forKey: choiceKey)
            defaults.removeObject(forKey: systemKey)
        }
    }
}
