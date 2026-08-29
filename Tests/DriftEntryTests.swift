import XCTest
@testable import Drift

final class DriftEntryTests: XCTestCase {

    func test_dayKeyIsStableForSameLocalDay() {
        let cal = Calendar(identifier: .gregorian)
        let tz = TimeZone(identifier: "UTC")!
        var c = cal; c.timeZone = tz
        let morning = c.date(from: DateComponents(year: 2026, month: 6, day: 23, hour: 8))!
        let evening = c.date(from: DateComponents(year: 2026, month: 6, day: 23, hour: 22))!
        XCTAssertEqual(DriftEntry.dayKey(for: morning, calendar: c, timeZone: tz),
                       DriftEntry.dayKey(for: evening, calendar: c, timeZone: tz))
    }

    func test_dayKeyDiffersAcrossDays() {
        let cal = Calendar(identifier: .gregorian)
        let tz = TimeZone(identifier: "UTC")!
        var c = cal; c.timeZone = tz
        let d1 = c.date(from: DateComponents(year: 2026, month: 6, day: 23))!
        let d2 = c.date(from: DateComponents(year: 2026, month: 6, day: 24))!
        XCTAssertNotEqual(DriftEntry.dayKey(for: d1, calendar: c, timeZone: tz),
                          DriftEntry.dayKey(for: d2, calendar: c, timeZone: tz))
    }

    func test_initPersistsAllFields() {
        let id = UUID()
        let date = Date(timeIntervalSince1970: 1_700_000_000)
        let entry = DriftEntry(
            id: id,
            date: date,
            questionId: "q-r-01",
            questionText: "What did you notice?",
            userAnswer: "the light",
            aiResponse: "tell me more"
        )
        XCTAssertEqual(entry.id, id)
        XCTAssertEqual(entry.date, date)
        XCTAssertEqual(entry.questionId, "q-r-01")
        XCTAssertEqual(entry.userAnswer, "the light")
        XCTAssertEqual(entry.aiResponse, "tell me more")
        XCTAssertEqual(entry.dayKey, DriftEntry.dayKey(for: date))
    }

    func test_codableRoundTrip() throws {
        let original = DriftEntry(
            date: Date(timeIntervalSince1970: 1_700_000_000),
            questionId: "q-r-01",
            questionText: "Q?",
            userAnswer: "A",
            aiResponse: "R"
        )
        let enc = JSONEncoder()
        enc.dateEncodingStrategy = .millisecondsSince1970
        let data = try enc.encode(original)
        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .millisecondsSince1970
        let decoded = try dec.decode(DriftEntry.self, from: data)
        XCTAssertEqual(decoded.id, original.id)
        XCTAssertEqual(decoded.date, original.date)
        XCTAssertEqual(decoded.createdAt, original.createdAt)
        XCTAssertEqual(decoded.questionId, original.questionId)
        XCTAssertEqual(decoded.questionText, original.questionText)
        XCTAssertEqual(decoded.userAnswer, original.userAnswer)
        XCTAssertEqual(decoded.aiResponse, original.aiResponse)
        XCTAssertEqual(decoded.dayKey, original.dayKey)
    }
}
