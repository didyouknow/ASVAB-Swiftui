import Foundation
import SwiftUI
import SwiftData

/// Represents a single ASVAB question with metadata for adaptive selection
@Model
final class Question {
    var id: String
    var section: ASVABSection
    var microSkill: String // e.g., "AR-fractions", "WK-synonyms"
    var difficulty: Int // 1-5 scale
    var stem: String
    var choices: [String]
    var correctIndex: Int
    var explanation: String // Gold explanation (vetted, non-AI)
    
    init(
        id: String,
        section: ASVABSection,
        microSkill: String,
        difficulty: Int,
        stem: String,
        choices: [String],
        correctIndex: Int,
        explanation: String
    ) {
        self.id = id
        self.section = section
        self.microSkill = microSkill
        self.difficulty = difficulty
        self.stem = stem
        self.choices = choices
        self.correctIndex = correctIndex
        self.explanation = explanation
    }
}

enum ASVABSection: String, Codable, CaseIterable {
    case AR = "AR" // Arithmetic Reasoning
    case WK = "WK" // Word Knowledge
    case PC = "PC" // Paragraph Comprehension
    case MK = "MK" // Mathematics Knowledge
    
    var fullName: String {
        switch self {
        case .AR: return "Arithmetic Reasoning"
        case .WK: return "Word Knowledge"
        case .PC: return "Paragraph Comprehension"
        case .MK: return "Mathematics Knowledge"
        }
    }
    
    var icon: String {
        switch self {
        case .AR: return "🔢"
        case .WK: return "📖"
        case .PC: return "📝"
        case .MK: return "📐"
        }
    }
    
    var accentColor: Color {
        switch self {
        case .AR: return .accentAR
        case .WK: return .accentWK
        case .PC: return .accentPC
        case .MK: return .accentMK
        }
    }
    
    var accentColorDim: Color {
        switch self {
        case .AR: return .accentARDim
        case .WK: return .accentWKDim
        case .PC: return .accentPCDim
        case .MK: return .accentMKDim
        }
    }
}
