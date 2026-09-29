import Foundation

/// Content only: navigation and presentation live outside this model.
struct TutorialStep: Identifiable {
    let id: String
    let title: String
    let message: String
    let symbol: String
    var codeExample: String? = nil
}
