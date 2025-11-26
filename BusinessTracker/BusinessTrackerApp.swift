import SwiftUI
import SwiftData

@main
struct BizCommanderApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(for: [
            Project.self,
            Task.self,
            Note.self,
            Transaction.self,
            Subscription.self,
            BusinessEvent.self,
            AppSettings.self
        ])
    }
}
