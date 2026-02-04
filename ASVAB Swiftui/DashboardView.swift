//
//  DashboardView.swift
//  ASVAB Swiftui
//
//  Created by Garry Moyer on 2/3/26.
//

import SwiftUI
import SwiftData

struct DashboardView: View {
    let progress: UserProgress
    let onBack: () -> Void
    
    @State private var selectedTab: DashTab = .overview
    
    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                // Back button
                HStack {
                    Button(action: onBack) {
                        HStack(spacing: 4) {
                            Text("←")
                            Text("Back")
                        }
                        .font(.sora(13))
                        .foregroundColor(.textDim)
                    }
                    Spacer()
                }
                .padding(.horizontal, 16)
                
                // Tab pills
                HStack(spacing: 6) {
                    ForEach(DashTab.allCases, id: \.self) { tab in
                        Button(action: { selectedTab = tab }) {
                            Text(tab.rawValue)
                                .font(.sora(13, weight: selectedTab == tab ? .semibold : .medium))
                                .foregroundColor(selectedTab == tab ? .bg : .textDim)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(selectedTab == tab ? Color.accent : Color.surface)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(selectedTab == tab ? Color.accent : Color.border, lineWidth: 1)
                                )
                                .cornerRadius(10)
                        }
                    }
                }
                .padding(.horizontal, 16)
                
                // Content
                switch selectedTab {
                case .overview:
                    OverviewTab(progress: progress)
                case .skills:
                    SkillsTab(progress: progress)
                case .badges:
                    BadgesTab(progress: progress)
                }
            }
            .padding(.bottom, 40)
        }
    }
}

enum DashTab: String, CaseIterable {
    case overview = "Overview"
    case skills = "Skills"
    case badges = "Badges"
}

// ─── OVERVIEW TAB ───
struct OverviewTab: View {
    let progress: UserProgress
    
    var body: some View {
        VStack(spacing: 18) {
            // AFQT Readiness
            VStack(spacing: 8) {
                Text("AFQT READINESS ESTIMATE")
                    .font(.sora(12, weight: .semibold))
                    .foregroundColor(.textDim)
                    .tracking(1)
                
                if let afqt = progress.afqtEstimate() {
                    Text("\(afqt)")
                        .font(.spaceMono(42, weight: .bold))
                        .foregroundColor(.accent)
                } else {
                    Text("—")
                        .font(.spaceMono(42, weight: .bold))
                        .foregroundColor(.textDim)
                }
                
                Text("Approximate practice estimate — not an official score")
                    .font(.sora(12))
                    .foregroundColor(.textDim)
                    .italic()
                    .multilineTextAlignment(.center)
            }
            .padding(20)
            .frame(maxWidth: .infinity)
            .background(Color.surface)
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.border, lineWidth: 1))
            .cornerRadius(16)
            .padding(.horizontal, 16)
            
            // Section grid
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(ASVABSection.allCases, id: \.self) { section in
                    DashSectionCard(section: section, accuracy: progress.sectionAccuracy()[section])
                }
            }
            .padding(.horizontal, 16)
            
            // Rank progress
            VStack(spacing: 8) {
                HStack {
                    Text("Rank: \(progress.currentRank().rawValue)")
                        .font(.sora(13))
                        .foregroundColor(.textDim)
                    
                    Spacer()
                    
                    if let next = progress.nextRank() {
                        Text("\(next.minXP - progress.xp) XP to \(next.rawValue)")
                            .font(.sora(13, weight: .semibold))
                            .foregroundColor(.accent)
                    } else {
                        Text("Max Rank!")
                            .font(.sora(13, weight: .semibold))
                            .foregroundColor(.accent)
                    }
                }
                
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .fill(Color.surface2)
                            .frame(height: 8)
                            .cornerRadius(4)
                        
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    colors: [.accent, .warn],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geo.size.width * CGFloat(progress.rankProgress()) / 100, height: 8)
                            .cornerRadius(4)
                            .animation(.easeOut(duration: 0.6), value: progress.rankProgress())
                    }
                }
                .frame(height: 8)
            }
            .padding(16)
            .background(Color.surface)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.border, lineWidth: 1))
            .cornerRadius(14)
            .padding(.horizontal, 16)
            
            // Questions answered
            VStack(spacing: 8) {
                Text("QUESTIONS ANSWERED")
                    .font(.sora(12, weight: .semibold))
                    .foregroundColor(.textDim)
                    .tracking(1)
                
                Text("\(progress.totalQuestionsAnswered)")
                    .font(.spaceMono(28, weight: .bold))
                    .foregroundColor(.accent)
            }
            .padding(14)
            .frame(maxWidth: .infinity)
            .background(Color.surface)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.border, lineWidth: 1))
            .cornerRadius(14)
            .padding(.horizontal, 16)
        }
    }
}

