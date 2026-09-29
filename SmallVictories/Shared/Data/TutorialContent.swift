enum TutorialContent {
    /// A single source of content for the tutorial and its previews.
    static let steps: [TutorialStep] = [
        TutorialStep(
            id: "welcome",
            title: "Una pequeña victoria a la vez",
            message: "Bienvenido a SmallVictories. Aprende Swift con pequeños retos y construye tu conocimiento paso a paso.",
            symbol: "sparkles"
        ),
        TutorialStep(
            id: "foundations",
            title: "Empieza por los fundamentos",
            message: "Conoce las constantes, los tipos de datos y los valores opcionales. Cada concepto es una base para el siguiente.",
            symbol: "square.stack.3d.up.fill"
        ),
        TutorialStep(
            id: "practice",
            title: "Lee, piensa y practica",
            message: "Los retos combinan preguntas y ejemplos de código. Por ejemplo, en Swift usamos let para declarar un valor que no cambiará.",
            symbol: "chevron.left.forwardslash.chevron.right",
            codeExample: "let smallVictory = \"Aprender algo nuevo\""
        ),
        TutorialStep(
            id: "progress",
            title: "Cada paso cuenta",
            message: "La idea es reforzar lo que sabes con cada reto. Avanza a tu ritmo y vuelve a los conceptos que quieras practicar.",
            symbol: "flag.checkered"
        )
    ]
}
