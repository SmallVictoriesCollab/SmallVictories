import Foundation
import Observation

@MainActor
@Observable
final class IntroductionState {
    enum Phase: Equatable {
        case hard
        case easy(Int)
        case result
    }

    let hardQuestion = IntroductionContent.hardQuestion
    let steps = IntroductionContent.easySteps
    private(set) var phase: Phase = .hard
    private(set) var selectedOption: Int?
    private(set) var submittedAnswer: String?
    private(set) var usedHelp = false

    var answer = ""

    var currentQuestion: IntroQuestion {
        guard case .easy(let index) = phase else { return hardQuestion }
        return steps[index]
    }

    var hasAnswered: Bool {
        currentQuestion.isOpen ? submittedAnswer != nil : selectedOption != nil
    }

    var isCorrect: Bool {
        let question = currentQuestion
        guard question.isOpen else { return selectedOption == question.correctOptionIndex }
        guard let submitted = submittedAnswer.flatMap(Self.number(from:)),
              let expected = question.correctAnswer.flatMap(Self.number(from:)) else { return false }
        return abs(submitted - expected) < 0.01
    }

    var canSubmit: Bool { Self.number(from: answer) != nil }

    func select(_ option: Int) {
        guard !hasAnswered else { return }
        selectedOption = option
    }

    func submit() {
        guard canSubmit, !hasAnswered else { return }
        submittedAnswer = answer
    }

    func retry() {
        selectedOption = nil
        submittedAnswer = nil
    }

    func startHelp() {
        usedHelp = true
        retry()
        answer = ""
        phase = .easy(0)
    }

    func next() {
        guard isCorrect else { return }
        retry()
        switch phase {
        case .hard:
            phase = .result
        case .easy(let index):
            phase = index + 1 < steps.count ? .easy(index + 1) : .hard
        case .result:
            break
        }
    }

    func restart() {
        phase = .hard
        retry()
        answer = ""
        usedHelp = false
    }

    private static func number(from text: String) -> Double? {
        let cleaned = text
            .replacingOccurrences(of: ",", with: ".")
            .filter { $0.isNumber || $0 == "." }
        return Double(cleaned)
    }
}
