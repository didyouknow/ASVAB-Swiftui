import Foundation

/// Service for generating dynamic question variants via Leap4All
struct LeapService {
    
    /// Generate a variant of a question with same micro-skill and difficulty
    /// - Parameter template: Original question to base variant on
    /// - Returns: New Question with different values/scenario but same structure
    static func generateVariant(from template: Question) async throws -> Question {
        // TODO: Leap API Integration
        // 1. Call Leap4All API with:
        //    - template.stem, template.choices, template.explanation
        //    - template.microSkill, template.difficulty
        // 2. Prompt Leap to generate a variant:
        //    "Generate a new ASVAB question with the same micro-skill ({microSkill})
        //     and difficulty ({difficulty}), but different numbers/names/scenario.
        //     Return JSON: { stem, choices, correctIndex, explanation }"
        // 3. Parse response and validate correctIndex is in bounds
        // 4. Return new Question instance
        
        // STUB: For now, return template with a "-variant" suffix
        // Replace this entire function body once Leap is wired up
        
        let variantID = "\(template.id)-variant-\(UUID().uuidString.prefix(4))"
        
        // Example: if this were a real Leap call, you'd do something like:
        // let response = try await callLeapAPI(template: template)
        // return Question(id: variantID, section: template.section, ...)
        
        return Question(
            id: variantID,
            section: template.section,
            microSkill: template.microSkill,
            difficulty: template.difficulty,
            stem: template.stem + " (variant)", // TODO: replace with Leap-generated stem
            choices: template.choices, // TODO: replace with Leap-generated choices
            correctIndex: template.correctIndex,
            explanation: template.explanation + " (variant)" // TODO: replace
        )
    }
    
    // TODO: Implement actual API call
    // private static func callLeapAPI(template: Question) async throws -> LeapResponse {
    //     let url = URL(string: "https://api.leap4all.com/generate")!
    //     var request = URLRequest(url: url)
    //     request.httpMethod = "POST"
    //     request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    //     request.setValue("Bearer YOUR_LEAP_API_KEY", forHTTPHeaderField: "Authorization")
    //
    //     let payload: [String: Any] = [
    //         "prompt": buildPrompt(for: template),
    //         "max_tokens": 500
    //     ]
    //     request.httpBody = try JSONSerialization.data(withJSONObject: payload)
    //
    //     let (data, _) = try await URLSession.shared.data(for: request)
    //     return try JSONDecoder().decode(LeapResponse.self, from: data)
    // }
    //
    // private static func buildPrompt(for template: Question) -> String {
    //     """
    //     Generate a new ASVAB question for the micro-skill \(template.microSkill) at difficulty \(template.difficulty).
    //     Original question: \(template.stem)
    //     Keep the same problem structure but change numbers, names, and scenario.
    //     Return ONLY valid JSON: { "stem": "...", "choices": ["A", "B", "C", "D"], "correctIndex": 0, "explanation": "..." }
    //     """
    // }
}

// TODO: Define LeapResponse model when implementing API
// struct LeapResponse: Codable {
//     let stem: String
//     let choices: [String]
//     let correctIndex: Int
//     let explanation: String
// }
