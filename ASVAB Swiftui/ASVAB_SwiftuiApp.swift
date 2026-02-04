//
//  ASVAB_SwiftuiApp.swift
//  ASVAB Swiftui
//
//  Created by Garry Moyer on 2/3/26.
//

import SwiftUI
import SwiftData

@main
struct ASVAB_SwiftuiApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(for: [Question.self, UserProgress.self])
    }
}

// ─── SEED DATA HELPER ───
extension ModelContext {
    /// Seed initial question bank if empty
    func seedQuestionsIfNeeded() {
        let descriptor = FetchDescriptor<Question>()
        guard let count = try? self.fetchCount(descriptor), count == 0 else {
            return
        }
        
        for q in QuestionBank.allQuestions {
            self.insert(q)
        }
        
        try? self.save()
    }
    
    /// Create initial UserProgress if none exists
    func ensureUserProgress() {
        let descriptor = FetchDescriptor<UserProgress>()
        guard let count = try? self.fetchCount(descriptor), count == 0 else {
            return
        }
        
        let progress = UserProgress()
        self.insert(progress)
        try? self.save()
    }
}
