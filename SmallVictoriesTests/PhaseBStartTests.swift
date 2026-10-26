//
//  PhaseBStartTests.swift
//  SmallVictoriesTests
//
//  Cambio de fase por fecha: la app empieza en lineal y pasa sola a autonomía en
//  `StudyConfig.phaseBStart`, una sola vez (después el panel del investigador puede corregirlo).
//

import Foundation
import Testing
@testable import SmallVictories

@MainActor
final class PhaseBStartTests {
    private let defaultsName = "PhaseBStartTests.\(UUID().uuidString)"
    private let defaults: UserDefaults
    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    init() throws {
        defaults = try #require(UserDefaults(suiteName: defaultsName))
    }

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: defaultsName)
    }

    private var mode: StudyMode {
        defaults.string(forKey: StudyMode.storageKey).flatMap(StudyMode.init(rawValue:)) ?? .initial
    }

    private func apply(start: Date?, now: Date) -> Bool {
        StudyMode.applyPhaseBStart(start, now: now, defaults: defaults)
    }

    @Test func withoutDateStaysLinear() {
        #expect(!apply(start: nil, now: start))
        #expect(mode == .linear)
    }

    @Test func beforeTheDateStaysLinear() {
        #expect(!apply(start: start, now: start.addingTimeInterval(-1)))
        #expect(mode == .linear)
    }

    @Test func onTheDateSwitchesToAutonomyOnce() {
        #expect(apply(start: start, now: start))
        #expect(mode == .autonomy)
        #expect(!apply(start: start, now: start.addingTimeInterval(3600)), "La segunda vez ya no hace nada")
    }

    @Test func afterTheSwitchThePanelCanGoBackToLinear() {
        #expect(apply(start: start, now: start))
        defaults.set(StudyMode.linear.rawValue, forKey: StudyMode.storageKey)
        #expect(!apply(start: start, now: start.addingTimeInterval(86_400)))
        #expect(mode == .linear)
    }

    @Test func alreadyInAutonomyDoesNotShowTheTutorialAgain() {
        defaults.set(StudyMode.autonomy.rawValue, forKey: StudyMode.storageKey)
        #expect(!apply(start: start, now: start))
        #expect(mode == .autonomy)
    }
}
