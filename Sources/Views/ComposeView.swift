import SwiftUI

/// Compose view: question (echoed at top), TextEditor for answer, Send button.
/// After send: shows AI typewriter response, then auto-saves.
struct ComposeView: View {
    let question: Question

    @EnvironmentObject var store: EntryStore
    @State private var text: String = ""
    @State private var streamedResponse: String = ""
    @State private var isStreaming: Bool = false
    @State private var sent: Bool = false
    @FocusState private var focused: Bool

    private let maxChars = 280

    var body: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.m) {
            HStack {
                Text("your answer")
                    .font(DesignTokens.Fonts.meta)
                    .foregroundColor(DesignTokens.Colors.textSecondaryLight)
                    .textCase(.lowercase)
                Spacer()
                Text("\(text.count)/\(maxChars)")
                    .font(DesignTokens.Fonts.meta)
                    .foregroundColor(text.count > maxChars
                                     ? DesignTokens.Colors.accentDeep
                                     : DesignTokens.Colors.textSecondaryLight)
            }

            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: DesignTokens.Radius.bubble, style: .continuous)
                    .fill(DesignTokens.Colors.surfaceLight)
                RoundedRectangle(cornerRadius: DesignTokens.Radius.bubble, style: .continuous)
                    .stroke(focused ? DesignTokens.Colors.accent.opacity(0.55) : DesignTokens.Colors.dividerLight,
                            lineWidth: focused ? 1.0 : 0.5)

                if text.isEmpty && !sent {
                    Text("write a sentence or two…")
                        .font(DesignTokens.Fonts.body)
                        .foregroundColor(DesignTokens.Colors.textSecondaryLight.opacity(0.6))
                        .padding(.horizontal, DesignTokens.Spacing.m)
                        .padding(.top, DesignTokens.Spacing.m)
                        .allowsHitTesting(false)
                }

                TextEditor(text: $text)
                    .font(DesignTokens.Fonts.body)
                    .foregroundColor(DesignTokens.Colors.textPrimaryLight)
                    .scrollContentBackground(.hidden)
                    .padding(.horizontal, DesignTokens.Spacing.s)
                    .padding(.vertical, DesignTokens.Spacing.s)
                    .focused($focused)
                    .disabled(sent)
            }
            .frame(minHeight: 120)

            if !streamedResponse.isEmpty {
                AIBubbleView(text: streamedResponse, isStreaming: isStreaming)
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 0.98)),
                        removal: .opacity
                    ))
            }

            HStack {
                Spacer()
                if isStreaming {
                    Button {
                        // Stop: for stub we just finalize what we have.
                        isStreaming = false
                        finalize()
                    } label: {
                        Label("stop", systemImage: "stop.fill")
                            .font(DesignTokens.Fonts.button)
                            .foregroundColor(DesignTokens.Colors.textPrimaryLight)
                            .padding(.horizontal, DesignTokens.Spacing.m)
                            .padding(.vertical, DesignTokens.Spacing.s)
                            .background(
                                RoundedRectangle(cornerRadius: DesignTokens.Radius.button)
                                    .stroke(DesignTokens.Colors.textSecondaryLight, lineWidth: 1)
                            )
                    }
                } else if !sent {
                    Button {
                        send()
                    } label: {
                        Label("send", systemImage: "paperplane.fill")
                            .font(DesignTokens.Fonts.button)
                            .foregroundColor(.white)
                            .padding(.horizontal, DesignTokens.Spacing.m)
                            .padding(.vertical, DesignTokens.Spacing.s)
                            .background(
                                RoundedRectangle(cornerRadius: DesignTokens.Radius.button)
                                    .fill(canSend ? DesignTokens.Colors.accent : DesignTokens.Colors.textSecondaryLight.opacity(0.5))
                            )
                    }
                    .disabled(!canSend)
                } else {
                    EmptyView()
                }
            }
        }
        .padding(DesignTokens.Spacing.m)
        .background(
            RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous)
                .fill(DesignTokens.Colors.surfaceLight.opacity(0.6))
        )
    }

    private var canSend: Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmed.isEmpty && trimmed.count <= maxChars && !isStreaming
    }

    private func send() {
        guard canSend else { return }
        DesignTokens.Haptic.send()
        let answer = text
        sent = true
        isStreaming = true
        streamedResponse = ""

        store.askAI(for: question, userAnswer: answer) { chunk in
            // In a real product we'd stream char-by-char with a per-char delay;
            // stub returns the full string in one chunk. We split it into
            // a typewriter-style reveal for UX fidelity.
            typewrite(chunk)
        } completion: { final in
            // Completion already handled by typewriter finishing.
        }
    }

    private func typewrite(_ full: String) {
        // Reveal 1 char every typewriterCharDelay seconds.
        Task { @MainActor in
            for i in 1...full.count {
                if !isStreaming && i < full.count { break } // user pressed stop
                let idx = full.index(full.startIndex, offsetBy: i)
                streamedResponse = String(full[..<idx])
                try? await Task.sleep(nanoseconds: UInt64(DesignTokens.Motion.typewriterCharDelay * 1_000_000_000))
            }
            isStreaming = false
            finalize()
        }
    }

    private func finalize() {
        guard !streamedResponse.isEmpty else { return }
        do {
            _ = try store.addEntry(userAnswer: text, aiResponse: streamedResponse)
        } catch {
            // For cron scope, surface in console only.
            print("[Drift] failed to persist entry: \(error)")
        }
    }
}

private struct AIBubbleView: View {
    let text: String
    let isStreaming: Bool

    var body: some View {
        HStack(alignment: .top, spacing: DesignTokens.Spacing.s) {
            Circle()
                .fill(DesignTokens.Colors.accent)
                .frame(width: 6, height: 6)
                .padding(.top, 8)
            Text(text)
                .font(DesignTokens.Fonts.aiResponse)
                .foregroundColor(DesignTokens.Colors.textPrimaryLight)
            if isStreaming {
                StreamingCursor()
            }
            Spacer()
        }
        .padding(DesignTokens.Spacing.m)
        .background(
            RoundedRectangle(cornerRadius: DesignTokens.Radius.bubble, style: .continuous)
                .fill(DesignTokens.Colors.aiBubbleLight)
        )
    }
}

private struct StreamingCursor: View {
    @State private var visible = true
    var body: some View {
        Rectangle()
            .fill(DesignTokens.Colors.accent)
            .frame(width: 1.5, height: 16)
            .opacity(visible ? 1 : 0)
            .animation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true), value: visible)
            .onAppear { visible = false }
    }
}
