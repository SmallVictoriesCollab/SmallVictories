//
//  TutorialTests.swift
//  SmallVictoriesTests
//

import Foundation
import Testing
@testable import SmallVictories

@MainActor
struct TutorialTests {
    private func ids(_ mode: StudyMode) -> [String] {
        TutorialContent.steps(for: mode).map(\.id)
    }

    /// TutorialView usa el id como tag de cada página: repetido, la navegación se rompe.
    @Test func stepIdsAreUnique() {
        for mode in StudyMode.allCases {
            #expect(Set(ids(mode)).count == ids(mode).count, "\(mode)")
        }
    }

    @Test func startsWithWelcomeAndEndsWithStart() {
        for mode in StudyMode.allCases {
            #expect(ids(mode).first == TutorialContent.firstStepId)
            #expect(ids(mode).first == "welcome")
            #expect(ids(mode).last == "start")
        }
    }

    /// Explica las dificultades en el orden en que se juegan y después las reglas del modo.
    @Test func explainsDifficultiesThenTheRulesOfTheMode() {
        for mode in StudyMode.allCases {
            let positions = ["easy", "medium", "hard", "boss", "path"].compactMap(ids(mode).firstIndex(of:))
            #expect(positions.count == 5, "\(mode)")
            #expect(positions == positions.sorted(), "\(mode)")
        }
    }

    /// El paso de reglas tiene que decir cosas distintas en A y en B.
    @Test func pathStepDependsOnTheMode() {
        let linear = TutorialContent.steps(for: .linear).first { $0.id == "path" }
        let autonomy = TutorialContent.steps(for: .autonomy).first { $0.id == "path" }
        #expect(linear?.symbol != autonomy?.symbol)
        #expect(String(localized: linear!.title) != String(localized: autonomy!.title))
    }
}
