import Foundation

/// A question used by the introduction.
/// With `options` it is multiple choice; without them it expects an open (numeric) answer.
struct IntroQuestion: Identifiable {
    let id: String
    let title: String
    let question: String
    var options: [String]? = nil
    var correctOptionIndex: Int? = nil
    var correctAnswer: String? = nil
    var unit: String? = nil
    let hint: String

    var isOpen: Bool { options == nil }
}
