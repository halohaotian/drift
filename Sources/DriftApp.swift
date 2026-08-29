import SwiftUI

@main
struct DriftApp: App {
    @StateObject private var store = EntryStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .preferredColorScheme(nil) // follow system, we have warm tokens for both
                .task {
                    // UITest launch-argument hook: -drift-route past
                    if let route = ProcessInfo.processInfo.arguments.first(where: { $0 == "-drift-route" }),
                       let index = ProcessInfo.processInfo.arguments.firstIndex(of: route),
                       index + 1 < ProcessInfo.processInfo.arguments.count {
                        let host = ProcessInfo.processInfo.arguments[index + 1]
                        if host == "past" {
                            NotificationCenter.default.post(name: .init("driftNavigateToPast"), object: nil)
                        }
                    }
                }
        }
    }
}
