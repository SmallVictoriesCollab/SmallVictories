//
//  ScreenTutorial.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 27/09/26.
//

import SwiftUI

struct ScreenTutorial: View {
    @State private var tutorial = TutorialState()
    @Environment(Router.self) private var router

    var body: some View {
        VStack(spacing: 24) {
            HStack {
                Text("SmallVictories")
                    .font(.headline)
                Spacer()
                Button("Omitir") {
                    router.finishTutorial()}
                    .accessibilityIdentifier("tutorial.skip")
            }

            ScrollView {
                TutorialStepView(step: tutorial.currentStep)
                    .padding(.vertical, 24)
            }

            VStack(spacing: 12) {
                Text("Paso \(tutorial.currentIndex + 1) de \(tutorial.steps.count)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("tutorial.progress")
                ProgressView(
                    value: Double(tutorial.currentIndex + 1),
                    total: Double(tutorial.steps.count)
                )
                .accessibilityHidden(true)

                Button(tutorial.isLastStep ? "Empezar" : "Siguiente") {
                    if tutorial.isLastStep {
                        router.finishTutorial()
                    } else {
                        tutorial.next()
                    }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .accessibilityIdentifier("tutorial.next")

                Button("Anterior") { tutorial.previous() }
                    .disabled(!tutorial.canGoBack)
                    .accessibilityIdentifier("tutorial.previous")
            }
        }
        .padding(24)
        .frame(maxWidth: 600)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
        .tint(.indigo)
    }
}

#Preview {
    NavigationStack {
        ScreenTutorial()
    }
    .environment(Router())
}
