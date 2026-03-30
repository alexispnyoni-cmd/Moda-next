//
//  StreakStatus 2.swift
//  Moda
//
//  Created by Alexis on 2026/02/23.
//


import Foundation

struct StreakStatus: Equatable {
    let current: Int
    let best: Int
    let lastWornDate: Date?
    let daysSinceLast: Int?
    let isActiveToday: Bool
    let isAtRisk: Bool
}

enum StreakEngine {

    static func status(from wearLog: WearLog, now: Date = Date()) -> StreakStatus {
        let today = Calendar.current.startOfDay(for: now)

        let uniqueDays = Array(Set(wearLog.events.map { Calendar.current.startOfDay(for: $0.wornOn) }))
            .sorted()

        guard !uniqueDays.isEmpty else {
            return StreakStatus(current: 0, best: 0, lastWornDate: nil, daysSinceLast: nil, isActiveToday: false, isAtRisk: false)
        }

        let last = uniqueDays.last!
        let daysSinceLast = Calendar.current.dateComponents([.day], from: last, to: today).day

        let isActiveToday = (daysSinceLast == 0)
        let isAtRisk = (daysSinceLast == 1)

        let best = bestStreak(in: uniqueDays)
        let current = currentStreak(in: uniqueDays, today: today)

        return StreakStatus(
            current: current,
            best: best,
            lastWornDate: last,
            daysSinceLast: daysSinceLast,
            isActiveToday: isActiveToday,
            isAtRisk: isAtRisk
        )
    }

    private static func bestStreak(in days: [Date]) -> Int {
        guard !days.isEmpty else { return 0 }
        var best = 1
        var run = 1

        for i in 1..<days.count {
            let delta = Calendar.current.dateComponents([.day], from: days[i - 1], to: days[i]).day ?? 999
            if delta == 1 {
                run += 1
            } else {
                best = max(best, run)
                run = 1
            }
        }
        return max(best, run)
    }

    private static func currentStreak(in days: [Date], today: Date) -> Int {
        guard let last = days.last else { return 0 }
        let daysSinceLast = Calendar.current.dateComponents([.day], from: last, to: today).day ?? 999
        if daysSinceLast > 1 { return 0 }

        var streak = 1
        var i = days.count - 1
        while i > 0 {
            let delta = Calendar.current.dateComponents([.day], from: days[i - 1], to: days[i]).day ?? 999
            if delta == 1 {
                streak += 1
                i -= 1
            } else {
                break
            }
        }
        return streak
    }
}