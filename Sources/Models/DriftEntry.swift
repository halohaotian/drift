import Foundation

/// A single Q&A ritual entry: the daily question, user's answer, and the AI's follow-up.
struct DriftEntry: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    let date: Date               // local calendar day this entry belongs to
    let questionId: String       // ID into QuestionPool
    let questionText: String     // resolved text (kept so older entries stay readable if pool changes)
    var userAnswer: String       // 1-280 chars
    var aiResponse: String       // streamed response (final text)
    let createdAt: Date          // actual write time
    let dayKey: String           // "yyyy-MM-dd" in user's local TZ — used for streak + dedup

    init(
        id: UUID = UUID(),
        date: Date,
        questionId: String,
        questionText: String,
        userAnswer: String,
        aiResponse: String,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.date = date
        self.questionId = questionId
        self.questionText = questionText
        self.userAnswer = userAnswer
        self.aiResponse = aiResponse
        self.createdAt = createdAt
        self.dayKey = DriftEntry.dayKey(for: date)
    }

    static func dayKey(for date: Date, calendar: Calendar = .current, timeZone: TimeZone? = nil) -> String {
        var cal = calendar
        if let tz = timeZone { cal.timeZone = tz }
        let comps = cal.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", comps.year ?? 0, comps.month ?? 0, comps.day ?? 0)
    }
}
