import SwiftUI

/// Root container. No tab bar (per anti-AI-taste checklist).
/// Two screens:
///   1. HomeView — today's question card + (if exists) today's entry, or compose
///   2. PastEntriesView — horizontal page swipe, one entry per page
struct RootView: View {
    @EnvironmentObject var store: EntryStore
    @State private var showPast = false

    var body: some View {
        ZStack {
            DesignTokens.Colors.bgLight.ignoresSafeArea()

            if showPast {
                PastEntriesView(onClose: { withAnimation(DesignTokens.Motion.page) { showPast = false } })
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .trailing).combined(with: .opacity)
                    ))
            } else {
                HomeView(onOpenPast: { withAnimation(DesignTokens.Motion.page) { showPast = true } })
                    .transition(.opacity)
            }
        }
        .preferredColorScheme(.light) // lock to light for v1; dark mode in M1
    }
}

#Preview {
    RootView()
        .environmentObject(EntryStore())
}
