import SwiftUI

/// Home screen. Big letter-style card on top; today entry or compose below.
struct HomeView: View {
    @EnvironmentObject var store: EntryStore
    let onOpenPast: () -> Void

    @State private var animateIn = false

    var body: some View {
        VStack(spacing: 0) {
            topBar
            ScrollView {
                VStack(alignment: .leading, spacing: DesignTokens.Spacing.l) {
                    questionCard
                    if let today = store.todayEntry {
                        todayEntryView(today)
                    } else {
                        ComposeView(question: store.todaysQuestion())
                    }
                }
                .padding(.horizontal, DesignTokens.Spacing.m)
                .padding(.top, DesignTokens.Spacing.m)
                .padding(.bottom, DesignTokens.Spacing.xxl)
            }
        }
        .background(DesignTokens.Colors.bgLight.ignoresSafeArea())
        .onAppear {
            if !animateIn {
                withAnimation(DesignTokens.Motion.letter) { animateIn = true }
            }
        }
    }

    // MARK: - Subviews

    private var topBar: some View {
        HStack {
            Text("drift")
                .font(.system(size: 13, weight: .regular, design: .serif))
                .italic()
                .foregroundColor(DesignTokens.Colors.textSecondaryLight)
            Spacer()
            if store.streak > 0 {
                StreakBadge(count: store.streak)
            }
            Button {
                onOpenPast()
            } label: {
                Image(systemName: "book.closed")
                    .font(.system(size: 17, weight: .regular))
                    .foregroundColor(DesignTokens.Colors.textPrimaryLight)
                    .padding(DesignTokens.Spacing.s)
            }
            .accessibilityLabel("Past entries")
        }
        .padding(.horizontal, DesignTokens.Spacing.m)
        .padding(.top, DesignTokens.Spacing.s)
    }

    private var questionCard: some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.m) {
            Text("today's question")
                .font(DesignTokens.Fonts.meta)
                .foregroundColor(DesignTokens.Colors.textSecondaryLight)
                .textCase(.lowercase)

            Text(store.todaysQuestion().text)
                .font(DesignTokens.Fonts.questionTitle)
                .foregroundColor(DesignTokens.Colors.textPrimaryLight)
                .lineSpacing(6)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(DesignTokens.Spacing.l)
        .background(
            RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous)
                .fill(DesignTokens.Colors.surfaceLight)
        )
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.Radius.card, style: .continuous)
                .stroke(DesignTokens.Colors.dividerLight, lineWidth: 0.5)
        )
        .offset(y: animateIn ? 0 : 30)
        .opacity(animateIn ? 1 : 0)
    }

    private func todayEntryView(_ entry: DriftEntry) -> some View {
        VStack(alignment: .leading, spacing: DesignTokens.Spacing.m) {
            HStack {
                Text("today")
                    .font(DesignTokens.Fonts.meta)
                    .foregroundColor(DesignTokens.Colors.textSecondaryLight)
                    .textCase(.lowercase)
                Spacer()
            }
            VStack(alignment: .leading, spacing: DesignTokens.Spacing.s) {
                Text(entry.userAnswer)
                    .font(DesignTokens.Fonts.bodyEmph)
                    .foregroundColor(DesignTokens.Colors.textPrimaryLight)
                if !entry.aiResponse.isEmpty {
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
            }
            .padding(DesignTokens.Spacing.m)
            .background(
                RoundedRectangle(cornerRadius: DesignTokens.Radius.bubble, style: .continuous)
                    .fill(DesignTokens.Colors.aiBubbleLight)
            )
        }
    }
}

private struct StreakBadge: View {
    let count: Int

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "flame.fill")
                .font(.system(size: 11, weight: .semibold))
            Text("\(count)")
                .font(DesignTokens.Fonts.streak)
        }
        .foregroundColor(DesignTokens.Colors.accentDeep)
        .padding(.horizontal, DesignTokens.Spacing.s)
        .padding(.vertical, 4)
        .background(
            Capsule()
                .fill(DesignTokens.Colors.accent.opacity(0.12))
        )
    }
}
