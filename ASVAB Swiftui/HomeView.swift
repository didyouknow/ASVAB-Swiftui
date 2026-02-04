//
//  HomeView.swift
//  ASVAB Swiftui
//
//  Created by Garry Moyer on 2/3/26.
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var allQuestions: [Question]
    
    let progress: UserProgress
    let onStartSession: (ASVABSection?) -> Void
    let onStartEasySet: () -> Void
    let onDashboard: () -> Void
    
    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                // Hero
                VStack(spacing: 4) {
                    HStack(spacing: 0) {
                        Text("ASVAB ")
                            .font(.sora(26, weight: .bold))
                            .foregroundColor(.textPrimary)
                        Text("Trainer")
                            .font(.sora(26, weight: .bold))
                            .foregroundColor(.accent)
                    }
                    .tracking(-0.5)
                    
                    Text("Adaptive prep. 10 questions at a time.")
                        .font(.sora(14))
                        .foregroundColor(.textDim)
                }
                .padding(.top, 16)
                .padding(.bottom, 12)
                
                // Section Grid
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ForEach(ASVABSection.allCases, id: \.self) { section in
                        SectionCard(
                            section: section,
                            accuracy: progress.sectionAccuracy()[section],
                            onTap: {
                                onStartSession(section)
                            }
                        )
                    }
                }
                
                // Anti-burnout prompt
                if AdaptiveEngine.detectMissStreak(history: progress.history) {
                    AntiBurnoutCard(onStart: {
                        onStartEasySet()
                    })
                }
                
                // Start Daily 10
                Button(action: { onStartSession(nil) }) {
                    HStack(spacing: 8) {
                        Text("▶")
                        Text("Start Daily 10")
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                
                // Weakest Skills
                let masteryMap = progress.masteryMap()
                let weakest = masteryMap.sorted { $0.value < $1.value }.prefix(3)
                
                if !weakest.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("WEAKEST SKILLS")
                            .font(.sora(12, weight: .semibold))
                            .foregroundColor(.textDim)
                            .tracking(1)
                        
                        ForEach(Array(weakest), id: \.key) { skill, score in
                            SkillRow(label: skill, score: score)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 40)
        }
    }
}

// ─── SECTION CARD ───
struct SectionCard: View {
    let section: ASVABSection
    let accuracy: Int?
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            ZStack(alignment: .topTrailing) {
                // Glow effect
                Circle()
                    .fill(section.accentColor)
                    .frame(width: 80, height: 80)
                    .blur(radius: 30)
                    .opacity(0.12)
                    .offset(x: 20, y: -20)
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(section.icon)
                            .font(.system(size: 22))
                        Spacer()
                        Text(accuracy != nil ? "\(accuracy!)%" : "—")
                            .font(.spaceMono(12, weight: .bold))
                            .foregroundColor(section.accentColor)
                    }
                    
                    Text(section.rawValue)
                        .font(.sora(14, weight: .semibold))
                        .foregroundColor(.textPrimary)
                    
                    Text(section.fullName)
                        .font(.sora(11))
                        .foregroundColor(.textDim)
                        .lineLimit(1)
                    
                    // Progress bar
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Rectangle()
                                .fill(Color.surface2)
                                .frame(height: 5)
                                .cornerRadius(4)
                            
                            Rectangle()
                                .fill(section.accentColor)
                                .frame(width: geo.size.width * CGFloat(accuracy ?? 0) / 100, height: 5)
                                .cornerRadius(4)
                        }
                    }
                    .frame(height: 5)
                    .padding(.top, 6)
                }
                .padding(14)
            }
            .frame(height: 140)
            .background(Color.surface)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.border, lineWidth: 1))
            .cornerRadius(14)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// ─── ANTI-BURNOUT CARD ───
struct AntiBurnoutCard: View {
    let onStart: () -> Void
    
    var body: some View {
        VStack(spacing: 10) {
            Text("⚡ Feeling stuck? Let's build some momentum with easier questions first.")
                .font(.sora(14))
                .foregroundColor(.textPrimary)
                .multilineTextAlignment(.center)
                .lineSpacing(2)
            
            Button(action: onStart) {
                Text("Confidence Boost Set")
                    .font(.sora(14, weight: .bold))
                    .foregroundColor(.bg)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Color.warn)
                    .cornerRadius(10)
            }
        }
        .padding(16)
        .background(Color.warnDim)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.warn, lineWidth: 1))
        .cornerRadius(14)
    }
}

// SkillRow is defined in ResultsView.swift (single source of truth, supports optional color parameter)
