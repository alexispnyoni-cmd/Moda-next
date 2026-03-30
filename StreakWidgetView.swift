//
//  StreakWidgetView.swift
//  Moda
//
//  Created by Alexis on 2026/02/28.
//

import SwiftUI

struct StreakWidgetView: View {

    @EnvironmentObject private var store: AppStore

    /// Optional: later you can route this to a Badges screen
    var onTapBadges: (() -> Void)? = nil

    private var unlockedCount: Int {
        store.badgeStore.unlocked.count
    }

    private var nextBadge: Badge? {
        Badge.allCases
            .sorted { $0.requiredStreak < $1.requiredStreak }
            .first(where: { !store.badgeStore.unlocked.contains($0) })
    }

    private var progressText: String {
        guard let nextBadge else {
            return "All badges unlocked. You’re basically fashion royalty."
        }

        let need = nextBadge.requiredStreak
        let have = store.currentStreak
        let remaining = max(0, need - have)

        if remaining == 0 { return "Next badge ready to unlock." }
        if remaining == 1 { return "1 day to your next badge." }
        return "\(remaining) days to your next badge."
    }

    private var progressFraction: Double {
        guard let nextBadge else { return 1.0 }
        let need = max(1, nextBadge.requiredStreak)
        return min(1.0, Double(store.currentStreak) / Double(need))
    }

    var body: some View {
        GlowBox {
            VStack(alignment: .leading, spacing: 12) {

                HStack(alignment: .firstTextBaseline) {
                    Text("🔥 Streak")
                        .font(.system(size: 16, weight: .semibold))

                    Spacer()

                    Text("\(unlockedCount) badges")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 12) {
                    statPill(title: "Current", value: "\(store.currentStreak)")
                    statPill(title: "Best", value: "\(store.bestStreak)")
                    Spacer()
                }

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(progressText)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.secondary)

                        Spacer()

                        if let nextBadge {
                            Text("Next: \(String(describing: nextBadge))")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    }

                    ProgressView(value: progressFraction)
                        .tint(.primary)
                        .opacity(0.9)
                }

                if let onTapBadges {
                    Button {
                        onTapBadges()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "sparkles")
                            Text("View badges")
                        }
                        .font(.system(size: 13, weight: .semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())
                        .overlay(
                            Capsule().strokeBorder(Color.white.opacity(0.14), lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 2)
                }
            }
        }
    }

    private func statPill(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.secondary)

            Text(value)
                .font(.system(size: 18, weight: .semibold))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
        )
    }
}
