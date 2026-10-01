import Foundation
import SwiftUI

struct RootView: View {
    @State private var router = Router()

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
                    }
                }
        }
        .environment(router)
    }
}
