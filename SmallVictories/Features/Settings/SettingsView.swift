//
//  SettingsView.swift
//  SmallVictories
//

import SwiftUI
import UIKit

/// Configuración del alumno: el idioma y su identificador anónimo. En la build del estudio también un correo al
/// investigador para dejar de participar: los datos los borra él en Supabase con ese identificador.
/// En la build pública no se sube nada, así que no hay nada que borrar.
struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    /// nil = el idioma del teléfono.
    @State private var language = AppLanguage.choice()

    private let participantID = ParticipantID.current.uuidString

    /// Correo al investigador con el identificador ya escrito.
    private var mailLink: URL? {
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = ConsentContent.contact
        components.queryItems = [
            URLQueryItem(name: "subject", value: String(localized: "SmallVictories: dejar de participar")),
            URLQueryItem(name: "body", value: String(localized: "Quiero dejar de participar en el estudio. Mi identificador es: \(participantID)")),
        ]
        return components.url
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Idioma", selection: $language) {
                        Text("Idioma del teléfono").tag(AppLanguage?.none)
                        ForEach(AppLanguage.allCases) { language in
                            Text(verbatim: language.name).tag(Optional(language))
                        }
                    }
                    .accessibilityIdentifier("settings.language")
                } footer: {
                    Text("Cambia la interfaz y los ejercicios. Se aplica la próxima vez que abras la app.")
                }

                Section {
                    Text(participantID)
                        .font(.callout.monospaced())
                        .textSelection(.enabled)
                        .accessibilityIdentifier("settings.id")
                    Button("Copiar identificador", systemImage: "doc.on.doc") {
                        UIPasteboard.general.string = participantID
                    }
                } header: {
                    Text("Tu identificador")
                } footer: {
                    if StudyConfig.usesDatabase {
                        Text("Es anónimo: no está unido a tu nombre. Con él se encuentran tus datos si pides que se borren.")
                    }
                }

                if StudyConfig.usesDatabase {
                    Section {
                        if let mailLink {
                            Link(destination: mailLink) {
                                Label("Escribir al investigador", systemImage: "envelope")
                            }
                            .accessibilityIdentifier("settings.mail")
                        }
                    } header: {
                        Text("Dejar de participar")
                    } footer: {
                        Text("Escríbele al investigador (\(ConsentContent.contact)) con tu identificador y él borrará tu cuenta y todos tus datos.")
                    }
                }
            }
            .onChange(of: language) {
                AppLanguage.choose(language)
            }
            .navigationTitle("Configuración")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Listo") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    SettingsView()
}
