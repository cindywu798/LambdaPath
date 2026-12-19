import Combine
import Foundation
import SwiftUI

struct CodeBuilderChip: Identifiable, Hashable {
    let id: Int
    let text: String
}

@MainActor
final class QuizSessionViewModel: ObservableObject {
    let mode: QuizSessionMode
    private unowned let store: AppStore

    @Published private(set) var exercises: [HaskellExercise] = []
    @Published private(set) var currentIndex: Int = 0
    @Published var selectedOption: String? = nil
    @Published var availableChips: [CodeBuilderChip] = []
    @Published var placedChips: [CodeBuilderChip] = []
    @Published var showHint: Bool = false

    @Published private(set) var hasSubmittedCurrent: Bool = false
    @Published private(set) var isCurrentCorrect: Bool = false
    @Published private(set) var correctCount: Int = 0
    @Published private(set) var answeredCount: Int = 0
    @Published private(set) var combo: Int = 0
    @Published private(set) var maxCombo: Int = 0
    @Published private(set) var isFinished: Bool = false

    // 60-second sprint timer
    @Published private(set) var remainingSeconds: Int = 60
    private var timerCancellable: AnyCancellable?

    private var missedExercises: [HaskellExercise] = []
    private var clearedMistakeIds: [String] = []
    private var hasRecordedOutcome = false

    var currentExercise: HaskellExercise? {
        guard currentIndex < exercises.count else { return nil }
        return exercises[currentIndex]
    }

    var isTimedSprint: Bool {
        if case .typeSprint = mode { return true }
        return false
    }

    var progressFraction: Double {
        if isTimedSprint {
            return Double(remainingSeconds) / 60.0
        }
        guard !exercises.isEmpty else { return 0 }
        let completed = hasSubmittedCurrent ? currentIndex + 1 : currentIndex
        return Double(completed) / Double(exercises.count)
    }

    var canSubmit: Bool {
        guard let ex = currentExercise, !hasSubmittedCurrent else { return false }
        if ex.kind == .codeBuilder {
            return !placedChips.isEmpty
        }
        return selectedOption != nil
    }

    var assembledCodeString: String {
        placedChips.map { $0.text }.joined(separator: " ")
    }

    init(mode: QuizSessionMode, store: AppStore) {
        self.mode = mode
        self.store = store
        loadExercises()
        prepareCurrentQuestion()

        if isTimedSprint {
            startSprintTimer()
        }
    }

    private func loadExercises() {
        switch mode {
        case .lesson(let lesson):
            exercises = lesson.exercises
        case .typeSprint:
            let pool = CurriculumCatalog.allExercises.filter { $0.kind != .codeBuilder }
            exercises = Array(pool.shuffled().prefix(25))
        case .mistakeClinic:
            let mistakeIds = Set(store.profile.mistakes.map { $0.exerciseId })
            let matched = CurriculumCatalog.allExercises.filter { mistakeIds.contains($0.id) }
            exercises = matched.isEmpty ? Array(CurriculumCatalog.allExercises.shuffled().prefix(6)) : matched.shuffled()
        case .topicDrill(let module):
            let modPool = CurriculumCatalog.allExercises.filter { $0.module == module }
            exercises = Array(modPool.shuffled().prefix(6))
        }
    }

    private func startSprintTimer() {
        remainingSeconds = 60
        timerCancellable = Timer.publish(every: 1.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self, !self.isFinished else { return }
                if self.remainingSeconds > 1 {
                    self.remainingSeconds -= 1
                } else {
                    self.remainingSeconds = 0
                    self.finishSession()
                }
            }
    }

    private func prepareCurrentQuestion() {
        selectedOption = nil
        showHint = false
        hasSubmittedCurrent = false
        isCurrentCorrect = false
        placedChips = []

        if let ex = currentExercise, ex.kind == .codeBuilder {
            availableChips = ex.tokens.enumerated().map { idx, text in
                CodeBuilderChip(id: idx, text: text)
            }.shuffled()
        } else {
            availableChips = []
        }
    }

