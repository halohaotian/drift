import XCTest
@testable import Drift

final class EntryStoreTests: XCTestCase {

    private var tmpURL: URL!

    override func setUp() {
        super.setUp()
        let tmp = FileManager.default.temporaryDirectory
            .appendingPathComponent("drift-test-\(UUID().uuidString).json")
        tmpURL = tmp
    }

    override func tearDown() {
        if let url = tmpURL {
            try? FileManager.default.removeItem(at: url)
        }
        super.tearDown()
    }

    @MainActor
    func test_addEntryPersists() throws {
        let store = EntryStore(fileURL: tmpURL)
        let now = Date()
        let entry = try store.addEntry(userAnswer: "a thoughtful answer", aiResponse: "and a response", now: now)
        XCTAssertEqual(entry.userAnswer, "a thoughtful answer")
        XCTAssertEqual(store.entries.count, 1)
        // Wait for async persist
        let exp = expectation(description: "persist")
        DispatchQueue.global().asyncAfter(deadline: .now() + 0.5) { exp.fulfill() }
        wait(for: [exp], timeout: 2)
        // File should exist
        XCTAssertTrue(FileManager.default.fileExists(atPath: tmpURL.path), "File should exist at \(tmpURL.path)")
    }

    @MainActor
    func test_emptyAnswerThrows() {
        let store = EntryStore(fileURL: tmpURL)
        XCTAssertThrowsError(try store.addEntry(userAnswer: "   ", aiResponse: "r")) { err in
            XCTAssertEqual(err as? EntryStore.StoreError, .emptyAnswer)
        }
    }

    @MainActor
    func test_answerTooLongThrows() {
        let store = EntryStore(fileURL: tmpURL)
        let long = String(repeating: "x", count: 281)
        XCTAssertThrowsError(try store.addEntry(userAnswer: long, aiResponse: "r")) { err in
            XCTAssertEqual(err as? EntryStore.StoreError, .answerTooLong)
        }
    }

    @MainActor
    func test_duplicateDayDoesNotAdd() throws {
        let store = EntryStore(fileURL: tmpURL)
        let now = Date()
        let first = try store.addEntry(userAnswer: "first", aiResponse: "r1", now: now)
        let second = try store.addEntry(userAnswer: "second", aiResponse: "r2", now: now)
        XCTAssertEqual(first.id, second.id, "Same day should return same entry, not create duplicate")
        XCTAssertEqual(store.entries.count, 1)
    }

    @MainActor
    func test_streakIncrementsAcrossDays() throws {
        let store = EntryStore(fileURL: tmpURL)
        let cal = Calendar(identifier: .gregorian)
        let base = Date()
        for d in 0..<3 {
            let day = cal.date(byAdding: .day, value: -d, to: base)!
            try store.addEntry(userAnswer: "a\(d)", aiResponse: "r\(d)", now: day)
        }
        XCTAssertEqual(store.streak, 3)
    }

    @MainActor
    func test_reloadFromDiskPreservesEntries() throws {
        let store1 = EntryStore(fileURL: tmpURL)
        try store1.addEntry(userAnswer: "persisted", aiResponse: "ok")
        // Wait for async persist
        let exp = expectation(description: "persist")
        DispatchQueue.global().asyncAfter(deadline: .now() + 0.3) { exp.fulfill() }
        wait(for: [exp], timeout: 1)

        let store2 = EntryStore(fileURL: tmpURL)
        XCTAssertEqual(store2.entries.count, 1)
        XCTAssertEqual(store2.entries.first?.userAnswer, "persisted")
    }
}
