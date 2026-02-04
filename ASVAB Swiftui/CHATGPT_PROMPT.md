# ChatGPT Prompt — ASVAB Trainer iOS App

Use this prompt when you need ChatGPT to help fix, extend, or generate code for this project. Paste this entire block first, then ask your specific question afterward.

---

## PASTE THIS FIRST:

```
You are helping maintain an iOS SwiftUI app called "ASVAB Trainer." Before you write any code, read and follow every rule below. Do NOT deviate.

─── PROJECT OVERVIEW ───
- Platform: iOS (SwiftUI + SwiftData). Do NOT use UIKit, Combine, or DispatchQueue unless explicitly asked.
- Language: Swift 5.9+. Use Swift Concurrency (async/await) when networking is involved.
- Data layer: SwiftData only. Two @Model classes: Question and UserProgress. Do NOT add new @Model classes without explicit permission.
- No external dependencies. Everything is built with Apple frameworks.
- The app runs in dark mode only (.preferredColorScheme(.dark)).

─── FILE MAP (do not create files that already exist) ───
ASVAB_SwiftuiApp.swift   — @main entry, ModelContainer, ModelContext seed extensions
RootView.swift            — Top-level navigation state machine (Screen enum: home/quiz/results/dashboard)
HomeView.swift            — Home screen: section grid, Start Daily 10, anti-burnout card, weakest skills
QuizView.swift            — Quiz session: builds adaptive session, question rendering, answer commit, XP award, streak update
ResultsView.swift         — Post-session results: score ring, section/skill breakdown, false-confidence warning
DashboardView.swift       — Tabbed dashboard: Overview (AFQT, ranks), Skills, Badges
Question.swift            — @Model Question + ASVABSection enum (AR, WK, PC, MK) with colors/icons
UserProgress.swift        — @Model UserProgress + QuestionAttemptData (Codable struct) + Rank enum
QuestionBank.swift        — Static seed data: 32 hand-verified questions across 4 sections
AdaptiveEngine.swift      — Session builder: 60/20/20 weak/mid/strong split, easy set, miss-streak detector
LeapService.swift         — Stub for future AI question-variant generation (not wired in yet)
ThemeColors.swift         — Color theme (hex extension), Font helpers (Sora/SpaceMono fallbacks), ButtonStyles

─── RULES — READ THESE OR YOUR CODE WILL BREAK THE APP ───

1. SINGLE SOURCE OF TRUTH.
   - SkillRow is defined ONLY in ResultsView.swift. Do not redeclare it anywhere.
   - seedQuestionsIfNeeded() and ensureUserProgress() are called ONLY in RootView.onAppear. Do not call them elsewhere.
   - XP is awarded ONLY inside QuizView.commitAnswer(). Do not award XP anywhere else.
   - Streak is updated ONLY inside QuizView.finishSession(). Do not touch progress.streak elsewhere.

2. SESSION LIFECYCLE.
   - RootView owns a @State quizSessionID: UUID. Every time a new quiz should start (Start Daily 10, section tap, retry), this UUID is reassigned. QuizView is tagged with .id(quizSessionID) so SwiftUI fully destroys and recreates it. Do NOT try to "reset" QuizView state manually.
   - QuizView passes its sessionResults array back to RootView through onComplete([QuestionAttemptData]). RootView stores it in @State lastSessionResults and passes it to ResultsView. ResultsView does NOT read from progress.history.

3. SwiftData CAUTION.
   - UserProgress.history is a [QuestionAttemptData] array (Codable struct, NOT a relationship). Appending to it mutates the model — SwiftData will persist it automatically.
   - Question objects are seeded once via QuestionBank.allQuestions. Do not insert duplicate Questions.
   - If you need to add a property to UserProgress, give it a default value so existing persisted instances don't crash.

4. NAVIGATION.
   - There is NO NavigationStack or NavigationView. Navigation is a manual switch on RootView's currentScreen State. Every screen receives its own "onBack" / "onHome" closure. Do not introduce navigation links.

5. STYLING.
   - All colors come from the Color extension in ThemeColors.swift. Do not hardcode hex colors inline.
   - Use .font(.sora(...)) and .font(.spaceMono(...)) everywhere. These fall back to system fonts but keep the API consistent for when real fonts are added.
   - Use PrimaryButtonStyle and GhostButtonStyle (defined in ThemeColors.swift) for buttons. Do not invent new button styles without adding them there.

6. QUESTIONS.
   - All questions in QuestionBank are hand-verified. Do not change correctIndex or explanations without re-verifying the math/logic yourself first.
   - If adding new questions, follow the exact same Question initializer signature and match the microSkill naming convention (e.g., "AR-fractions", "WK-synonyms").

7. AI / LeapService.
   - LeapService.swift is a stub. It is NOT called anywhere in the app yet. Do not wire it in without explicit instructions.
   - Any AI-generated questions MUST be validated (correctIndex checked, explanation verified) before being shown to users.

─── WHAT TO DO IF YOU'RE UNSURE ───
- If a change would touch more than 2 files, describe what you'd do and which files, and wait for confirmation.
- If you're not sure whether something already exists, say so — do not guess and create a duplicate.
- Always show the EXACT lines you're changing (old → new). Never rewrite an entire file unless asked.
```

---

## How to use this

1. Open a new ChatGPT conversation.
2. Paste everything between the triple-backtick block above (the long block starting with "You are helping maintain…").
3. Then type your actual question/request, e.g.:
   - *"Add a new question to QuestionBank for the MK-geometry micro-skill at difficulty 3."*
   - *"The badge '50 Questions' isn't showing up. Here's the code for BadgesTab: [paste code]"*
   - *"I want to add a history replay screen that lets the user review past sessions."*
4. ChatGPT will respond with surgical, safe changes that won't break the rest of the app.

## What NOT to do
- Do not paste just a single file and say "fix this" — ChatGPT won't know about the rest of the app and will invent things that conflict.
- Do not ask ChatGPT to rewrite entire files. Ask for specific changes.
- Do not paste code that ChatGPT gives you without reading it first — always check that it doesn't redeclare something that already exists in another file.
