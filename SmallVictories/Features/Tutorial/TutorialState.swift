import Observation

@MainActor
@Observable
final class TutorialState {
    let steps = TutorialContent.steps
    private(set) var currentIndex = 0

    var currentStep: TutorialStep { steps[currentIndex] }
    var isLastStep: Bool { currentIndex == steps.count - 1 }
    var canGoBack: Bool { currentIndex > 0 }

    func next() {
        guard !isLastStep else { return }
        currentIndex += 1
    }

    func previous() {
        guard canGoBack else { return }
        currentIndex -= 1
    }

    func restart() {
        currentIndex = 0
    }
}
