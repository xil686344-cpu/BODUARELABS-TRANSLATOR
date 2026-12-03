import AppKit

// Entry point senza storyboard: l'app nasce tutta da codice,
// compatibile con macOS 10.15 (niente SwiftUI moderno).
let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
