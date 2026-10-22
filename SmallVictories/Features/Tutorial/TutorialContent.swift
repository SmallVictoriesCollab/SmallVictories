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

/// Textos del tutorial. Para añadir o cambiar pasos, edita `common`; las reglas de cada modo están en `pathStep`.
enum TutorialContent {
    /// Pasos comunes + el paso que explica las reglas del modo del estudio (antes del último).
    static func steps(for mode: StudyMode) -> [TutorialStep] {
        var steps = common
        steps.insert(pathStep(for: mode), at: steps.count - 1)
        return steps
    }

    static var firstStepId: String { common.first?.id ?? "" }

    private static func pathStep(for mode: StudyMode) -> TutorialStep {
        switch mode {
        case .linear:
            TutorialStep(
                id: "path",
                symbol: "arrow.forward.circle.fill",
                color: .indigo,
                title: "Sigue el camino",
                message: "Los ejercicios se desbloquean uno por uno: primero los fáciles, luego los intermedios y al final el jefe. Al vencer al jefe se abre el siguiente tema."
            )
        case .autonomy:
            TutorialStep(
                id: "path",
                symbol: "map.fill",
                color: .indigo,
                title: "Tú eliges el camino",
                message: "Todos los temas y ejercicios están abiertos. Hazlos en el orden que quieras: puedes ir directo al jefe o volver a los fáciles cuando lo necesites."
            )
        }
    }

    private static let common: [TutorialStep] = [
        TutorialStep(
            id: "welcome",
            symbol: "trophy.fill",
            color: .yellow,
            title: "Bienvenido a SmallVictories",
            message: "Aprende Swift, una pequeña victoria a la vez. Cada ejercicio tiene varias versiones, así que al repetirlo siempre hay algo nuevo que practicar."
        ),
        TutorialStep(
            id: "topics",
            symbol: "books.vertical.fill",
            color: .blue,
            title: "Temas y ejercicios",
            message: "Cada tema tiene ejercicios fáciles para empezar, intermedios para practicar y retos difíciles para demostrar lo que sabes."
        ),
        TutorialStep(
            id: "easy",
            symbol: "leaf.fill",
            color: .green,
            title: "Empieza con los fáciles",
            message: "Son la introducción: lees un fragmento de la documentación y respondes un ejercicio sencillo, sin reloj ni vidas. Al completarlos todos desbloqueas la documentación del tema, que puedes abrir desde cualquier ejercicio."
        ),
        TutorialStep(
            id: "medium",
            symbol: "hammer.fill",
            color: .teal,
            title: "Practica con los intermedios",
            message: "Aplica lo aprendido en casos pequeños, también sin reloj y con pista. La primera vez que aciertas cada uno ganas un power-up para ese tema: una vida, +30 s o un prompt de IA."
        ),
        TutorialStep(
            id: "hard",
            symbol: "flame.fill",
            color: .orange,
            title: "Enfrenta los difíciles",
            message: "Cada uno es una ronda de 3 preguntas con tiempo límite y las mismas vidas. Si fallas y te quedan vidas, esa opción se marca en rojo y sigues con la misma pregunta. No hay pista, pero puedes gastar prompts para preguntarle a la IA; mientras responde, el reloj se congela."
        ),
        TutorialStep(
            id: "boss",
            symbol: "crown.fill",
            color: .purple,
            title: "Vence al jefe",
            message: "Cada difícil que superes por primera vez te da una recompensa permanente para todos los temas: más vidas, más tiempo o más prompts. Supéralos todos para vencer al jefe del tema."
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
