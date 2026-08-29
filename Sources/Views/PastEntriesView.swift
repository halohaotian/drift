import SwiftUI

/// Past entries — horizontal page swipe, one entry per page.
struct PastEntriesView: View {
    @EnvironmentObject var store: EntryStore
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button {
                    onClose()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("today")
                            .font(DesignTokens.Fonts.button)
                    }
                    .foregroundColor(DesignTokens.Colors.textPrimaryLight)
                    .padding(.horizontal, DesignTokens.Spacing.s)
                    .padding(.vertical, DesignTokens.Spacing.s)
                }
                Spacer()
                Text("past")
                    .font(.system(size: 13, weight: .regular, design: .serif))
                    .italic()
                    .foregroundColor(DesignTokens.Colors.textSecondaryLight)
                Spacer()
                Color.clear.frame(width: 60, height: 1)
            }
            .padding(.horizontal, DesignTokens.Spacing.s)
            .padding(.top, DesignTokens.Spacing.s)

            if store.sortedEntries.isEmpty {
                emptyState
            } else {
                TabView {
                    ForEach(store.sortedEntries) { entry in
                        EntryPageView(entry: entry)
                            .padding(.horizontal, DesignTokens.Spacing.m)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .indexViewStyle(.page(backgroundDisplayMode: .always))
            }
        }
        .background(DesignTokens.Colors.bgLight.ignoresSafeArea())
    }

    private var emptyState: some View {
        VStack(spacing: DesignTokens.Spacing.m) {
            Spacer()
            Text("today is a fresh page.")
                .font(.system(size: 19, weight: .regular, design: .serif))
                .italic()
                .foregroundColor(DesignTokens.Colors.textPrimaryLight)
            Text("write your first answer, and it'll appear here tomorrow.")
                .font(DesignTokens.Fonts.body)
                .foregroundColor(DesignTokens.Colors.textSecondaryLight)
                .multilineTextAlignment(.center)
                .padding(.horizontal, DesignTokens.Spacing.xl)
            Spacer()
        }
    }
}

private struct EntryPageView: View {
    let entry: DriftEntry

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.l) {
                Text(formatDate(entry.date))
                    .font(DesignTokens.Fonts.meta)
                    .foregroundColor(DesignTokens.Colors.textSecondaryLight)
                    .textCase(.lowercase)

                Text(entry.questionText)
                    .font(DesignTokens.Fonts.questionTitle)
                    .foregroundColor(DesignTokens.Colors.textPrimaryLight)
                    .lineSpacing(6)

                VStack(alignment: .leading, spacing: DesignTokens.Spacing.s) {
                    Text("you wrote")
                        .font(DesignTokens.Fonts.meta)
                        .foregroundColor(DesignTokens.Colors.textSecondaryLight)
                        .textCase(.lowercase)
                    Text(entry.userAnswer)
                        .font(DesignTokens.Fonts.bodyEmph)
                        .foregroundColor(DesignTokens.Colors.textPrimaryLight)
                }
                .padding(DesignTokens.Spacing.m)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: DesignTokens.Radius.bubble)
                        .fill(DesignTokens.Colors.surfaceLight)
                )

                VStack(alignment: .leading, spacing: DesignTokens.Spacing.s) {
                    Text("the response")
                        .font(DesignTokens.Fonts.meta)
                        .foregroundColor(DesignTokens.Colors.textSecondaryLight)
                        .textCase(.lowercase)
                    HStack(alignment: .top, spacing: DesignTokens.Spacing.s) {
                        Circle()
                            .fill(DesignTokens.Colors.accent)
                            .frame(width: 6, height: 6)
                            .padding(.top, 8)
                        Text(entry.aiResponse)
                            .font(DesignTokens.Fonts.aiResponse)
                            .foregroundColor(DesignTokens.Colors.textPrimaryLight)
                    }
                }
                .padding(DesignTokens.Spacing.m)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: DesignTokens.Radius.bubble)
                        .fill(DesignTokens.Colors.aiBubbleLight)
                )
            }
            .padding(.top, DesignTokens.Spacing.l)
        }
    }

    private func formatDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "EEEE, MMM d"
        return f.string(from: date)
    }
}
