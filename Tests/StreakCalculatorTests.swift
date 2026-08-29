import XCTest
@testable import Drift

final class StreakCalculatorTests: XCTestCase {

    private let calendar = Calendar(identifier: .gregorian)
    private var tz: TimeZone { TimeZone(identifier: "UTC")! }
    private func cal() -> Calendar {
        var c = calendar
        c.timeZone = tz
        return c
    }

    private func dayKey(_ daysAgo: Int) -> String {
        let base = Date(timeIntervalSince1970: 1_700_000_000) // fixed reference
        let date = cal().date(byAdding: .day, value: -daysAgo, to: base)!
        return DriftEntry.dayKey(for: date, calendar: cal(), timeZone: tz)
    }

    func test_emptyIsZero() {
        let today = Date(timeIntervalSince1970: 1_700_000_000)
        XCTAssertEqual(StreakCalculator.streak(from: [], today: today, calendar: cal()), 0)
    }

    func test_todayOnlyIsOne() {
        let today = Date(timeIntervalSince1970: 1_700_000_000)
        XCTAssertEqual(StreakCalculator.streak(from: [dayKey(0)], today: today, calendar: cal()), 1)
    }

    func test_threeConsecutiveDaysStartingToday() {
        let today = Date(timeIntervalSince1970: 1_700_000_000)
        let days = [dayKey(0), dayKey(1), dayKey(2)]
        XCTAssertEqual(StreakCalculator.streak(from: days, today: today, calendar: cal()), 3)
    }

    func test_threeConsecutiveDaysStartingYesterday() {
        let today = Date(timeIntervalSince1970: 1_700_000_000)
        let days = [dayKey(1), dayKey(2), dayKey(3)]
        XCTAssertEqual(StreakCalculator.streak(from: days, today: today, calendar: cal()), 3)
    }

    func test_skippingTodayIsZeroIfYesterdayMissing() {
        let today = Date(timeIntervalSince1970: 1_700_000_000)
        let days = [dayKey(2), dayKey(3)]
        XCTAssertEqual(StreakCalculator.streak(from: days, today: today, calendar: cal()), 0)
    }

    func test_todayPlusGapIsOne() {
        let today = Date(timeIntervalSince1970: 1_700_000_000)
        // today + day-3 + day-4 (gap on day-1 and day-2)
        let days = [dayKey(0), dayKey(3), dayKey(4)]
        XCTAssertEqual(StreakCalculator.streak(from: days, today: today, calendar: cal()), 1)
    }

    func test_yesterdayChainStopsAtGap() {
        let today = Date(timeIntervalSince1970: 1_700_000_000)
        // yesterday, day-2, day-3 (no today, no day-1)
        let days = [dayKey(1), dayKey(2), dayKey(3)]
        XCTAssertEqual(StreakCalculator.streak(from: days, today: today, calendar: cal()), 3)
    }
}
