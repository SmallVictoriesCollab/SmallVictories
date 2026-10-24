import Foundation
import SwiftData
import SwiftUI

struct RootView: View {
    @State private var router = Router()
    @Environment(\.modelContext) private var context
    @AppStorage("hasSeenTutorial") private var hasSeenTutorial = false
    @AppStorage(ConsentContent.versionKey) private var consentVersion = 0

    var body: some View {
        // Sin consentimiento (o si cambió su versión) no se entra a la app.
        if consentVersion >= ConsentContent.version {
            studyApp
        } else {
            ConsentView()
        }
    }

    @ViewBuilder
    private var studyApp: some View {
        @Bindable var router = router
        NavigationStack(path: $router.path) {
            MainView()
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .topics:
                        TopicNavigation()
                    case .topicById(let id):
                        if let topic = TopicStore.topicById(id: id) {
                            TopicView(topics: topic)
                        }
                    case .exercise(let topicId, let prompt):
                        ExcerciseView(topicId: topicId, prompt: prompt)
                            .id("\(topicId)|\(prompt)") // estado nuevo al pasar al siguiente ejercicio
                    case .bonuses:
                        BonusesView()
                    }
                }
        }
        .environment(router)
        .fullScreenCover(isPresented: .constant(!hasSeenTutorial)) {
            TutorialView { hasSeenTutorial = true }
        }
        .onAppear{
            // Un PlayerState por modo: las recompensas permanentes de una fase no pasan a la otra.
            for mode in StudyMode.allCases {
                _ = PlayerState.forMode(mode, in: context)
            }
        }
    }
}
