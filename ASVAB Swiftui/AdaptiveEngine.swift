//
//  AdaptiveEngine.swift
//  ASVAB Swiftui
//
//  Created by Garry Moyer on 2/3/26.
//

import Foundation

/// Core adaptive session engine (60/20/20 weak/mid/strong split)
struct AdaptiveEngine {
    static let sessionSize = 10
    static let cooldownWindow = 6 // Don't repeat questions from last N attempts
    
    /// Generate a 10-question adaptive session
    /// - Parameters:
    ///   - allQuestions: Full question pool
    ///   - history: User's attempt history
    ///   - sectionFilter: Optional section filter (nil = all sections)
    /// - Returns: Array of 10 questions
    static func buildSession(
        from allQuestions: [Question],
        history: [QuestionAttemptData],
        sectionFilter: ASVABSection? = nil
    ) -> [Question] {
        var pool = allQuestions
        if let section = sectionFilter {
            pool = pool.filter { $0.section == section }
        }
        
        // Build mastery map
        let masteryMap = buildMasteryMap(from: history)
        
        // Get recently answered question IDs (cooldown)
        let recentIDs = Set(history.suffix(cooldownWindow).map { $0.questionID })
        let candidates = pool.filter { !recentIDs.contains($0.id) }
        
        guard candidates.count >= sessionSize else {
            // Not enough candidates — just shuffle and take first N
            return pool.shuffled().prefix(sessionSize).map { $0 }
        }
        
        // Categorize by mastery
        var weak: [Question] = []
        var mid: [Question] = []
        var strong: [Question] = []
        
        for q in candidates {
            if let mastery = masteryMap[q.microSkill] {
                if mastery < 45 {
                    weak.append(q)
                } else if mastery < 72 {
                    mid.append(q)
                } else {
                    strong.append(q)
                }
            } else {
                // No data yet — treat as mid
                mid.append(q)
            }
        }
        
        // 60/20/20 split
        var session: [Question] = []
        session.append(contentsOf: weak.shuffled().prefix(6))
        session.append(contentsOf: mid.shuffled().prefix(2))
        session.append(contentsOf: strong.shuffled().prefix(2))
        
        // Fill if short
        if session.count < sessionSize {
            let inSession = Set(session.map { $0.id })
            let remaining = candidates.filter { !inSession.contains($0.id) }.shuffled()
            session.append(contentsOf: remaining.prefix(sessionSize - session.count))
        }
        
        return Array(session.prefix(sessionSize))
    }
    
    /// Build easy confidence-boost set (difficulty 1-2 only)
    static func buildEasySet(from allQuestions: [Question]) -> [Question] {
        let easy = allQuestions.filter { $0.difficulty <= 2 }
        return easy.shuffled().prefix(sessionSize).map { $0 }
    }
    
    /// Check if user is on a miss streak (3+ wrong in recent history)
    static func detectMissStreak(history: [QuestionAttemptData]) -> Bool {
        let recent = history.suffix(3)
        guard recent.count == 3 else { return false }
        return recent.allSatisfy { !$0.correct }
    }
    
    /// Build mastery map: microSkill -> mastery score (0-100)
    private static func buildMasteryMap(from history: [QuestionAttemptData]) -> [String: Int] {
        var skillData: [String: (correct: Int, total: Int, confidenceSum: Int)] = [:]
        
        for attempt in history {
            let skill = attempt.microSkill
            if skillData[skill] == nil {
                skillData[skill] = (0, 0, 0)
            }
            skillData[skill]!.total += 1
            if attempt.correct {
                skillData[skill]!.correct += 1
            }
            skillData[skill]!.confidenceSum += attempt.confidence
        }
        
        var result: [String: Int] = [:]
        for (skill, data) in skillData {
            let accuracy = Double(data.correct) / Double(data.total)
            let avgConfidence = Double(data.confidenceSum) / Double(data.total) / 3.0
            let mastery = (accuracy * 0.7 + avgConfidence * 0.3) * 100
            result[skill] = Int(mastery.rounded())
        }
        return result
    }
}