    func selectOption(_ option: String) {
        guard !hasSubmittedCurrent else { return }
        SoundManager.shared.playTap()
        HapticsManager.shared.tap()
        selectedOption = option

        if isTimedSprint {
            submitAnswer()
        }
    }

    func placeChip(_ chip: CodeBuilderChip) {
        guard !hasSubmittedCurrent else { return }
        guard let idx = availableChips.firstIndex(of: chip) else { return }
        SoundManager.shared.playTap()
        HapticsManager.shared.tap()
        availableChips.remove(at: idx)
        placedChips.append(chip)
    }

    func removePlacedChip(_ chip: CodeBuilderChip) {
        guard !hasSubmittedCurrent else { return }
        guard let idx = placedChips.firstIndex(of: chip) else { return }
        SoundManager.shared.playTap()
        HapticsManager.shared.tap()
        placedChips.remove(at: idx)
        availableChips.append(chip)
    }

    func clearPlacedChips() {
        guard !hasSubmittedCurrent, !placedChips.isEmpty else { return }
        SoundManager.shared.playTap()
        availableChips.append(contentsOf: placedChips)
        placedChips.removeAll()
    }

    func submitAnswer() {
        guard let ex = currentExercise, !hasSubmittedCurrent else { return }

        let userAnswer: String
        if ex.kind == .codeBuilder {
            userAnswer = Self.normalizeWhitespace(assembledCodeString)
        } else {
            guard let chosen = selectedOption else { return }
            userAnswer = Self.normalizeWhitespace(chosen)
        }

        let expected = Self.normalizeWhitespace(ex.correctAnswer)
        let correct = (userAnswer == expected)

        hasSubmittedCurrent = true
        isCurrentCorrect = correct
        answeredCount += 1

        if correct {
            correctCount += 1
            combo += 1
            maxCombo = max(maxCombo, combo)
            clearedMistakeIds.append(ex.id)
            SoundManager.shared.playCorrect(combo: combo)
            HapticsManager.shared.success()
        } else {
            combo = 0
            missedExercises.append(ex)
            SoundManager.shared.playWrong()
            HapticsManager.shared.error()
        }

        if isTimedSprint {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { [weak self] in
                guard let self = self, !self.isFinished else { return }
                self.advanceOrFinish()
            }
        }
    }

    func advanceOrFinish() {
        if currentIndex + 1 < exercises.count {
            currentIndex += 1
            prepareCurrentQuestion()
        } else {
            finishSession()
        }
    }

    func finishSession() {
        timerCancellable?.cancel()
        isFinished = true
        guard !hasRecordedOutcome else { return }
        hasRecordedOutcome = true

        SoundManager.shared.playVictory()
        HapticsManager.shared.success()

        switch mode {
        case .lesson(let lesson):
            store.recordLessonCompletion(
                lesson: lesson,
                correctCount: correctCount,
                totalCount: exercises.count,
                missedExercises: missedExercises
            )
        case .typeSprint:
            store.recordSprintCompletion(
                score: correctCount,
                totalAnswered: answeredCount,
                missedExercises: missedExercises
            )
        case .mistakeClinic, .topicDrill:
            store.recordDrillCompletion(
                correctCount: correctCount,
                totalCount: max(1, answeredCount),
                clearedMistakeIds: clearedMistakeIds,
                missedExercises: missedExercises
            )
        }
    }

    var earnedStarsForSummary: Int {
        let denom = max(1, exercises.count)
        let acc = Double(correctCount) / Double(denom)
        if acc >= 0.99 { return 3 }
        if acc >= 0.70 { return 2 }
        if acc >= 0.45 { return 1 }
        return 0
    }

    private static func normalizeWhitespace(_ text: String) -> String {
        text.components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
}
