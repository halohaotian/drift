import Foundation

/// Coarse category for matching AI follow-ups to questions.
enum QuestionCategory: String, Codable, CaseIterable {
    case reflection
    case gratitude
    case challenge
    case relationships
    case growth
    case future
    case senses
    case meaning
}

/// One question in the pool. Picked deterministically by date so a user sees the
/// same question on the same day across launches.
struct Question: Identifiable, Equatable, Hashable {
    let id: String
    let text: String
    let category: QuestionCategory
}

enum QuestionPool {

    /// 30 questions across 8 categories — enough to feel varied over a month
    /// without bloating the binary. Real product would have 365; for TDD scope
    /// we verify the model handles at least 30.
    static let all: [Question] = [
        // reflection
        Question(id: "q-r-01", text: "What did you notice today that you've been overlooking?", category: .reflection),
        Question(id: "q-r-02", text: "If today were a chapter, what would you title it?", category: .reflection),
        Question(id: "q-r-03", text: "What's one thing you keep putting off? Why?", category: .reflection),
        Question(id: "q-r-04", text: "What surprised you about the last 24 hours?", category: .reflection),

        // gratitude
        Question(id: "q-g-01", text: "Who helped you this week without being asked?", category: .gratitude),
        Question(id: "q-g-02", text: "What's something small you used today that you're glad exists?", category: .gratitude),
        Question(id: "q-g-03", text: "What's a moment today you'd happily relive?", category: .gratitude),
        Question(id: "q-g-04", text: "Whose voice do you wish you could hear right now?", category: .gratitude),

        // challenge
        Question(id: "q-c-01", text: "What's the hardest part of today you haven't told anyone about?", category: .challenge),
        Question(id: "q-c-02", text: "What would you do differently if no one were watching?", category: .challenge),
        Question(id: "q-c-03", text: "What did you avoid today, and what was that protecting?", category: .challenge),
        Question(id: "q-c-04", text: "What's a fear that's quietly running a part of your life?", category: .challenge),

        // relationships
        Question(id: "q-re-01", text: "Who do you want to say something to but haven't yet?", category: .relationships),
        Question(id: "q-re-02", text: "When did someone last make you feel seen?", category: .relationships),
        Question(id: "q-re-03", text: "What's a relationship you've outgrown?", category: .relationships),
        Question(id: "q-re-04", text: "Who are you pretending to be around?", category: .relationships),

        // growth
        Question(id: "q-gr-01", text: "What are you better at now than a year ago?", category: .growth),
        Question(id: "q-gr-02", text: "What's a question you couldn't answer last month that you can now?", category: .growth),
        Question(id: "q-gr-03", text: "What did you change your mind about recently?", category: .growth),
        Question(id: "q-gr-04", text: "What's something you do now that past-you would be proud of?", category: .growth),

        // future
        Question(id: "q-f-01", text: "A year from now, what would you hope you started today?", category: .future),
        Question(id: "q-f-02", text: "What does the next version of you care about most?", category: .future),
        Question(id: "q-f-03", text: "What kind of person do you want to be in five years?", category: .future),
        Question(id: "q-f-04", text: "If money weren't real, what would you do tomorrow?", category: .future),

        // senses
        Question(id: "q-s-01", text: "What did the light look like today?", category: .senses),
        Question(id: "q-s-02", text: "What sound kept returning to you today?", category: .senses),
        Question(id: "q-s-03", text: "What did the air smell like this morning?", category: .senses),
        Question(id: "q-s-04", text: "What did your hands touch that you noticed?", category: .senses),

        // meaning
        Question(id: "q-m-01", text: "What's a small ritual that grounds you?", category: .meaning),
        Question(id: "q-m-02", text: "If today had a soundtrack, what was the main song?", category: .meaning),
        Question(id: "q-m-03", text: "What's worth doing badly?", category: .meaning),
        Question(id: "q-m-04", text: "Where do you feel most yourself?", category: .meaning),
    ]

    /// Returns a deterministic question for the given date — same date = same question.
    /// Seeded by the day key so launch-order doesn't matter.
    static func question(for date: Date) -> Question {
        let dayKey = DriftEntry.dayKey(for: date)
        let seed = abs(dayKey.hashValue)
        return all[seed % all.count]
    }

    /// Returns a random question (used in tests).
    static func randomQuestion() -> Question {
        all.randomElement() ?? all[0]
    }

    /// True if pool covers every category. Used by tests.
    static var coversAllCategories: Bool {
        let cats = Set(all.map { $0.category })
        return cats.count == QuestionCategory.allCases.count
    }
}
