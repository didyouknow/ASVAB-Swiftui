//
//  RootView.swift
//  ASVAB Swiftui
//
//  Created by Garry Moyer on 2/3/26.
//

import SwiftUI
import SwiftData

/// Root navigation container
struct RootView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var progressList: [UserProgress]
    @State private var currentScreen: Screen = .home
    @State private var focusSection: ASVABSection?
    @State private var useEasySet: Bool = false
    
    /// Unique token that changes every time we want a fresh quiz.
    /// Changing this forces SwiftUI to destroy & recreate QuizView.
    @State private var quizSessionID: UUID = UUID()
    
    /// Results from the most recent quiz session, passed through so
    /// ResultsView always shows exactly what was just played.
    @State private var lastSessionResults: [QuestionAttemptData] = []
    
    private var progress: UserProgress {
        if let existing = progressList.first {
            return existing
        }
        let newProgress = UserProgress()
        modelContext.insert(newProgress)
        return newProgress
    }
    
    var body: some View {
        ZStack {
            Color.bg.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HeaderView(progress: progress, onDashboardTap: {
                    currentScreen = .dashboard
                })
                .padding(.horizontal, 16)
                .padding(.top, 8)
                
                // Content
                switch currentScreen {
                case .home:
                    HomeView(
                        progress: progress,
                        onStartSession: { section in
                            focusSection = section
                            useEasySet = false
                            quizSessionID = UUID()       // force fresh QuizView
                            currentScreen = .quiz
                        },
                        onStartEasySet: {
                            focusSection = nil
                            useEasySet = true
                            quizSessionID = UUID()
                            currentScreen = .quiz
                        },
                        onDashboard: {
                            currentScreen = .dashboard
                        }
                    )
                case .quiz:
                    QuizView(
                        progress: progress,
                        sectionFilter: focusSection,
                        useEasySet: useEasySet,
                        onComplete: { results in
                            lastSessionResults = results
                            currentScreen = .results
                        },
                        onBack: {
                            currentScreen = .home
                        }
                    )
                    .id(quizSessionID)   // <-- forces full rebuild on retry / new session
                    
                case .results:
                    ResultsView(
                        progress: progress,
                        sessionResults: lastSessionResults,
                        onHome: {
                            currentScreen = .home
                        },
                        onRetry: {
                            focusSection = nil
                            useEasySet = false
                            quizSessionID = UUID()       // force fresh QuizView
                            currentScreen = .quiz
                        },
                        onDashboard: {
                            currentScreen = .dashboard
                        }
                    )
                case .dashboard:
                    DashboardView(
                        progress: progress,
                        onBack: {
                            currentScreen = .home
                        }
                    )
                }
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            // One-time seed on very first launch
            modelContext.seedQuestionsIfNeeded()
            modelContext.ensureUserProgress()
        }
    }
}

enum Screen {
    case home, quiz, results, dashboard
}

// ─── HEADER ───
struct HeaderView: View {
    let progress: UserProgress
    let onDashboardTap: () -> Void
    
    var body: some View {
        HStack {
            HStack(spacing: 10) {
                // XP Badge
                HStack(spacing: 6) {
                    Text("⚡")
                    Text("\(progress.xp)")
                        .font(.spaceMono(13, weight: .semibold))
                        .foregroundColor(.accent)
                    Text("XP")
                        .font(.sora(13))
                        .foregroundColor(.textDim)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.surface2)
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.border, lineWidth: 1))
                .cornerRadius(20)
                
                // Streak
                HStack(spacing: 5) {
                    Text("🔥")
                    Text("\(progress.streak)")
                        .font(.sora(13, weight: .semibold))
                        .foregroundColor(.warn)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.surface2)
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.border, lineWidth: 1))
                .cornerRadius(20)
            }
            
            Spacer()
            
            // Rank + Dashboard button
            HStack(spacing: 8) {
                Text(progress.currentRank().rawValue.uppercased())
                    .font(.sora(13, weight: .semibold))
                    .foregroundColor(.accent)
                    .tracking(0.5)
                
                Button(action: onDashboardTap) {
                    Text("📊")
                        .font(.system(size: 16))
                        .frame(width: 32, height: 32)
                        .background(Color.surface2)
                        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.border, lineWidth: 1))
                        .cornerRadius(20)
                }
            }
        }
        .padding(.bottom, 8)
    }
}
