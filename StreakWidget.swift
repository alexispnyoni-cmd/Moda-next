//
//  StreakWidget.swift
//  Moda
//
//  Created by Alexis on 2026/02/23.
//


import SwiftUI

struct StreakWidget: View {

    let status: StreakStatus
    let unlockedBadges: [Badge]
    let onLogTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            HStack(spacing: 12) {
                Image(systemName: status.isActiveToday ? "flame.fill" : "flame")
                    .font(.system(size: 18, weight: .semibold))

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 10) {
                        Text("Streak: \(status.current)")
                            .font(.system(size: 15, weight: .semibold))

                        Text("Best: \(status.best)")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.secondary)
                    }

                    Text(subtitle)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(status.isAtRisk ? .orange : .secondary)
                }

                Spacer()

                Button(action: onLogTap) {
                    HStack(spacing: 6) {
                        Image(systemName: "plus.circle.fill")
                        Text("Log")
                    }
                    .font(.system(size: 13, weight: .semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(.ultraThinMaterial)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }

            // Badge strip (teen dopamine)
            HStack(spacing: 10) {
                ForEach(badgeRow, id: \.self) { badge in
                    HStack(spacing: 6) {
                        Image(systemName: badge.systemImage)
                        Text("\(badge.requiredStreak)")
                    }
                    .font(.system(size: 12, weight: .semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(unlockedBadges.contains(badge) ? AnyShapeStyle(.thinMaterial) : AnyShapeStyle(.ultraThinMaterial))
                    .clipShape(Capsule())
                    .overlay(
                        Capsule().strokeBorder(Color.white.opacity(unlockedBadges.contains(badge) ? 0.22 : 0.10), lineWidth: 1)
                    )
                    .opacity(unlockedBadges.contains(badge) ? 1.0 : 0.75)
                }

                Spacer()

                Text(nextBadgeText)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(12)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.white.opacity(0.14), lineWidth: 1)
        )
    }

    private var subtitle: String {
        guard let d = status.daysSinceLast else { return "Log your first wear to start a streak." }
        if d == 0 { return "Logged today. You’re safe." }
        if d == 1 { return "Last logged yesterday. Don’t fumble." }
        return "Last logged \(d) days ago."
    }

    private var badgeRow: [Badge] {
        // show the first 4 milestones for compactness
        [.streak3, .streak7, .streak14, .streak30]
    }

    private var nextBadgeText: String {
        let current = status.current
        let next = Badge.allCases
            .sorted { $0.requiredStreak < $1.requiredStreak }
            .first(where: { $0.requiredStreak > current })

        guard let next else { return "All milestones unlocked. Respect." }
        let remaining = max(0, next.requiredStreak - current)
        return "\(remaining) to \(next.requiredStreak)"
    }
}
