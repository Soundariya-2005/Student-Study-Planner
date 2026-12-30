import SwiftUI
import SwiftData

@main
struct SoundariyaApp: App {
    let modelContainer: ModelContainer

    init() {
        let schema = Schema([
            Course.self,
            StudyTask.self,
            Exam.self,
            StudySession.self
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            modelContainer = try ModelContainer(for: schema, configurations: [config])
            SampleDataService.seedIfNeeded(context: modelContainer.mainContext)
        } catch {
            fatalError("Failed to initialize SwiftData ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(modelContainer)
    }
}
