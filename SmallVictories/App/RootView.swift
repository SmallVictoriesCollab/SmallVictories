import Foundation
import SwiftData
import SwiftUI

struct RootView: View {
    @State private var router = Router()
    @Environment(\.modelContext) private var context
    @Query private var players: [PlayerState]
    @AppStorage("hasSeenTutorial") private var hasSeenTutorial = false

    var body: some View {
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
            if players.isEmpty{
                context.insert(PlayerState())
            }
        }
    }
}
