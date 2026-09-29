//
//  Example.swift
//  SmallVictories
//
//  Created by Enrique Antonio Pires Rodríguez on 28/09/26.
//

import Foundation
import SwiftUI

/// Introduction: the hard question comes first and can be answered right away.
/// If the user needs it, three easy steps break it down and lead back to it.
struct Example: View {
    @State private var intro = IntroductionState()
    @Environment(Router.self) private var router
    @State private var powerUps = getUser()
    
    var body: some View {
        VStack(spacing: 24) {
            HStack {
                Text("Lives: \(powerUps.user.lives)")
                Text("Promts: \(powerUps.user.NumberPromts)")
                Text("Time: \(powerUps.user.timeMulti)")
            }
            ScrollView {
                content
                    .padding(.vertical, 24)
            }
            footer
        }
        .padding(24)
        .frame(maxWidth: 600)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
        .tint(.indigo)
        .animation(.default, value: intro.phase)
        .navigationTitle("Introducción")
        .navigationBarTitleDisplayMode(.inline)
        
    }

    @ViewBuilder
    private var content: some View {
        switch intro.phase {
        case .hard:
            questionView(
                header: intro.usedHelp ? "Ahora sí: el reto" : "La pregunta difícil",
                subtitle: intro.usedHelp
                    ? "Ya practicaste cada pieza. Inténtalo otra vez."
                    : "Respóndela directamente o pide pasos más sencillos que te ayuden."
            )
        case .easy(let index):
            questionView(
                header: "Pregunta sencilla \(index + 1) de \(intro.steps.count)",
                subtitle: nil
            )
        case .result:
            resultView
        }
    }

    // MARK: - Phases

    private func questionView(header: String, subtitle: String?) -> some View {
        let question = intro.currentQuestion
        return VStack(alignment: .leading, spacing: 20) {
            Text(header)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .accessibilityIdentifier("intro.progress")
            Text(question.title)
                .font(.largeTitle.bold())
                .accessibilityAddTraits(.isHeader)
            if let subtitle {
                Text(subtitle)
                    .foregroundStyle(.secondary)
            }
            Text(question.question)
                .font(.title3)

            if let options = question.options {
                ForEach(options.indices, id: \.self) { option in
                    optionButton(question: question, option: option)
                }
            } else {
                openAnswerField(question: question)
            }

            if intro.hasAnswered {
                Label(
                    intro.isCorrect ? question.hint : "Casi. Mejor hay que ver las sencillas para entender el tema.",
                    systemImage: intro.isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill"
                )
                .foregroundStyle(intro.isCorrect ? .green : .red)
                
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        
        .onChange(of: intro.hasAnswered) { _, answered in
                if answered && intro.isCorrect {
                    powerUps.iteratePowerUp()
                }
            }
    }

    private var resultView: some View {
        VStack(spacing: 24) {
            Image(systemName: "trophy.fill")
                .font(.system(size: 64, weight: .medium))
                .foregroundStyle(.indigo)
                .frame(width: 144, height: 144)
                .background(.indigo.opacity(0.1), in: RoundedRectangle(cornerRadius: 36))
                .accessibilityHidden(true)
            Text("¡Pequeña victoria!")
                .font(.largeTitle.bold())
                .accessibilityAddTraits(.isHeader)
            Text(intro.usedHelp
                 ? "Resolviste el reto después de practicar cada pieza por separado. Así funciona SmallVictories: una pregunta difícil se vuelve fácil en pasos pequeños."
                 : "Resolviste el reto directamente. Cuando una pregunta se te complique, siempre podrás dividirla en pasos más sencillos.")
                .font(.title3)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    // MARK: - Footer

    @ViewBuilder
    private var footer: some View {
        switch intro.phase {
        case .hard, .easy:
            VStack(spacing: 12) {
                if intro.hasAnswered && !intro.isCorrect {
                    primaryButton("Reintentar") { intro.retry() }
                } else if intro.currentQuestion.isOpen && !intro.hasAnswered {
                    primaryButton("Comprobar") { intro.submit() }
                        .disabled(!intro.canSubmit)
                } else {
                    primaryButton(intro.phase == .hard ? "Continuar" : "Siguiente") { intro.next() }
                        .disabled(!intro.isCorrect)
                }
                if intro.phase == .hard && !intro.isCorrect {
                    Button("Ayúdame con pasos más sencillos") { intro.startHelp() }
                        .accessibilityIdentifier("intro.help")
                }
            }
        case .result:
            VStack(spacing: 12) {
                primaryButton("Empezar") { router.popToRoot() }
                Button("Repetir introducción") { intro.restart() }
            }
        }
    }

    // MARK: - Components

    private func primaryButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .frame(maxWidth: .infinity)
            .accessibilityIdentifier("intro.next")
    }

    private func openAnswerField(question: IntroQuestion) -> some View {
        @Bindable var intro = intro
        let color: Color = !intro.hasAnswered ? .secondary : (intro.isCorrect ? .green : .red)
        return HStack {
            TextField("Tu respuesta", text: $intro.answer)
                .keyboardType(.decimalPad)
                .font(.title3.monospacedDigit())
                .disabled(intro.hasAnswered)
                .accessibilityIdentifier("intro.answer")
            if let unit = question.unit {
                Text(unit)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(color, lineWidth: intro.hasAnswered ? 2 : 0)
        )
    }

    private func optionButton(question: IntroQuestion, option: Int) -> some View {
        let isSelected = intro.selectedOption == option
        let color: Color = !isSelected ? .primary
            : (option == question.correctOptionIndex ? .green : .red)
        return Button {
            intro.select(option)
        } label: {
            Text(question.options?[option] ?? "")
                .font(.body)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .foregroundStyle(color)
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(isSelected ? color : .clear, lineWidth: 2)
                )
        }
        .buttonStyle(.plain)
        .disabled(intro.hasAnswered)
    }
}

#Preview {
    NavigationStack {
        Example()
    }
    .environment(Router())
}
