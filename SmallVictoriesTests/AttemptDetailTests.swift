//
//  AttemptDetailTests.swift
//  SmallVictoriesTests
//
//  Lo que se sube a `attempt_details`: los nombres tienen que coincidir con las columnas de Supabase,
//  y los intentos guardados con una versión anterior de la app no suben detalle.
//

import Foundation
import Testing
@testable import SmallVictories

@MainActor
struct AttemptDetailTests {
    private func attempt(runId: UUID? = UUID(), step: Int? = 2, codeSnippet: String = "print(1)",
                         withExercise: Bool = true) -> PendingAttempt {
        let exercise = Exercise(question: "¿Qué imprime este código?", codeSnippet: codeSnippet,
                                correctAnswer: "1", wrongAnswers: ["0", "2"], hint: "", explanation: "")
        return PendingAttempt(mode: .linear, topicId: "ciclos", prompt: "p", difficulty: .hard, result: .wrong,
                              livesLeft: 1, hintUsed: false, docsOpened: false, promptsUsed: 0, source: "ai",
                              runId: runId, step: step, exercise: withExercise ? exercise : nil, startedAt: .now)
    }

    private func jsonKeys(_ detail: RemoteAttemptDetail) throws -> Set<String> {
        let object = try JSONSerialization.jsonObject(with: JSONEncoder().encode(detail))
        return Set(try #require(object as? [String: Any]).keys)
    }

    @Test func detailUsesTheSupabaseColumnNames() throws {
        let pending = attempt()
        let detail = try #require(RemoteAttemptDetail(pending))

        #expect(try jsonKeys(detail) == ["attempt_id", "run_id", "step", "question",
                                         "code_snippet", "correct_answer", "app_version"])
        #expect(detail.attemptId == pending.id)
        #expect(detail.runId == pending.runId)
        #expect(detail.step == 2)
        #expect(detail.correctAnswer == "1")
    }

    @Test func exerciseWithoutCodeSendsNoSnippet() throws {
        let detail = try #require(RemoteAttemptDetail(attempt(codeSnippet: "")))
        #expect(detail.codeSnippet == nil)
        #expect(try !jsonKeys(detail).contains("code_snippet"))
    }

    @Test func attemptsFromOlderVersionsHaveNoDetail() {
        #expect(RemoteAttemptDetail(attempt(runId: nil, step: nil, withExercise: false)) == nil)
    }
}
