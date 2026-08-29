import XCTest
@testable import Drift

final class QuestionPoolTests: XCTestCase {

    func test_poolHasAtLeast30Questions() {
        XCTAssertGreaterThanOrEqual(QuestionPool.all.count, 30,
            "Pool must have at least 30 questions for monthly variety")
    }

    func test_poolCoversAllCategories() {
        XCTAssertTrue(QuestionPool.coversAllCategories,
            "Pool must cover every QuestionCategory")
    }

    func test_questionIDsAreUnique() {
        let ids = QuestionPool.all.map { $0.id }
        let unique = Set(ids)
        XCTAssertEqual(ids.count, unique.count, "Question IDs must be unique")
    }

    func test_questionForDateIsDeterministic() {
        let date = Date(timeIntervalSince1970: 1_700_000_000)
        let first = QuestionPool.question(for: date)
        let second = QuestionPool.question(for: date)
        XCTAssertEqual(first.id, second.id, "Same date must yield same question")
    }

    func test_questionForDateDiffersAcrossDates() {
        let d1 = Date(timeIntervalSince1970: 1_700_000_000)
        let d2 = Date(timeIntervalSince1970: 1_700_000_000 + 86_400)
        let q1 = QuestionPool.question(for: d1)
        let q2 = QuestionPool.question(for: d2)
        XCTAssertNotEqual(q1.id, q2.id, "Adjacent days should usually differ (hash spread)")
    }

    func test_randomQuestionReturnsValidQuestion() {
        let q = QuestionPool.randomQuestion()
        XCTAssertFalse(q.text.isEmpty)
        XCTAssertFalse(q.id.isEmpty)
    }
}
