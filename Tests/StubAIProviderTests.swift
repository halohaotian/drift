import XCTest
@testable import Drift

final class StubAIProviderTests: XCTestCase {

    private let provider = StubAIProvider()

    func test_respondReturnsNonEmpty() {
        let q = QuestionPool.randomQuestion()
        let exp = expectation(description: "completion")
        var received: String?
        provider.respond(to: q, userAnswer: "test", onChunk: { _ in }, completion: { final in
            received = final
            exp.fulfill()
        })
        wait(for: [exp], timeout: 2)
        XCTAssertNotNil(received)
        XCTAssertFalse(received?.isEmpty ?? true)
    }

    func test_respondIncludesAtLeastOneQuestion() {
        let q = QuestionPool.randomQuestion()
        let exp = expectation(description: "completion")
        var received: String?
        provider.respond(to: q, userAnswer: "test", onChunk: { _ in }, completion: { final in
            received = final
            exp.fulfill()
        })
        wait(for: [exp], timeout: 2)
        XCTAssertNotNil(received)
        XCTAssertTrue(received!.contains("?"), "Follow-up should end with a question: \(received!)")
    }

    func test_eachCategoryHasAtLeastThreeVariants() {
        // We need variety so the same question + answer combo doesn't always get the same line.
        // Reflective test using the public surface: call respond N times with different answers
        // and count unique responses. ≥ 3 unique per category is the bar.
        for cat in QuestionCategory.allCases {
            let q = Question(id: "test-\(cat.rawValue)", text: "test", category: cat)
            var uniq = Set<String>()
            for i in 0..<20 {
                let exp = expectation(description: "completion-\(i)")
                provider.respond(to: q, userAnswer: "answer-\(i)", onChunk: { _ in }, completion: { final in
                    uniq.insert(final)
                    exp.fulfill()
                })
                wait(for: [exp], timeout: 2)
            }
            XCTAssertGreaterThanOrEqual(uniq.count, 3,
                "Category \(cat.rawValue) must yield at least 3 unique variants; got \(uniq.count)")
        }
    }

    func test_sameAnswerYieldsSameResponse() {
        let q = QuestionPool.randomQuestion()
        let exp1 = expectation(description: "c1")
        let exp2 = expectation(description: "c2")
        var r1: String?
        var r2: String?
        provider.respond(to: q, userAnswer: "same", onChunk: { _ in }, completion: { final in
            r1 = final
            exp1.fulfill()
        })
        provider.respond(to: q, userAnswer: "same", onChunk: { _ in }, completion: { final in
            r2 = final
            exp2.fulfill()
        })
        wait(for: [exp1, exp2], timeout: 2)
        XCTAssertEqual(r1, r2, "Determinism: same question + same answer should produce same response")
    }
}