// ─── SKILLS TAB ───
struct SkillsTab: View {
    let progress: UserProgress
    
    var allSkills: [(skill: String, score: Int)] {
        progress.masteryMap().map { ($0.key, $0.value) }.sorted { $0.score < $1.score }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("ALL MICRO-SKILLS")
                .font(.sora(12, weight: .semibold))
                .foregroundColor(.textDim)
                .tracking(1)
                .padding(.horizontal, 16)
            
            if allSkills.isEmpty {
                Text("No skill data yet. Start a session to populate this.")
                    .font(.sora(14))
                    .foregroundColor(.textDim)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
            } else {
                ForEach(allSkills, id: \.skill) { item in
                    SkillRow(label: item.skill, score: item.score)
                        .padding(.horizontal, 16)
                }
            }
        }
    }
}

// ─── BADGES TAB ───
struct BadgesTab: View {
    let progress: UserProgress
    
    private var badges: [Badge] {
        [
            Badge(label: "First Session", icon: "🎯", earned: progress.totalQuestionsAnswered >= 10),
            Badge(label: "7-Day Streak", icon: "🔥", earned: progress.streak >= 7),
            Badge(label: "Fixed a Weakness", icon: "💪", earned: progress.masteryMap().values.contains { $0 >= 80 }),
            Badge(label: "50 Questions", icon: "📚", earned: progress.totalQuestionsAnswered >= 50)
        ]
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            // Badges
            VStack(alignment: .leading, spacing: 10) {
                Text("BADGES")
                    .font(.sora(12, weight: .semibold))
                    .foregroundColor(.textDim)
                    .tracking(1)
                
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                    ForEach(badges, id: \.label) { badge in
                        BadgeCard(badge: badge)
                    }
                }
            }
            .padding(.horizontal, 16)
            
            // Rank tiers
            VStack(alignment: .leading, spacing: 10) {
                Text("RANK TIERS")
                    .font(.sora(12, weight: .semibold))
                    .foregroundColor(.textDim)
                    .tracking(1)
                
                ForEach(Rank.allCases, id: \.self) { rank in
                    RankRow(rank: rank, userXP: progress.xp)
                }
            }
            .padding(.horizontal, 16)
        }
    }
}

// ─── DASH SECTION CARD ───
struct DashSectionCard: View {
    let section: ASVABSection
    let accuracy: Int?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                HStack(spacing: 4) {
                    Text(section.icon)
                        .font(.system(size: 14))
                    Text(section.rawValue)
                        .font(.sora(12, weight: .medium))
                        .foregroundColor(.textDim)
                }
                
                Spacer()
                
                Text(accuracy != nil ? "\(accuracy!)%" : "—")
                    .font(.spaceMono(22, weight: .bold))
                    .foregroundColor(section.accentColor)
            }
            
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.surface2)
                        .frame(height: 6)
                        .cornerRadius(3)
                    
                    Rectangle()
                        .fill(section.accentColor)
                        .frame(width: geo.size.width * CGFloat(accuracy ?? 0) / 100, height: 6)
                        .cornerRadius(3)
                        .animation(.easeOut(duration: 0.5), value: accuracy)
                }
            }
            .frame(height: 6)
        }
        .padding(14)
        .background(Color.surface)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.border, lineWidth: 1))
        .cornerRadius(14)
    }
}

// ─── BADGE CARD ───
struct BadgeCard: View {
    let badge: Badge
    
    var body: some View {
        HStack(spacing: 5) {
            Text(badge.earned ? badge.icon : "🔒")
                .font(.system(size: 14))
            Text(badge.label)
                .font(.sora(12))
                .foregroundColor(badge.earned ? .warn : .textDim)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 5)
        .background(Color.surface2)
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(badge.earned ? Color.warn : Color.border, lineWidth: 1))
        .cornerRadius(20)
    }
}

struct Badge {
    let label: String
    let icon: String
    let earned: Bool
}

// ─── RANK ROW ───
struct RankRow: View {
    let rank: Rank
    let userXP: Int
    
    private var achieved: Bool {
        userXP >= rank.minXP
    }
    
    var body: some View {
        HStack(spacing: 10) {
            Text("\(achieved ? "✓ " : "")\(rank.rawValue)")
                .font(.sora(13, weight: achieved ? .semibold : .regular))
                .foregroundColor(achieved ? .accent : .textDim)
            
            Spacer()
            
            Text("\(rank.minXP) XP")
                .font(.sora(12))
                .foregroundColor(.textDim)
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
