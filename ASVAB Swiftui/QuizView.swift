//
//  QuizView.swift
//  ASVAB Swiftui
//
//  Created by Garry Moyer on 2/3/26.
//

import SwiftUI
import SwiftData

struct QuizView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var allQuestions: [Question]
    
    let progress: UserProgress
    let sectionFilter: ASVABSection?
    let useEasySet: Bool
    let onComplete: ([QuestionAttemptData]) -> Void   // passes session results out
    let onBack: () -> Void
    
    @State private var session: [Question] = []
    @State private var currentIndex: Int = 0
    @State private var selectedChoice: Int? = nil
    @State private var confidence: Int? = nil
    @State private var showExplanation: Bool = false
    @State private var sessionResults: [QuestionAttemptData] = []
    
    var currentQuestion: Question? {
        guard currentIndex < session.count else { return nil }
        return session[currentIndex]
    }
    
    var answered: Bool {
        selectedChoice != nil
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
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
                
                if session.isEmpty {
                    // Loading / empty state — shown briefly while .onAppear seeds
                    VStack(spacing: 12) {
                        Text("Loading questions…")
                            .font(.sora(16))
                            .foregroundColor(.textDim)
                    }
                    .frame(maxHeight: .infinity)
                    .padding(.top, 60)
                } else if let q = currentQuestion {
                    // Header
                    HStack {
                        Text("Question \(currentIndex + 1) of \(session.count)")
                            .font(.sora(13, weight: .medium))
                            .foregroundColor(.textDim)
                        
                        Spacer()
                        
                        // Section tag
                        HStack(spacing: 4) {
                            Text("\(q.section.rawValue) · \(q.microSkill)")
                        }
                        .font(.sora(12, weight: .semibold))
                        .foregroundColor(q.section.accentColor)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(q.section.accentColorDim)
                        .cornerRadius(20)
                    }
                    .padding(.horizontal, 16)
                    
                    // Progress bar
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Rectangle()
                                .fill(Color.surface2)
                                .frame(height: 6)
                                .cornerRadius(6)
                            
                            Rectangle()
                                .fill(Color.accent)
                                .frame(width: geo.size.width * CGFloat(currentIndex) / CGFloat(session.count), height: 6)
                                .cornerRadius(6)
                                .animation(.easeOut(duration: 0.4), value: currentIndex)
                        }
                    }
                    .frame(height: 6)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 6)
                    
                    // Question stem
                    Text(q.stem)
                        .font(.sora(16))
                        .foregroundColor(.textPrimary)
                        .lineSpacing(4)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 6)
                    
                    // Choices
                    VStack(spacing: 9) {
                        ForEach(0..<q.choices.count, id: \.self) { i in
                            ChoiceButton(
                                index: i,
                                text: q.choices[i],
                                isSelected: selectedChoice == i,
                                isCorrect: i == q.correctIndex,
                                showAnswer: answered,
                                onTap: {
                                    if !answered {
                                        selectedChoice = i
                                        if i != q.correctIndex {
                                            showExplanation = true
                                        }
                                    }
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                    
                    // Confidence prompt (after answer)
                    if answered {
                        VStack(spacing: 8) {
                            Text("How confident were you?")
                                .font(.sora(13))
                                .foregroundColor(.textDim)
                            
                            HStack(spacing: 8) {
                                ForEach([("Low", 1), ("Medium", 2), ("High", 3)], id: \.1) { label, val in
                                    Button(action: { confidence = val }) {
                                        Text(label)
                                            .font(.sora(13, weight: confidence == val ? .semibold : .medium))
                                            .foregroundColor(confidence == val ? .accent : .textDim)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 9)
                                            .background(confidence == val ? Color.accentDim : Color.surface)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 10)
                                                    .stroke(confidence == val ? Color.accent : Color.border, lineWidth: 1)
                                            )
                                            .cornerRadius(10)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        
                        // Explanation card
                        if showExplanation {
                            ExplanationCard(text: q.explanation)
                                .padding(.horizontal, 16)
                        }
                        
                        // Show explanation button
                        if !showExplanation {
                            Button(action: { showExplanation = true }) {
                                HStack(spacing: 8) {
                                    Text("📖")
                                    Text("Show explanation")
                                        .font(.sora(13))
                                        .foregroundColor(.textDim)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.surface)
                                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.border, lineWidth: 1))
                                .cornerRadius(14)
                            }
                            .padding(.horizontal, 16)
                        }
                        
                        // Next button
                        Button(action: commitAnswer) {
                            Text(currentIndex < session.count - 1 ? "Next →" : "See Results")
                        }
                        .buttonStyle(PrimaryButtonStyle())
                        .padding(.horizontal, 16)
                    }
                }
            }
            .padding(.bottom, 40)
        }
        .onAppear {
            buildSessionIfNeeded()
        }
        // Re-trigger if allQuestions was empty on first appear (seed race)
        .onChange(of: allQuestions.count) {
            if session.isEmpty {
                buildSessionIfNeeded()
            }
        }
    }
    
    // ─── SESSION BUILDER ───
    private func buildSessionIfNeeded() {
        guard session.isEmpty, !allQuestions.isEmpty else { return }
        
        if useEasySet {
            session = AdaptiveEngine.buildEasySet(from: allQuestions)
        } else {
            session = AdaptiveEngine.buildSession(
                from: allQuestions,
                history: progress.history,
                sectionFilter: sectionFilter
            )
        }
    }
    
    // ─── COMMIT ANSWER ───
    func commitAnswer() {
        guard let q = currentQuestion, let choice = selectedChoice else { return }
        
        let correct = choice == q.correctIndex
        let conf = confidence ?? 2
        
        let attempt = QuestionAttemptData(
            questionID: q.id,
            section: q.section,
            microSkill: q.microSkill,
            correct: correct,
            confidence: conf
        )
        
        progress.history.append(attempt)
        sessionResults.append(attempt)
        
        // Award XP only for correct answers
        if correct {
            progress.xp += (conf == 3 ? 15 : conf == 2 ? 10 : 7)
        }
        
        progress.totalQuestionsAnswered += 1
        
        if currentIndex < session.count - 1 {
            currentIndex += 1
            selectedChoice = nil
            confidence = nil
            showExplanation = false
        } else {
            // Session complete — update streak & timestamp, then hand off results
            finishSession()
        }
    }
    
    // ─── SESSION END ───
    private func finishSession() {
        let now = Date()
        
        // Streak logic: if lastSessionDate is within 48 hours, increment;
        // if it's the same calendar day, keep current; otherwise reset to 1.
        if let last = progress.lastSessionDate {
            let calendar = Calendar.current
            let daysSince = calendar.dateComponents([.day], from: last, to: now).day ?? 999
            if daysSince == 0 {
                // Same day — don't change streak
            } else if daysSince == 1 {
                // Consecutive day
                progress.streak += 1
            } else {
                // Missed one or more days
                progress.streak = 1
            }
        }
        // else: first session ever, streak stays at 1 (the default)
        
        progress.lastSessionDate = now
        
        // Hand the results to RootView so ResultsView can display them
        onComplete(sessionResults)
    }
}

