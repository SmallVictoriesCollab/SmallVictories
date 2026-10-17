//
//  Theme.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 11/10/26.
//

import SwiftUI

/// Estilo de cada dificultad. Son los mismos colores e íconos del tutorial,
/// para que el alumno reconozca el nivel en cualquier pantalla.
extension Difficulty {
    var title: String {
        switch self {
        case .easy:   String(localized: "Fácil")
        case .medium: String(localized: "Intermedio")
        case .hard:   String(localized: "Difícil")
        }
    }

    var sectionTitle: String {
        switch self {
        case .easy:   String(localized: "Fáciles")
        case .medium: String(localized: "Intermedios")
        case .hard:   String(localized: "Difíciles")
        }
    }

    var symbol: String {
        switch self {
        case .easy:   "leaf.fill"
        case .medium: "hammer.fill"
        case .hard:   "flame.fill"
        }
    }

    var color: Color {
        switch self {
        case .easy:   .green
        case .medium: .teal
        case .hard:   .orange
        }
    }
}

/// Etiqueta en forma de cápsula: "🌿 Fácil", "🔥 Difícil"…
struct DifficultyBadge: View {
    let difficulty: Difficulty

    var body: some View {
        Label(difficulty.title, systemImage: difficulty.symbol)
            .font(.footnote.bold())
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .foregroundStyle(difficulty.color)
            .background(difficulty.color.opacity(0.15), in: .capsule)
    }
}

/// Dato pequeño con ícono (vidas, tiempo, prompts…).
struct StatChip: View {
    let text: String
    let systemImage: String
    let color: Color

    var body: some View {
        Label(text, systemImage: systemImage)
            .font(.subheadline.bold())
            .monospacedDigit()
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .foregroundStyle(color)
            .background(color.opacity(0.12), in: .capsule)
    }
}

extension View {
    /// Tarjeta redondeada. Con `tint` el fondo toma ese color suave (intro, pista, resultado…).
    func card(tint: Color? = nil) -> some View {
        padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(tint.map { $0.opacity(0.12) } ?? Color(.secondarySystemGroupedBackground))
            }
    }
}

extension String {
    /// "sintaxis básica de while" → "Sintaxis básica de while" (solo para mostrar; el prompt original no cambia).
    var sentenceCased: String {
        prefix(1).uppercased() + dropFirst()
    }
}
