import Foundation

/// Computes the streak (consecutive local-day completions).
/// - A "day" is complete when at least one entry exists for that local calendar day.
/// - Streak is the count of consecutive completed days, anchored on today (or yesterday if no entry today).
/// - A 0 means the user just installed the app.
struct StreakCalculator {

    /// Returns the streak given the sorted set of completed day keys (most recent first).
    /// Each day key is a "yyyy-MM-dd" string in the user's local TZ.
    static func streak(from dayKeys: [String], today: Date = Date(), calendar: Calendar = .current) -> Int {
        guard !dayKeys.isEmpty else { return 0 }

        // Build Set for O(1) lookup
        let set = Set(dayKeys)

        // Find the most recent day in the set, normalized
        let todayKey = DriftEntry.dayKey(for: today, calendar: calendar)
        let yesterdayKey = DriftEntry.dayKey(for: calendar.date(byAdding: .day, value: -1, to: today) ?? today, calendar: calendar)

        // Streak anchor: if today is in set, count from today; else if yesterday is, count from yesterday.
        // If neither, streak is 0.
        var anchor: Date
        if set.contains(todayKey) {
            anchor = today
        } else if set.contains(yesterdayKey) {
            anchor = calendar.date(byAdding: .day, value: -1, to: today) ?? today
        } else {
            return 0
        }

        // Walk backwards day by day, counting consecutive completions.
        var count = 0
        var cursor = anchor
        while set.contains(DriftEntry.dayKey(for: cursor, calendar: calendar)) {
            count += 1
            guard let prev = calendar.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = prev
        }
        return count
    }
}
