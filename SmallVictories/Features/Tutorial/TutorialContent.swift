//
//  TutorialContent.swift
//  SmallVictories
//

import SwiftUI

struct TutorialStep: Identifiable {
    let id: String
    let symbol: String
    let color: Color
    let title: LocalizedStringResource
    let message: LocalizedStringResource
}

/// Textos del tutorial. Para añadir o cambiar pasos, edita solo esta lista.
enum TutorialContent {
    static let steps: [TutorialStep] = [
        TutorialStep(
            id: "welcome",
            symbol: "trophy.fill",
            color: .yellow,
            title: "Bienvenido a SmallVictories",
            message: "Aprende Swift, una pequeña victoria a la vez. Cada ejercicio lo genera una IA en tu iPhone, así que siempre hay algo nuevo que practicar."
        ),
        TutorialStep(
            id: "topics",
            symbol: "books.vertical.fill",
            color: .blue,
            title: "Elige un tema",
            message: "Cada tema, como el ciclo while o for-in, tiene ejercicios fáciles para practicar y retos difíciles para demostrar lo que sabes."
        ),
        TutorialStep(
            id: "easy",
            symbol: "leaf.fill",
            color: .green,
            title: "Practica con los fáciles",
            message: "Sin reloj ni vidas, y con pista si la necesitas. La primera vez que aciertas cada uno ganas un power-up para ese tema: una vida, +30 s, un prompt de IA o la documentación."
        ),
        TutorialStep(
            id: "hard",
            symbol: "flame.fill",
            color: .orange,
            title: "Enfrenta los difíciles",
            message: "Aquí tienes tiempo límite y vidas. No hay pista, pero puedes gastar prompts para preguntarle a la IA. Mientras responde, el reloj se congela."
        ),
        TutorialStep(
            id: "boss",
            symbol: "crown.fill",
            color: .purple,
            title: "Vence al jefe",
            message: "Supera todos los difíciles de un tema y ganarás una recompensa permanente para todo el curso: más vidas, más tiempo o más prompts."
        ),
        TutorialStep(
            id: "start",
            symbol: "sparkles",
            color: .pink,
            title: "Suma pequeñas victorias",
            message: "Revisa lo que has ganado en «Mis bonificaciones». No se trata de ir rápido, sino de entender cada paso."
        ),
    ]
}
