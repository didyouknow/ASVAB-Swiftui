//
//  ResultsView.swift
//  ASVAB Swiftui
//
//  Created by Garry Moyer on 2/3/26.
//

import SwiftUI
import SwiftData

struct ResultsView: View {
    let progress: UserProgress
    let sessionResults: [QuestionAttemptData]   // passed in from QuizView via RootView
    let onHome: () -> Void
    let onRetry: () -> Void
    let onDashboard: () -> Void
    
    private var correctCount: Int {
        sessionResults.filter { $0.correct }.count
    }
    
    private var totalCount: Int {
        sessionResults.count
    }
    
    private var percentage: Int {
        guard totalCount > 0 else { return 0 }
        return Int((Double(correctCount) / Double(totalCount)) * 100)
    }
    
    private var xpGained: Int {
        sessionResults.reduce(0) { sum, attempt in
            sum + (attempt.correct ? (attempt.confidence == 3 ? 15 : attempt.confidence == 2 ? 10 : 7) : 0)
        }
    }
    
    private var resultMessage: String {
        if percentage >= 80 { return "Excellent!" }
        if percentage >= 60 { return "Good work." }
        if percentage >= 40 { return "Keep pushing." }
        return "Tough session."
    }
    
    private var falseConfidenceCount: Int {
        sessionResults.filter { !$0.correct && $0.confidence == 3 }.count
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                // Score ring
                VStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .stroke(Color.surface2, lineWidth: 10)
                            .frame(width: 110, height: 110)
                        
                        Circle()
                            .trim(from: 0, to: CGFloat(percentage) / 100)
                            .stroke(
                                percentage >= 70 ? Color.accent : percentage >= 50 ? Color.warn : Color.danger,
                                style: StrokeStyle(lineWidth: 10, lineCap: .round)
                            )
                            .frame(width: 110, height: 110)
                            .rotationEffect(.degrees(-90))
                            .animation(.easeOut(duration: 0.8), value: percentage)
                        
                        VStack(spacing: 0) {
                            Text("\(correctCount)")
                                .font(.spaceMono(32, weight: .bold))
                                .foregroundColor(.accent)
                            Text("/ \(totalCount)")
                                .font(.sora(12))
                                .foregroundColor(.textDim)
                        }
                    }
                    
                    Text("+\(xpGained) XP")
                        .font(.sora(14, weight: .semibold))
                        .foregroundColor(.warn)
                    
                    VStack(spacing: 2) {
                        Text(resultMessage)
                            .font(.sora(18, weight: .semibold))
                            .foregroundColor(.textPrimary)
                        
                        HStack(spacing: 4) {
                            Text("Rank:")
                                .font(.sora(13))
                                .foregroundColor(.textDim)
                            Text(progress.currentRank().rawValue)
                                .font(.sora(13, weight: .semibold))
                                .foregroundColor(.accent)
                        }
                    }
                }
                .padding(.top, 20)
                .padding(.bottom, 14)
                
                // By Section
                VStack(alignment: .leading, spacing: 10) {
                    Text("BY SECTION")
                        .font(.sora(12, weight: .semibold))
                        .foregroundColor(.textDim)
                        .tracking(1)
                    
                    ForEach(sectionBreakdown(), id: \.section) { item in
                        SkillRow(
                            label: "\(item.section.icon) \(item.section.rawValue)",
                            score: item.accuracy,
                            color: item.section.accentColor
                        )
                    }
                }
                .padding(.horizontal, 16)
                
                // False confidence warning
                if falseConfidenceCount > 0 {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 4) {
                            Text("⚠️")
                            Text("Watch Out")
                                .font(.sora(13, weight: .semibold))
                                .foregroundColor(.danger)
                        }
                        
                        Text("You marked \(falseConfidenceCount) answer(s) as \"High Confidence\" but got them wrong. These are likely misconceptions to revisit.")
                            .font(.sora(13))
                            .foregroundColor(.textDim)
                            .lineSpacing(2)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.dangerDim)
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.danger, lineWidth: 1))
                    .cornerRadius(14)
                    .padding(.horizontal, 16)
                }
                
                // Session Skills
                VStack(alignment: .leading, spacing: 10) {
                    Text("SESSION SKILLS")
                        .font(.sora(12, weight: .semibold))
                        .foregroundColor(.textDim)
                        .tracking(1)
                    
                    ForEach(skillBreakdown(), id: \.skill) { item in
                        SkillRow(label: item.skill, score: item.accuracy)
                    }
                }
                .padding(.horizontal, 16)
                
                // Buttons
                VStack(spacing: 8) {
                    Button(action: onRetry) {
                        HStack(spacing: 8) {
                            Text("▶")
                            Text("Another Session")
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    
                    Button(action: onHome) {
                        Text("Back to Home")
                    }
                    .buttonStyle(GhostButtonStyle())
                    
                    Button(action: onDashboard) {
                        Text("View Dashboard")
                    }
                    .buttonStyle(GhostButtonStyle())
                }
                .padding(.horizontal, 16)
            }
            .padding(.bottom, 40)
        }
    }
    
    private func sectionBreakdown() -> [(section: ASVABSection, accuracy: Int)] {
        var sectionData: [ASVABSection: (correct: Int, total: Int)] = [:]
        
        for attempt in sessionResults {
            if sectionData[attempt.section] == nil {
                sectionData[attempt.section] = (0, 0)
            }
            sectionData[attempt.section]!.total += 1
            if attempt.correct {
                sectionData[attempt.section]!.correct += 1
            }
        }
        
        return sectionData.map { section, data in
            let acc = Int((Double(data.correct) / Double(data.total)) * 100)
            return (section, acc)
        }.sorted { $0.section.rawValue < $1.section.rawValue }
    }
    
    private func skillBreakdown() -> [(skill: String, accuracy: Int)] {
        var skillData: [String: (correct: Int, total: Int)] = [:]
        
        for attempt in sessionResults {
            let skill = attempt.microSkill
            if skillData[skill] == nil {
                skillData[skill] = (0, 0)
            }
            skillData[skill]!.total += 1
            if attempt.correct {
                skillData[skill]!.correct += 1
            }
        }
        
        return skillData.map { skill, data in
            let acc = Int((Double(data.correct) / Double(data.total)) * 100)
            return (skill, acc)
        }.sorted { $0.skill < $1.skill }
    }
}

// ─── SKILL ROW (with custom color option) ───
struct SkillRow: View {
    let label: String
    let score: Int
    var color: Color? = nil
    
    private var computedColor: Color {
        color ?? (score >= 70 ? .accent : score >= 45 ? .warn : .danger)
    }
    
    var body: some View {
        HStack(spacing: 10) {
            Text(label)
                .font(.sora(13, weight: .medium))
                .foregroundColor(.textPrimary)
            
            Spacer()
            
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.surface2)
                        .frame(height: 8)
                        .cornerRadius(4)
                    
                    Rectangle()
                        .fill(computedColor)
                        .frame(width: geo.size.width * CGFloat(score) / 100, height: 8)
                        .cornerRadius(4)
                        .animation(.easeOut(duration: 0.6), value: score)
                }
            }
            .frame(maxWidth: 120, maxHeight: 8)
            
            Text("\(score)%")
                .font(.spaceMono(13, weight: .bold))
                .foregroundColor(computedColor)
                .frame(width: 38, alignment: .trailing)
        }
        .padding(.vertical, 10)
        .overlay(
            Rectangle()
                .fill(Color.border)
                .frame(height: 1),
            alignment: .bottom
        )
    }
}
