import SwiftUI

@main
struct TranslatorApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(minWidth: 850, minHeight: 650)
        }
        .windowResizability(.contentSize)
    }
}
