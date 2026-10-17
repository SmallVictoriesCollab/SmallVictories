//
//  TutorialView.swift
//  SmallVictories
//

import SwiftUI

/// Recorrido de bienvenida. Se muestra la primera vez y desde "Ver tutorial" en MainView.
struct TutorialView: View {
    let onFinish: () -> Void

    @AppStorage(StudyMode.storageKey) private var mode = StudyMode.initial
    @State private var currentId = TutorialContent.firstStepId

    private var steps: [TutorialStep] { TutorialContent.steps(for: mode) }
    private var isLastStep: Bool { currentId == steps.last?.id }

    var body: some View {
        VStack {
            HStack {
                Spacer()
                if !isLastStep {
                    Button("Omitir", action: onFinish)
                }
            }
            .padding(.horizontal, 24)
            .frame(height: 44)

            TabView(selection: $currentId) {
                ForEach(steps) { step in
                    stepPage(step)
                        .tag(step.id)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))

            Button {
                if isLastStep {
                    onFinish()
                } else {
                    goToNextStep()
                }
            } label: {
                Text(isLastStep ? "Empezar" : "Siguiente")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
            }
            .buttonStyle(.borderedProminent)
            .padding(24)
        }
    }

    private func stepPage(_ step: TutorialStep) -> some View {
        VStack(spacing: 24) {
            Image(systemName: step.symbol)
                .font(.system(size: 64))
                .foregroundStyle(step.color)
                .frame(width: 148, height: 148)
                .background(step.color.opacity(0.15), in: .circle)
            Text(step.title)
                .font(.title.bold())
                .multilineTextAlignment(.center)
            Text(step.message)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(32)
    }

    private func goToNextStep() {
        guard let index = steps.firstIndex(where: { $0.id == currentId }),
              index + 1 < steps.count else { return }
        withAnimation {
            currentId = steps[index + 1].id
        }
    }
}

#Preview {
    TutorialView(onFinish: {})
}
