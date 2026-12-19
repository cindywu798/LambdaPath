import Foundation
import SwiftUI

@MainActor
final class AppStore: ObservableObject {
    @Published var profile: PlayerProfile {
        didSet { persist() }
    }

    /// Pending expression forwarded from a Lesson or Reference card into the GHCi tab.
    @Published var pendingGhciExpression: String? = nil

    private let storageKey = "LambdaPath.playerProfile.v1"

    init() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode(PlayerProfile.self, from: data) {
            self.profile = decoded
        } else {
            self.profile = PlayerProfile()
        }
        refreshStreakIfNeeded()
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(profile) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    // MARK: - Onboarding & Profile

    func completeOnboarding(name: String, level: ExperienceLevel) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        profile.learnerName = trimmed.isEmpty ? "Lambda Learner" : trimmed
        profile.experienceLevel = level
        profile.hasCompletedOnboarding = true
        touchTodayActivity(xpEarned: 10)
    }

    func resetAllProgress() {
        let keptName = profile.learnerName
        let keptLevel = profile.experienceLevel
        var fresh = PlayerProfile()
        fresh.learnerName = keptName
        fresh.experienceLevel = keptLevel
        fresh.hasCompletedOnboarding = true
        profile = fresh
    }

    // MARK: - Ranks, Mastery & Queries

    var currentRank: LearnerRank {
        LearnerRank.forXP(profile.totalXP)
    }

    var rankProgress: Double {
        let rank = currentRank
        let span = max(1, rank.nextXP - rank.minXP)
        return min(1.0, max(0.0, Double(profile.totalXP - rank.minXP) / Double(span)))
    }

    var todayXP: Int {
        profile.dailyActivity[Self.dayKey(for: Date())] ?? 0
    }

    var completedLessonCount: Int {
        profile.lessonProgress.values.filter { $0.stars > 0 }.count
    }

    var totalStars: Int {
        profile.lessonProgress.values.reduce(0) { $0 + $1.stars }
    }

    var overallAccuracyPercent: Int {
        guard profile.totalQuestionsAnswered > 0 else { return 100 }
        return Int((Double(profile.totalCorrectAnswers) / Double(profile.totalQuestionsAnswered) * 100.0).rounded())
    }

    func stars(for lessonId: String) -> Int {
        profile.lessonProgress[lessonId]?.stars ?? 0
    }

    func isLessonCompleted(_ lessonId: String) -> Bool {
        stars(for: lessonId) > 0
    }

    func nextRecommendedLesson() -> HaskellLesson {
        for lesson in CurriculumCatalog.allLessons {
            if !isLessonCompleted(lesson.id) {
                return lesson
            }
        }
        return CurriculumCatalog.allLessons.first!
    }

    func moduleCompletionRatio(_ module: HaskellModule) -> Double {
        let lessons = CurriculumCatalog.lessons(for: module)
        guard !lessons.isEmpty else { return 0 }
        let done = lessons.filter { isLessonCompleted($0.id) }.count
        return Double(done) / Double(lessons.count)
    }

    func last7DaysActivity() -> [DailyActivityPoint] {
        let cal = Calendar.current
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "en_US_POSIX")
        fmt.dateFormat = "EEE"
        let today = Date()

        return (0..<7).reversed().enumerated().map { idx, offset in
            let date = cal.date(byAdding: .day, value: -offset, to: today) ?? today
            let key = Self.dayKey(for: date)
            return DailyActivityPoint(id: idx, label: fmt.string(from: date), xp: profile.dailyActivity[key] ?? 0)
        }
    }

    // MARK: - Recording Activity

    func recordLessonCompletion(
        lesson: HaskellLesson,
        correctCount: Int,
        totalCount: Int,
        missedExercises: [HaskellExercise]
    ) {
        let accuracy = totalCount > 0 ? Double(correctCount) / Double(totalCount) : 1.0
        let earnedStars: Int
        if accuracy >= 0.99 {
            earnedStars = 3
        } else if accuracy >= 0.70 {
            earnedStars = 2
        } else if accuracy >= 0.45 {
            earnedStars = 1
        } else {
            earnedStars = 0
        }

        let xpEarned = max(15, Int((Double(lesson.xpReward) * max(0.35, accuracy)).rounded()))
        profile.totalQuestionsAnswered += totalCount
        profile.totalCorrectAnswers += correctCount
        touchTodayActivity(xpEarned: xpEarned)

        if earnedStars > 0 {
            var existing = profile.lessonProgress[lesson.id] ?? LessonProgress(stars: 0, bestAccuracy: 0, completedCount: 0)
            existing.stars = max(existing.stars, earnedStars)
            existing.bestAccuracy = max(existing.bestAccuracy, accuracy)
            existing.completedCount += 1
            profile.lessonProgress[lesson.id] = existing
        }

        for ex in missedExercises {
            recordMistake(ex)
        }
        evaluateBadges(earnedThreeStarsNow: earnedStars == 3)
    }

    func recordSprintCompletion(score: Int, totalAnswered: Int, missedExercises: [HaskellExercise]) {
        profile.totalQuestionsAnswered += totalAnswered
        profile.totalCorrectAnswers += score
        profile.bestSprintScore = max(profile.bestSprintScore, score)
        let xpEarned = score * 10
        touchTodayActivity(xpEarned: xpEarned)
        for ex in missedExercises {
            recordMistake(ex)
        }
        evaluateBadges(earnedThreeStarsNow: false)
    }

    func recordDrillCompletion(correctCount: Int, totalCount: Int, clearedMistakeIds: [String], missedExercises: [HaskellExercise]) {
        profile.totalQuestionsAnswered += totalCount
        profile.totalCorrectAnswers += correctCount
        let xpEarned = correctCount * 12
        touchTodayActivity(xpEarned: xpEarned)

        if !clearedMistakeIds.isEmpty {
            let clearedSet = Set(clearedMistakeIds)
            profile.mistakes.removeAll { clearedSet.contains($0.exerciseId) }
        }
        for ex in missedExercises {
            recordMistake(ex)
        }
        evaluateBadges(earnedThreeStarsNow: false)
    }

    func recordGhciEvaluation(solvedChallengeId: String? = nil) {
        profile.ghciRunCount += 1
        if let cid = solvedChallengeId, !profile.solvedChallenges.contains(cid) {
            profile.solvedChallenges.append(cid)
            touchTodayActivity(xpEarned: 35)
        }
        evaluateBadges(earnedThreeStarsNow: false)
    }

    private func recordMistake(_ exercise: HaskellExercise) {
        if let idx = profile.mistakes.firstIndex(where: { $0.exerciseId == exercise.id }) {
            profile.mistakes[idx].wrongCount += 1
            profile.mistakes[idx].lastMissedAt = Date()
        } else {
            profile.mistakes.append(
                MistakeRecord(
                    exerciseId: exercise.id,
                    lessonId: exercise.lessonId,
                    module: exercise.module,
                    wrongCount: 1,
                    lastMissedAt: Date()
                )
            )
        }
    }

    private func touchTodayActivity(xpEarned: Int) {
        let todayKey = Self.dayKey(for: Date())
        if profile.lastActiveDayKey != todayKey {
            if let lastDate = Self.parseDayKey(profile.lastActiveDayKey) {
                let days = Calendar.current.dateComponents([.day], from: lastDate, to: Date()).day ?? 0
                if days == 1 {
                    profile.streakDays += 1
                } else if days > 1 {
                    profile.streakDays = 1
                }
            } else {
                profile.streakDays = max(1, profile.streakDays)
            }
            profile.lastActiveDayKey = todayKey
        }
        profile.totalXP += xpEarned
        profile.dailyActivity[todayKey, default: 0] += xpEarned
    }

    private func refreshStreakIfNeeded() {
        guard !profile.lastActiveDayKey.isEmpty,
              let lastDate = Self.parseDayKey(profile.lastActiveDayKey) else { return }
        let days = Calendar.current.dateComponents([.day], from: lastDate, to: Date()).day ?? 0
        if days > 1 {
            profile.streakDays = 0
        }
    }

    private func evaluateBadges(earnedThreeStarsNow: Bool) {
        var badges = Set(profile.unlockedBadges)

        if completedLessonCount >= 1 { badges.insert("first_lesson") }
        if earnedThreeStarsNow { badges.insert("pure_perfect") }
        if moduleCompletionRatio(.foundations) >= 1.0 { badges.insert("mod_foundations") }
        if moduleCompletionRatio(.lists) >= 1.0 { badges.insert("mod_lists") }
        if moduleCompletionRatio(.recursion) >= 1.0 { badges.insert("mod_recursion") }
        if moduleCompletionRatio(.higherOrder) >= 1.0 { badges.insert("mod_hof") }
        if moduleCompletionRatio(.types) >= 1.0 { badges.insert("mod_types") }
        if moduleCompletionRatio(.monads) >= 1.0 { badges.insert("mod_monads") }
        if profile.ghciRunCount >= 10 { badges.insert("ghci_tinkerer") }
        if profile.solvedChallenges.count >= 3 { badges.insert("challenge_solver") }
        if profile.bestSprintScore >= 8 { badges.insert("type_sprinter") }
        if profile.streakDays >= 3 { badges.insert("streak_3") }

        profile.unlockedBadges = Array(badges).sorted()
    }

    private static func dayKey(for date: Date) -> String {
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "en_US_POSIX")
        fmt.dateFormat = "yyyy-MM-dd"
        return fmt.string(from: date)
    }

    private static func parseDayKey(_ key: String) -> Date? {
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "en_US_POSIX")
        fmt.dateFormat = "yyyy-MM-dd"
        return fmt.date(from: key)
    }
}