// ─── CHOICE BUTTON ───
struct ChoiceButton: View {
    let index: Int
    let text: String
    let isSelected: Bool
    let isCorrect: Bool
    let showAnswer: Bool
    let onTap: () -> Void
    
    var state: ChoiceState {
        if !showAnswer { return .normal }
        if isSelected && isCorrect { return .correct }
        if isSelected && !isCorrect { return .wrong }
        if !isSelected && isCorrect { return .revealedCorrect }
        return .normal
    }
    
    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .top, spacing: 12) {
                // Index badge
                Text(String(UnicodeScalar(65 + index)!))
                    .font(.spaceMono(12, weight: .bold))
                    .foregroundColor(state.indexColor)
                    .frame(width: 24, height: 24)
                    .background(state.indexBackground)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(state.indexBorder, lineWidth: 1))
                    .cornerRadius(6)
                
                Text(text)
                    .font(.sora(14))
                    .foregroundColor(.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(13)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(state.background)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(state.borderColor, lineWidth: 1))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(showAnswer)
    }
}

enum ChoiceState {
    case normal, correct, wrong, revealedCorrect
    
    var background: Color {
        switch self {
        case .normal: return .surface
        case .correct: return .accentDim
        case .wrong: return .dangerDim
        case .revealedCorrect: return .accentDim
        }
    }
    
    var borderColor: Color {
        switch self {
        case .normal: return .border
        case .correct: return .accent
        case .wrong: return .danger
        case .revealedCorrect: return .accent
        }
    }
    
    var indexBackground: Color {
        switch self {
        case .normal: return .surface2
        case .correct: return .accent
        case .wrong: return .danger
        case .revealedCorrect: return .accent
        }
    }
    
    var indexBorder: Color {
        switch self {
        case .normal: return .border
        case .correct, .wrong, .revealedCorrect: return .clear
        }
    }
    
    var indexColor: Color {
        switch self {
        case .normal: return .textDim
        case .correct, .revealedCorrect: return .bg
        case .wrong: return .white
        }
    }
}

// ─── EXPLANATION CARD ───
struct ExplanationCard: View {
    let text: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Text("💡")
                    .font(.system(size: 18))
                Text("Explanation")
                    .font(.sora(13, weight: .semibold))
                    .foregroundColor(.accent)
            }
            
            Text(text)
                .font(.sora(14))
                .foregroundColor(.textDim)
                .lineSpacing(3)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.surface)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.border, lineWidth: 1))
        .cornerRadius(14)
        .transition(.opacity.combined(with: .scale(scale: 0.95)))
    }
}
