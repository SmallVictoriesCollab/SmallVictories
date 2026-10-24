//
//  ConsentView.swift
//  SmallVictories
//

import SwiftUI

/// Consentimiento informado. Sale antes que todo (RootView) y hasta aceptarlo
/// no se registra ni se sube nada (ContentView registra al participante después).
struct ConsentView: View {
    @AppStorage(ConsentContent.versionKey) private var acceptedVersion = 0
    @AppStorage(ConsentContent.acceptedAtKey) private var acceptedAt: Double = 0
    @State private var hasRead = false
    @State private var declined = false

    var body: some View {
        Group {
            if declined {
                declinedMessage
            } else {
                form
            }
        }
        .background(Color(.systemGroupedBackground))
    }

    private var form: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                header
                ForEach(ConsentContent.sections) { section in
                    sectionCard(section)
                }
                Text("Versión \(ConsentContent.version)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
            .padding(20)
            .frame(maxWidth: 600)
            .frame(maxWidth: .infinity)
        }
        // Los botones quedan siempre a la vista; el texto se desplaza detrás.
        .safeAreaInset(edge: .bottom) { actions }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: "checkmark.shield.fill")
                .font(.system(size: 44))
                .foregroundStyle(.blue)
            Text("Antes de empezar")
                .font(.largeTitle.bold())
            Text("SmallVictories es parte de una investigación. Lee cómo funciona y decide si quieres participar.")
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 8)
    }

    private func sectionCard(_ section: ConsentSection) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: section.symbol)
                .font(.title3)
                .foregroundStyle(.blue)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 4) {
                Text(section.title)
                    .font(.headline)
                Text(section.message)
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
        }
        .card()
    }

    private var actions: some View {
        VStack(spacing: 12) {
            // Casilla y no Toggle: en un consentimiento se espera "marcar que leíste".
            Button {
                hasRead.toggle()
            } label: {
                Label("Leí y entendí la información", systemImage: hasRead ? "checkmark.square.fill" : "square")
                    .font(.subheadline.bold())
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(hasRead ? .isSelected : [])
            .accessibilityIdentifier("consent.read")

            Button(action: accept) {
                Text("Acepto participar")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(!hasRead)
            .accessibilityIdentifier("consent.accept")

            Button("No acepto") { declined = true }
                .accessibilityIdentifier("consent.decline")
        }
        .padding(20)
        .frame(maxWidth: 600)
        .frame(maxWidth: .infinity)
        .background(.bar)
    }

    private var declinedMessage: some View {
        VStack(spacing: 20) {
            Image(systemName: "hand.raised.fill")
                .font(.system(size: 52))
                .foregroundStyle(.secondary)
            Text("No hay problema")
                .font(.title.bold())
            Text("Sin tu consentimiento no puedes usar la app del estudio y no se registra ningún dato tuyo. Si cambias de opinión, vuelve a leer la información.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Button("Volver a leer") { declined = false }
                .buttonStyle(.bordered)
                .accessibilityIdentifier("consent.review")
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func accept() {
        acceptedAt = Date.now.timeIntervalSince1970
        acceptedVersion = ConsentContent.version
    }
}

#Preview {
    ConsentView()
}
