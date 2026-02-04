//
//  UserProgress.swift
//  ASVAB Swiftui
//
//  Created by Garry Moyer on 2/3/26.
//

import Foundation
import SwiftData

/// Tracks user performance across all sessions
@Model
final class UserProgress {
    var xp: Int
    var streak: Int
    var totalQuestionsAnswered: Int
    var lastSessionDate: Date?
    
    // Store attempts as codable data instead of SwiftData relationship
    // This avoids complex relationship issues in SwiftData
    var history: [QuestionAttemptData]
    
    init(xp: Int = 0, streak: Int = 1, totalQuestionsAnswered: Int = 0) {
        self.xp = xp
        self.streak = streak
        self.totalQuestionsAnswered = totalQuestionsAnswered
        self.history = []
    }
    
    /// Compute mastery score per micro-skill (0-100)
    func masteryMap() -> [String: Int] {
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
            let avgConfidence = Double(data.confidenceSum) / Double(data.total) / 3.0 // normalize 1-3 to 0-1
            let mastery = (accuracy * 0.7 + avgConfidence * 0.3) * 100
            result[skill] = Int(mastery.rounded())
        }
        return result
    }
    
    /// Compute section-level accuracy (0-100)
    func sectionAccuracy() -> [ASVABSection: Int] {
        var sectionData: [ASVABSection: (correct: Int, total: Int)] = [:]
        
        for attempt in history {
            let section = attempt.section
            if sectionData[section] == nil {
                sectionData[section] = (0, 0)
            }
            sectionData[section]!.total += 1
            if attempt.correct {
                sectionData[section]!.correct += 1
            }
        }
        
        var result: [ASVABSection: Int] = [:]
        for (section, data) in sectionData {
            let accuracy = Double(data.correct) / Double(data.total) * 100
            result[section] = Int(accuracy.rounded())
        }
        return result
    }
    
    /// AFQT readiness estimate (average of sections with data).
    /// Returns nil if fewer than 2 sections have been attempted —
    /// a single section's score is not meaningful as an AFQT proxy.
    func afqtEstimate() -> Int? {
        let sectionAcc = sectionAccuracy()
        let values = ASVABSection.allCases.compactMap { sectionAcc[$0] }
        guard values.count >= 2 else { return nil }
        let avg = values.reduce(0, +) / values.count
        return avg
    }
    
    /// Get current rank based on XP
    func currentRank() -> Rank {
        Rank.allCases.last(where: { xp >= $0.minXP }) ?? .recruit
    }
    
    /// Get next rank (nil if at max)
    func nextRank() -> Rank? {
        let current = currentRank()
        guard let currentIndex = Rank.allCases.firstIndex(of: current),
              currentIndex < Rank.allCases.count - 1 else {
            return nil
        }
        return Rank.allCases[currentIndex + 1]
    }
    
    /// Rank progress percentage (0-100)
    func rankProgress() -> Int {
        let current = currentRank()
        guard let next = nextRank() else { return 100 }
        let range = next.minXP - current.minXP
        let progress = xp - current.minXP
        return Int((Double(progress) / Double(range)) * 100)
    }
}

/// Represents a single question attempt with confidence signal
/// Codable struct instead of @Model to avoid SwiftData relationship complexity
struct QuestionAttemptData: Codable {
    var questionID: String
    var section: ASVABSection
    var microSkill: String
    var correct: Bool
    var confidence: Int // 1 = Low, 2 = Medium, 3 = High
    var timestamp: Date
    
    init(questionID: String, section: ASVABSection, microSkill: String, correct: Bool, confidence: Int) {
        self.questionID = questionID
        self.section = section
        self.microSkill = microSkill
        self.correct = correct
        self.confidence = confidence
        self.timestamp = Date()
    }
}

enum Rank: String, CaseIterable {
    case recruit = "Recruit"
    case cadet = "Cadet"
    case specialist = "Specialist"
    case officer = "Officer"
    case commander = "Commander"
    
    var minXP: Int {
        switch self {
        case .recruit: return 0
        case .cadet: return 150
        case .specialist: return 400
        case .officer: return 700
        case .commander: return 1100
        }
    }
}
