//
//  SettingsView.swift
//  SmallVictories
//

import SwiftUI
import UIKit

/// Configuración del alumno: su identificador anónimo y un correo al investigador para dejar de participar.
/// Los datos los borra el investigador en Supabase con ese identificador; la app no puede borrar.
struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss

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
                    Text("Es anónimo: no está unido a tu nombre. Con él se encuentran tus datos si pides que se borren.")
                }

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
