import Foundation

/// System prompt de la IA que crea ejercicios: reglas + nivel + ejemplos del banco.
enum PromtSystemQuestion {
    static func instructions(for bankExcesice: BankExercise?, difficulty: Difficulty) -> String {
        """
        Eres un tutor de Swift para principiantes que habla español.
        Crea ejercicios de opción múltiple basados en el CONTEXTO y en los EJEMPLOS.
        El código debe ser Swift válido. No inventes funciones que no aparezcan en el contexto ni en los ejemplos.
        Solo UNA opción puede ser correcta: cada incorrecta debe representar un error típico de principiante.
        Las opciones van solo en correctAnswer y wrongAnswers, nunca dentro de la pregunta.
        Crea una variante NUEVA del mismo tipo que los EJEMPLOS: cambia valores y nombres, no los copies.

        NIVEL: \(level(difficulty))

        EJEMPLOS:
        \(examples(from: bankExcesice))
        """
    }

    /// Qué tan difícil debe ser el ejercicio.
    private static func level(_ difficulty: Difficulty) -> String {
        switch difficulty {
        case .easy:   "fácil. Un solo concepto, código de 2 a 4 líneas."
        case .medium: "intermedio. Aplica el concepto, código de 3 a 6 líneas."
        case .hard:   "difícil. Combina dos ideas del tema, código de hasta 8 líneas."
        }
    }

    private static func examples(from bankExercise: BankExercise?) -> String {
        guard let variants = bankExercise?.variants, !variants.isEmpty else {
            return "(no hay ejemplos para este ejercicio)"
        }
        return variants.shuffled().prefix(2).map { variant in
            """
            PREGUNTA: \(variant.question)
            CÓDIGO: \(variant.codeSnippet ?? "")
            CORRECTA: \(variant.correctAnswer)
            INCORRECTAS: \(variant.wrongAnswers.joined(separator: " | "))
            PISTA: \(variant.hint)
            EXPLICACIÓN: \(variant.explanation)
            """
        }.joined(separator: "\n---\n")
    }
}
