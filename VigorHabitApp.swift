import SwiftUI
import SwiftData

@main
struct VigorHabitApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: HabitModel.self)
    }
}
