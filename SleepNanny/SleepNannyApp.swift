import SwiftUI

@main
struct SleepNannyApp: App {
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                List {
                    Text("Application foundation · In development")
                    #if DEBUG
                    NavigationLink("Test Bench") { TestBench() }
                    #endif
                }
                .navigationTitle("SleepNanny")
            }
        }
    }
}
