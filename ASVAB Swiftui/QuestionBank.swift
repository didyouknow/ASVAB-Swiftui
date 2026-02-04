import Foundation

/// Seed question bank (matches verified React artifact questions)
struct QuestionBank {
    static let allQuestions: [Question] = [
        // ─── Arithmetic Reasoning (AR) ───
        Question(
            id: "ar-01", section: .AR, microSkill: "AR-fractions", difficulty: 2,
            stem: "A recipe calls for ¾ cup of sugar. If you want to make half the recipe, how much sugar do you need?",
            choices: ["⅜ cup", "½ cup", "⅝ cup", "¼ cup"], correctIndex: 0,
            explanation: "Half of ¾ means multiplying ¾ × ½. Multiply numerators: 3 × 1 = 3. Multiply denominators: 4 × 2 = 8. Result: 3/8 cup."
        ),
        Question(
            id: "ar-02", section: .AR, microSkill: "AR-fractions", difficulty: 3,
            stem: "If ⅓ of a class scored above 80%, and there are 27 students, how many scored above 80%?",
            choices: ["7", "8", "9", "10"], correctIndex: 2,
            explanation: "⅓ of 27 = 27 ÷ 3 = 9 students scored above 80%."
        ),
        Question(
            id: "ar-03", section: .AR, microSkill: "AR-percentages", difficulty: 2,
            stem: "A jacket costs $80. It is on sale for 25% off. What is the sale price?",
            choices: ["$55", "$60", "$65", "$70"], correctIndex: 1,
            explanation: "25% of $80 = $80 × 0.25 = $20 discount. Sale price = $80 − $20 = $60."
        ),
        Question(
            id: "ar-04", section: .AR, microSkill: "AR-percentages", difficulty: 3,
            stem: "A store marks up an item by 40%, then offers a 20% discount. What is the net change in price?",
            choices: ["12% increase", "10% increase", "20% increase", "No change"], correctIndex: 0,
            explanation: "Start at 100. After 40% markup: 140. After 20% discount: 140 × 0.80 = 112. Net change = +12%."
        ),
        Question(
            id: "ar-05", section: .AR, microSkill: "AR-ratios", difficulty: 2,
            stem: "The ratio of boys to girls in a class is 3:5. If there are 24 students total, how many are boys?",
            choices: ["8", "9", "10", "12"], correctIndex: 1,
            explanation: "Total parts = 3 + 5 = 8. Each part = 24 ÷ 8 = 3. Boys = 3 × 3 = 9."
        ),
        Question(
            id: "ar-06", section: .AR, microSkill: "AR-ratios", difficulty: 3,
            stem: "Fuel is mixed in a 2:3 ratio of oil to gasoline. How many liters of oil are in a 10-liter mixture?",
            choices: ["3 L", "4 L", "5 L", "6 L"], correctIndex: 1,
            explanation: "Total parts = 2 + 3 = 5. Oil = (2/5) × 10 = 4 liters."
        ),
        Question(
            id: "ar-07", section: .AR, microSkill: "AR-word-problems", difficulty: 4,
            stem: "Train A travels at 60 mph. Train B travels at 40 mph in the same direction. If A is 50 miles behind B, how long until A catches B?",
            choices: ["2 hours", "2.5 hours", "3 hours", "4 hours"], correctIndex: 1,
            explanation: "Relative speed = 60 − 40 = 20 mph (how fast A closes the gap). Time = distance ÷ relative speed = 50 ÷ 20 = 2.5 hours."
        ),
        Question(
            id: "ar-08", section: .AR, microSkill: "AR-fractions", difficulty: 1,
            stem: "What is ½ + ¼?",
            choices: ["¾", "⅔", "⅝", "½"], correctIndex: 0,
            explanation: "Convert ½ to ¼: ½ = 2/4. Then 2/4 + 1/4 = 3/4."
        ),
        
        // ─── Word Knowledge (WK) ───
        Question(
            id: "wk-01", section: .WK, microSkill: "WK-synonyms", difficulty: 2,
            stem: "ARDUOUS most nearly means:",
            choices: ["Easy", "Difficult", "Quick", "Fun"], correctIndex: 1,
            explanation: "Arduous means involving great effort or difficulty. A synonym would be laborious or strenuous."
        ),
        Question(
            id: "wk-02", section: .WK, microSkill: "WK-synonyms", difficulty: 3,
            stem: "EPHEMERAL most nearly means:",
            choices: ["Eternal", "Massive", "Fleeting", "Silent"], correctIndex: 2,
            explanation: "Ephemeral means lasting a very short time. Fleeting, transient, and momentary are all close synonyms."
        ),
        Question(
            id: "wk-03", section: .WK, microSkill: "WK-synonyms", difficulty: 4,
            stem: "OBFUSCATE most nearly means:",
            choices: ["Clarify", "Confuse", "Celebrate", "Reveal"], correctIndex: 1,
            explanation: "Obfuscate means to make something unclear or hard to understand. It comes from the Latin 'obscurus,' meaning dark or dim."
        ),
        Question(
            id: "wk-04", section: .WK, microSkill: "WK-antonyms", difficulty: 2,
            stem: "The opposite of BENEVOLENT is:",
            choices: ["Kind", "Generous", "Malevolent", "Gentle"], correctIndex: 2,
            explanation: "Benevolent means wishing well for others. Malevolent is the direct antonym, meaning wishing harm or evil upon others."
        ),
        Question(
            id: "wk-05", section: .WK, microSkill: "WK-antonyms", difficulty: 3,
            stem: "The opposite of AUSTERE is:",
            choices: ["Lavish", "Simple", "Harsh", "Strict"], correctIndex: 0,
            explanation: "Austere means severe and unadorned. Lavish is the opposite — meaning extravagant, luxurious, and abundant."
        ),
        Question(
            id: "wk-06", section: .WK, microSkill: "WK-synonyms", difficulty: 1,
            stem: "BRAVE most nearly means:",
            choices: ["Scared", "Courageous", "Weak", "Slow"], correctIndex: 1,
            explanation: "Brave and courageous both mean willing to face danger or difficulty without fear."
        ),
        Question(
            id: "wk-07", section: .WK, microSkill: "WK-context", difficulty: 3,
            stem: "\"The professor's lecture was so DIDACTIC that students felt talked down to.\" DIDACTIC most nearly means:",
            choices: ["Inspiring", "Instructive in a patronizing way", "Entertaining", "Boring"], correctIndex: 1,
            explanation: "Didactic means intended to instruct, but often carries a negative connotation of being overly preachy or condescending."
        ),
        Question(
            id: "wk-08", section: .WK, microSkill: "WK-context", difficulty: 2,
            stem: "\"She gave an ELOQUENT speech that moved the audience to tears.\" ELOQUENT most nearly means:",
            choices: ["Short", "Well-spoken", "Quiet", "Dull"], correctIndex: 1,
            explanation: "Eloquent means fluent and persuasive in speech or writing. It implies both skill and impact."
        ),
        
        // ─── Paragraph Comprehension (PC) ───
        Question(
            id: "pc-01", section: .PC, microSkill: "PC-main-idea", difficulty: 2,
            stem: "\"Ocean currents play a critical role in regulating global climate. Warm currents near the equator distribute heat to cooler regions, while cold currents bring nutrients to the surface, supporting marine ecosystems. Without these currents, weather patterns worldwide would shift dramatically.\"\n\nWhat is the main idea?",
            choices: [
                "Ocean currents affect global climate and ecosystems",
                "Warm water is found at the equator",
                "Marine life depends only on nutrients",
                "Weather patterns never change"
            ], correctIndex: 0,
            explanation: "The paragraph opens and closes with the broad claim that ocean currents regulate climate, then supports it with details about heat distribution and nutrients. The main idea captures the full scope."
        ),
        Question(
            id: "pc-02", section: .PC, microSkill: "PC-main-idea", difficulty: 3,
            stem: "\"Volunteering abroad exposes individuals to diverse cultures, building empathy and adaptability. However, critics argue that poorly organized trips can harm local communities more than help them. The key lies in choosing programs that prioritize sustainable, community-led initiatives.\"\n\nWhat is the author's central point?",
            choices: [
                "Volunteering abroad is always beneficial",
                "Abroad volunteering has both benefits and risks, so program choice matters",
                "Critics are wrong about volunteering",
                "Local communities don't need outside help"
            ], correctIndex: 1,
            explanation: "The paragraph presents both sides — benefits and criticisms — then concludes with a qualifying statement. The central point is the balanced takeaway, not either extreme."
        ),
        Question(
            id: "pc-03", section: .PC, microSkill: "PC-detail", difficulty: 2,
            stem: "\"The Sahara Desert spans 11 countries in North Africa. Despite its harsh conditions, it is home to over 2 million people, many of whom are nomadic Tuareg tribes. The Tuareg have adapted to the extreme heat by traveling at night and wearing loose, light-colored clothing.\"\n\nHow do the Tuareg adapt to the heat?",
            choices: [
                "By building underground shelters",
                "By traveling at night and wearing loose, light clothing",
                "By staying near water sources at all times",
                "By avoiding the desert entirely"
            ], correctIndex: 1,
            explanation: "The passage directly states two adaptations: traveling at night and wearing loose, light-colored clothing. This is a detail recall question — the answer is explicitly stated."
        ),
        Question(
            id: "pc-04", section: .PC, microSkill: "PC-inference", difficulty: 3,
            stem: "\"After the company introduced flexible work hours, employee satisfaction surveys rose 34%. Absenteeism dropped by half within one quarter. The HR director noted that productivity metrics remained stable throughout the transition.\"\n\nWhat can be inferred?",
            choices: [
                "Flexible hours improved morale without hurting output",
                "The company lost money during the change",
                "Employees worked fewer total hours",
                "The HR director opposed the policy"
            ], correctIndex: 0,
            explanation: "Satisfaction went up, absenteeism dropped, and productivity stayed stable — together these support the inference that morale improved without sacrificing output. Nothing in the text supports the other claims."
        ),
        Question(
            id: "pc-05", section: .PC, microSkill: "PC-detail", difficulty: 1,
            stem: "\"The human heart beats approximately 100,000 times each day. Each beat pumps blood through a network of blood vessels that, if laid end to end, would stretch over 60,000 miles.\"\n\nHow many times does the heart beat per day?",
            choices: ["10,000", "50,000", "100,000", "200,000"], correctIndex: 2,
            explanation: "This is a direct detail question. The first sentence states the heart beats approximately 100,000 times each day."
        ),
        Question(
            id: "pc-06", section: .PC, microSkill: "PC-inference", difficulty: 4,
            stem: "\"Several nations have recently restricted single-use plastics. Despite industry lobbying, public support for these bans has grown steadily. Marine biologists report measurable improvements in coastal ecosystems within two years of implementation.\"\n\nWhat does this suggest about the future of plastic regulation?",
            choices: [
                "Plastic bans will likely expand as evidence and support grow",
                "Industry lobbying will eventually stop all bans",
                "Marine ecosystems are unaffected by plastic",
                "Public opinion has no influence on policy"
            ], correctIndex: 0,
            explanation: "The passage shows growing public support, scientific evidence of results, and bans already in place despite industry resistance — all pointing toward likely expansion of such policies."
        ),
        
        // ─── Mathematics Knowledge (MK) ───
        Question(
            id: "mk-01", section: .MK, microSkill: "MK-algebra", difficulty: 2,
            stem: "Solve for x: 3x + 7 = 22",
            choices: ["x = 4", "x = 5", "x = 6", "x = 7"], correctIndex: 1,
            explanation: "Subtract 7 from both sides: 3x = 15. Divide both sides by 3: x = 5."
        ),
        Question(
            id: "mk-02", section: .MK, microSkill: "MK-algebra", difficulty: 3,
            stem: "If 2(x − 3) = 4x − 14, what is x?",
            choices: ["x = 2", "x = 3", "x = 4", "x = 5"], correctIndex: 2,
            explanation: "Distribute: 2x − 6 = 4x − 14. Subtract 2x: −6 = 2x − 14. Add 14: 8 = 2x. Divide by 2: x = 4."
        ),
        Question(
            id: "mk-03", section: .MK, microSkill: "MK-geometry", difficulty: 2,
            stem: "A rectangle has a length of 12 cm and a width of 5 cm. What is its area?",
            choices: ["34 cm²", "60 cm²", "70 cm²", "24 cm²"], correctIndex: 1,
            explanation: "Area of a rectangle = length × width = 12 × 5 = 60 cm²."
        ),
        Question(
            id: "mk-04", section: .MK, microSkill: "MK-geometry", difficulty: 3,
            stem: "A circle has a radius of 7 cm. What is its approximate area? (Use π ≈ 3.14)",
            choices: ["43.96 cm²", "153.86 cm²", "87.92 cm²", "44 cm²"], correctIndex: 1,
            explanation: "Area = π × r² = 3.14 × 7² = 3.14 × 49 = 153.86 cm²."
        ),
        Question(
            id: "mk-05", section: .MK, microSkill: "MK-exponents", difficulty: 3,
            stem: "What is 2⁵ + 3²?",
            choices: ["35", "37", "41", "40"], correctIndex: 2,
            explanation: "2⁵ = 2×2×2×2×2 = 32. 3² = 3×3 = 9. Add them: 32 + 9 = 41."
        ),
        Question(
            id: "mk-06", section: .MK, microSkill: "MK-exponents", difficulty: 2,
            stem: "Simplify: 4³ ÷ 4¹",
            choices: ["4²", "4⁴", "4³", "4⁰"], correctIndex: 0,
            explanation: "When dividing powers with the same base, subtract exponents: 4³ ÷ 4¹ = 4^(3−1) = 4² = 16."
        ),
        Question(
            id: "mk-07", section: .MK, microSkill: "MK-algebra", difficulty: 1,
            stem: "What is the value of y if y = 2 × 4 + 3?",
            choices: ["11", "14", "10", "8"], correctIndex: 0,
            explanation: "Follow order of operations (PEMDAS). Multiply first: 2 × 4 = 8. Then add: 8 + 3 = 11."
        ),
        Question(
            id: "mk-08", section: .MK, microSkill: "MK-geometry", difficulty: 4,
            stem: "A right triangle has legs of 5 cm and 12 cm. What is the hypotenuse?",
            choices: ["11 cm", "13 cm", "14 cm", "15 cm"], correctIndex: 1,
            explanation: "Use the Pythagorean theorem: a² + b² = c². 5² + 12² = 25 + 144 = 169. c = √169 = 13 cm."
        ),
    ]
}
