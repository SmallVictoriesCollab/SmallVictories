import SwiftUI

struct TutorialStepView: View {
    let step: TutorialStep

    var body: some View {
        VStack(spacing: 28) {
            Image(systemName: step.symbol)
                .font(.system(size: 64, weight: .medium))
                .foregroundStyle(.indigo)
                .frame(width: 144, height: 144)
                .background(.indigo.opacity(0.1), in: RoundedRectangle(cornerRadius: 36))
                .accessibilityHidden(true)

            Text(step.title)
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)

            Text(step.message)
                .font(.title3)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            if let code = step.codeExample {
                Text(code)
                    .font(.system(.body, design: .monospaced))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(20)
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
            }
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    TutorialStepView(step: TutorialContent.steps[2])
        .padding()
}
