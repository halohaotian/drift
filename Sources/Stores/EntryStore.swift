import Foundation
import Combine

/// In-memory + JSON-on-disk store for DriftEntry. SwiftData is a future
/// upgrade (iOS 17+), but for cron scope JSON keeps the test surface tight
/// and works on iOS 16.
@MainActor
final class EntryStore: ObservableObject {

    @Published private(set) var entries: [DriftEntry] = []
    @Published private(set) var streak: Int = 0
    @Published private(set) var todayEntry: DriftEntry?

    private let queue = DispatchQueue(label: "com.tenx.drift.store", qos: .utility)
    private let fileURL: URL
    private let ai: AIProvider

    init(ai: AIProvider = StubAIProvider(), fileURL: URL? = nil) {
        self.ai = ai
        if let url = fileURL {
            self.fileURL = url
        } else {
            let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
                ?? URL(fileURLWithPath: NSTemporaryDirectory())
            self.fileURL = docs.appendingPathComponent("drift_entries.json")
        }
        load()
        // SCREENSHOT_MODE: inject demo entries for App Store screenshots
        if ProcessInfo.processInfo.environment["DRIFT_SCREENSHOTS"] == "1" && entries.isEmpty {
            injectDemoEntries()
        }
        recomputeStreak()
        refreshTodayEntry()
    }

    private func injectDemoEntries() {
        let cal = Calendar.current
        let now = Date()
        let d0 = now
        let d1 = cal.date(byAdding: .day, value: -2, to: now)!
        let d2 = cal.date(byAdding: .day, value: -1, to: now)!
        let q0 = QuestionPool.question(for: d0)
        let q1 = QuestionPool.question(for: d1)
        let q2 = QuestionPool.question(for: d2)
        entries = [
            DriftEntry(date: d0, questionId: q0.id, questionText: q0.text,
                       userAnswer: "Slow coffee this morning. No phone, just the window and the steam. Ten minutes felt like an hour.",
                       aiResponse: "Ten minutes without a screen is a small reclaim. Most people don't notice the steam — you did, and that's the whole practice."),
            DriftEntry(date: d2, questionId: q2.id, questionText: q2.text,
                       userAnswer: "Walked past the old library and felt a quiet pull to read more. Bought three paperbacks.",
                       aiResponse: "There's something honest about a pull you act on the same day. Three paperbacks is a small vote for the person you want to be."),
            DriftEntry(date: d1, questionId: q1.id, questionText: q1.text,
                       userAnswer: "Caught myself smiling at nothing on the train this morning. Felt like the city was giving me a small gift.",
                       aiResponse: "That kind of unprompted smile is rare — worth naming. The city isn't giving you a gift; you slowed down enough to notice one.")
        ]
    }

    // MARK: - Public

    /// Returns the question for today (deterministic per local day).
    func todaysQuestion(now: Date = Date()) -> Question {
        QuestionPool.question(for: now)
    }

    /// Saves a new entry. If an entry already exists for today, returns that existing
    /// entry without writing. Otherwise persists and returns the new one.
    @discardableResult
    func addEntry(userAnswer: String, aiResponse: String, now: Date = Date()) throws -> DriftEntry {
        let trimmed = userAnswer.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw StoreError.emptyAnswer }
        guard trimmed.count <= 280 else { throw StoreError.answerTooLong }

        let dayKey = DriftEntry.dayKey(for: now)
        if let existing = entries.first(where: { $0.dayKey == dayKey }) {
            return existing
        }

        let question = todaysQuestion(now: now)
        let entry = DriftEntry(
            date: now,
            questionId: question.id,
            questionText: question.text,
            userAnswer: trimmed,
            aiResponse: aiResponse
        )
        entries.insert(entry, at: 0)
        recomputeStreak()
        refreshTodayEntry()
        persist()
        return entry
    }

    /// Returns entries sorted by date descending (most recent first).
    var sortedEntries: [DriftEntry] {
        entries.sorted { $0.date > $1.date }
    }

    /// Loads AI response (calls provider) and returns the final string.
    /// Streams chunks via onChunk on the main thread.
    func askAI(
        for question: Question,
        userAnswer: String,
        onChunk: @escaping (String) -> Void,
        completion: @escaping (String) -> Void
    ) {
        ai.respond(
            to: question,
            userAnswer: userAnswer,
            onChunk: { chunk in
                DispatchQueue.main.async { onChunk(chunk) }
            },
            completion: { final in
                DispatchQueue.main.async { completion(final) }
            }
        )
    }

    // MARK: - Internal

    private func recomputeStreak() {
        let keys = entries.map { $0.dayKey }
        streak = StreakCalculator.streak(from: keys)
    }

    private func refreshTodayEntry() {
        let todayKey = DriftEntry.dayKey(for: Date())
        todayEntry = entries.first(where: { $0.dayKey == todayKey })
    }

    private func load() {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return }
        do {
            let data = try Data(contentsOf: fileURL)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .millisecondsSince1970
            let loaded = try decoder.decode([DriftEntry].self, from: data)
            self.entries = loaded
        } catch {
            // Corrupted file → start fresh; do not crash.
            self.entries = []
        }
    }

    private func persist() {
        let snapshot = entries
        let url = fileURL
        queue.async {
            do {
                let encoder = JSONEncoder()
                encoder.dateEncodingStrategy = .millisecondsSince1970
                let data = try encoder.encode(snapshot)
                try data.write(to: url, options: .atomic)
            } catch {
                // Best-effort persistence. Real product would surface this in UI.
            }
        }
    }

    enum StoreError: Error, Equatable {
        case emptyAnswer
        case answerTooLong
    }
}
