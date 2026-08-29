import Foundation

/// Pluggable AI provider. Stub returns pre-written follow-ups keyed by question category;
/// real product would replace with a network-backed LLM call (OpenAI, Anthropic, etc.).
protocol AIProvider {
    /// Returns a follow-up response for the given question + user answer.
    /// Must not return empty string. May stream via the `onChunk` callback.
    func respond(
        to question: Question,
        userAnswer: String,
        onChunk: @escaping (String) -> Void,
        completion: @escaping (String) -> Void
    )
}

/// Stub provider that picks a deterministic variant from a per-category pool.
/// Variants are pre-written so the app feels coherent without a network call.
final class StubAIProvider: AIProvider {

    /// 8 categories × 5 variants each = 40 distinct follow-ups.
    /// Each variant ends with a question, so the conversation stays open.
    private let variants: [QuestionCategory: [String]] = [
        .reflection: [
            "I notice you named a small detail. What made that one stand out?",
            "That's a careful observation. When did you first become aware of it?",
            "It sounds like that pattern has been there longer than today. What's it trying to show you?",
            "What would change if you kept noticing that?",
            "Is this something you want to keep, or something you want to let go of?"
        ],
        .gratitude: [
            "What was it like to notice them? How did your body feel?",
            "That sounds like a quiet gift. Do they know what they gave you?",
            "Would you say thank you out loud, or would writing it be easier?",
            "It seems small to you, but maybe it isn't small to them. What's that like to consider?",
            "What would it look like to return that kind of care tomorrow?"
        ],
        .challenge: [
            "That took honesty. What's the next smallest step?",
            "Hard to name. If you sat with it for one more minute, what else would come up?",
            "What's the part you're still not saying?",
            "It sounds like that thing has weight. Where do you feel it in your body?",
            "What does the resistance want you to know?"
        ],
        .relationships: [
            "What's getting in the way of saying it?",
            "What would it cost you to be that version of yourself?",
            "It sounds like there's a sentence waiting. What's the first word?",
            "How long has that been true?",
            "What would they be surprised to learn about how you see them?"
        ],
        .growth: [
            "That's a real change. When did you first feel it shift?",
            "What helped you cross that distance?",
            "What did you have to give up to grow into that?",
            "Is there a part of you that misses the old version?",
            "What's the next edge of that growth?"
        ],
        .future: [
            "If you started tomorrow morning, what would the first 10 minutes look like?",
            "What would you need to believe about yourself to do that?",
            "What makes that future feel worth reaching for?",
            "Is there someone already living that way you could learn from?",
            "What's the smallest version of that you could try this week?"
        ],
        .senses: [
            "That's a beautiful detail to keep. Where were you when you noticed?",
            "Sounds like a moment worth remembering. What else was around you?",
            "What did that make you feel, in your chest or stomach?",
            "Did you stop, or did you keep moving?",
            "If you could send that image to someone, who would it be?"
        ],
        .meaning: [
            "That sounds grounding. What would happen if you skipped it tomorrow?",
            "What does that practice give you that nothing else does?",
            "When did that become a ritual rather than a habit?",
            "If you had to teach someone that in two minutes, what would you say?",
            "What's the part of it that feels most like you?"
        ],
    ]

    func respond(
        to question: Question,
        userAnswer: String,
        onChunk: @escaping (String) -> Void,
        completion: @escaping (String) -> Void
    ) {
        let pool = variants[question.category] ?? ["Tell me more about that."]
        // Deterministic pick based on answer hash, so the same answer gets the same response.
        let seed = abs((question.id + userAnswer).hashValue)
        let pick = pool[seed % pool.count]
        let full = pick

        // Simulate streaming by emitting one char every typewriterCharDelay.
        // The view layer drives the timer (see AIService in views), so this stub
        // just delivers the full string immediately. The typewriter UX lives in the view.
        onChunk(full)
        completion(full)
    }
}
