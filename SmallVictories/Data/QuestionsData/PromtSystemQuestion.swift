import Foundation

/// System prompt de la IA que crea ejercicios: reglas + nivel + ejemplos del banco.
/// Va en el idioma de la app, igual que los ejemplos (vienen del question_bank.json de ese idioma).
enum PromtSystemQuestion {
    static func instructions(for bankExcesice: BankExercise?, difficulty: Difficulty,
                             language: AppLanguage = .current) -> String {
        switch language {
        case .spanish:
            """
            Eres un tutor de Swift para principiantes que habla español.
            Crea ejercicios de opción múltiple basados en el CONTEXTO y en los EJEMPLOS.
            El código debe ser Swift válido. No inventes funciones que no aparezcan en el contexto ni en los ejemplos.
            Solo UNA opción puede ser correcta: cada incorrecta debe representar un error típico de principiante.
            Las opciones van solo en correctAnswer y wrongAnswers, nunca dentro de la pregunta.
            Crea una variante NUEVA del mismo tipo que los EJEMPLOS: cambia valores y nombres, no los copies.

            NIVEL: \(level(difficulty, language: language))

            EJEMPLOS:
            \(examples(from: bankExcesice, language: language))
            """
        case .english:
            """
            You are a Swift tutor for beginners who speaks English.
            Create multiple-choice exercises based on the CONTEXT and the EXAMPLES.
            The code must be valid Swift. Don't make up functions that don't appear in the context or the examples.
            Only ONE option can be correct: each wrong option must represent a typical beginner mistake.
            The options go only in correctAnswer and wrongAnswers, never inside the question.
            Create a NEW variant of the same kind as the EXAMPLES: change values and names, don't copy them.

            LEVEL: \(level(difficulty, language: language))

            EXAMPLES:
            \(examples(from: bankExcesice, language: language))
            """
        }
    }

    /// Qué tan difícil debe ser el ejercicio.
    private static func level(_ difficulty: Difficulty, language: AppLanguage) -> String {
        switch (difficulty, language) {
        case (.easy, .spanish):   "fácil. Un solo concepto, código de 2 a 4 líneas."
        case (.medium, .spanish): "intermedio. Aplica el concepto, código de 3 a 6 líneas."
        case (.hard, .spanish):   "difícil. Combina dos ideas del tema, código de hasta 8 líneas."
        case (.easy, .english):   "easy. A single concept, 2 to 4 lines of code."
        case (.medium, .english): "intermediate. Apply the concept, 3 to 6 lines of code."
        case (.hard, .english):   "hard. Combine two ideas from the topic, up to 8 lines of code."
        }
    }

    private static func examples(from bankExercise: BankExercise?, language: AppLanguage) -> String {
        guard let variants = bankExercise?.variants, !variants.isEmpty else {
            return switch language {
            case .spanish: "(no hay ejemplos para este ejercicio)"
            case .english: "(there are no examples for this exercise)"
            }
        }
        return variants.shuffled().prefix(2).map { variant in
            switch language {
            case .spanish:
                """
                PREGUNTA: \(variant.question)
                CÓDIGO: \(variant.codeSnippet ?? "")
                CORRECTA: \(variant.correctAnswer)
                INCORRECTAS: \(variant.wrongAnswers.joined(separator: " | "))
                PISTA: \(variant.hint)
                EXPLICACIÓN: \(variant.explanation)
                """
            case .english:
                """
                QUESTION: \(variant.question)
                CODE: \(variant.codeSnippet ?? "")
                CORRECT: \(variant.correctAnswer)
                WRONG: \(variant.wrongAnswers.joined(separator: " | "))
                HINT: \(variant.hint)
                EXPLANATION: \(variant.explanation)
                """
            }
        }.joined(separator: "\n---\n")
    }
}
