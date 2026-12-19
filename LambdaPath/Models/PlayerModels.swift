import Foundation

enum ExperienceLevel: String, CaseIterable, Identifiable, Codable, Hashable {
    case beginner
    case imperativeDev
    case refresher

    var id: String { rawValue }

    var title: String {
        switch self {
        case .beginner: return "New to Functional Programming"
        case .imperativeDev: return "Python / JS / Swift Developer"
        case .refresher: return "CS Student / FP Refresher"
        }
    }

    var subtitle: String {
        switch self {
        case .beginner: return "Start gently with pure expressions, types, and visual diagrams."
        case .imperativeDev: return "Bridge imperative habits into immutability, map/filter, and ADTs."
        case .refresher: return "Sharpen polymorphism, typeclasses, Applicatives, and Monads."
        }
    }

    var symbolName: String {
        switch self {
        case .beginner: return "leaf.fill"
        case .imperativeDev: return "chevron.left.forwardslash.chevron.right"
        case .refresher: return "brain.head.profile"
        }
    }
}

struct LearnerRank: Hashable {
    let level: Int
    let title: String
    let minXP: Int
    let nextXP: Int
    let symbolName: String

    static let all: [LearnerRank] = [
        LearnerRank(level: 1, title: "Lambda Novice", minXP: 0, nextXP: 150, symbolName: "sparkle"),
        LearnerRank(level: 2, title: "Expression Crafter", minXP: 150, nextXP: 380, symbolName: "function"),
        LearnerRank(level: 3, title: "List Alchemist", minXP: 380, nextXP: 700, symbolName: "list.bullet.indent"),
        LearnerRank(level: 4, title: "Recursion Sage", minXP: 700, nextXP: 1150, symbolName: "arrow.triangle.2.circlepath"),
        LearnerRank(level: 5, title: "Type Architect", minXP: 1150, nextXP: 1700, symbolName: "cube.transparent.fill"),
        LearnerRank(level: 6, title: "Functor Guide", minXP: 1700, nextXP: 2400, symbolName: "sparkles"),
        LearnerRank(level: 7, title: "Monad Master", minXP: 2400, nextXP: 3500, symbolName: "crown.fill")
    ]

    static func forXP(_ xp: Int) -> LearnerRank {
        var current = all[0]
        for rank in all where xp >= rank.minXP {
            current = rank
        }
        return current
    }
}

struct LessonProgress: Codable, Hashable {
    var stars: Int
    var bestAccuracy: Double
    var completedCount: Int
}

struct DailyActivityPoint: Identifiable, Hashable {
    let id: Int
    let label: String
    let xp: Int
}

struct MistakeRecord: Identifiable, Codable, Hashable {
    var id: String { exerciseId }
    let exerciseId: String
    let lessonId: String
    let module: HaskellModule
    var wrongCount: Int
    var lastMissedAt: Date
}

struct AchievementBadge: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let symbolName: String
    let accentHex: UInt

    static let catalog: [AchievementBadge] = [
        AchievementBadge(id: "first_lesson", title: "Hello Lambda", subtitle: "Complete your first Haskell lesson", symbolName: "hand.wave.fill", accentHex: 0x6C5CE7),
        AchievementBadge(id: "pure_perfect", title: "Referentially Transparent", subtitle: "Earn 3 stars on any lesson with 100% accuracy", symbolName: "star.fill", accentHex: 0xF59E0B),
        AchievementBadge(id: "mod_foundations", title: "Pure Foundation", subtitle: "Finish all Pure Foundations lessons", symbolName: "function", accentHex: 0x6C5CE7),
        AchievementBadge(id: "mod_lists", title: "Cons Cell Artisan", subtitle: "Finish all Lists & Laziness lessons", symbolName: "list.bullet.rectangle.portrait.fill", accentHex: 0x0EA5E9),
        AchievementBadge(id: "mod_recursion", title: "Base Case Hero", subtitle: "Finish all Pattern Matching lessons", symbolName: "arrow.triangle.2.circlepath", accentHex: 0x10B981),
        AchievementBadge(id: "mod_hof", title: "Curried Pipeline", subtitle: "Finish all Higher-Order FP lessons", symbolName: "sparkles.rectangle.stack.fill", accentHex: 0xF59E0B),
        AchievementBadge(id: "mod_types", title: "Type Whisperer", subtitle: "Finish all Types & Classes lessons", symbolName: "cube.transparent.fill", accentHex: 0xEC4899),
        AchievementBadge(id: "mod_monads", title: "Monad Ascendant", subtitle: "Finish all Functors & Monads lessons", symbolName: "wand.and.stars", accentHex: 0x4F46E5),
        AchievementBadge(id: "ghci_tinkerer", title: "GHCi Explorer", subtitle: "Evaluate 10 expressions in Mini-GHCi", symbolName: "terminal.fill", accentHex: 0x0EA5E9),
        AchievementBadge(id: "challenge_solver", title: "Lambda Solver", subtitle: "Solve 3 guided GHCi coding challenges", symbolName: "checkmark.seal.fill", accentHex: 0x10B981),
        AchievementBadge(id: "type_sprinter", title: "Type Sprinter", subtitle: "Score 8+ in a 60s Type & Eval Sprint", symbolName: "bolt.fill", accentHex: 0xF59E0B),
        AchievementBadge(id: "streak_3", title: "Pure Habit", subtitle: "Maintain a 3-day Haskell study streak", symbolName: "flame.fill", accentHex: 0xEF4444)
    ]
}

struct PlayerProfile: Codable {
    var learnerName: String = "Lambda Learner"
    var experienceLevel: ExperienceLevel = .beginner
    var hasCompletedOnboarding: Bool = false
    var totalXP: Int = 0
    var streakDays: Int = 1
    var lastActiveDayKey: String = ""
    var dailyGoalXP: Int = 60
    var dailyActivity: [String: Int] = [:]
    var lessonProgress: [String: LessonProgress] = [:]
    var mistakes: [MistakeRecord] = []
    var bestSprintScore: Int = 0
    var solvedChallenges: [String] = []
    var ghciRunCount: Int = 0
    var unlockedBadges: [String] = []
    var totalQuestionsAnswered: Int = 0
    var totalCorrectAnswers: Int = 0
}
