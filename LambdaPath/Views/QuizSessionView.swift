import SwiftUI

struct QuizSessionView: View {
    let mode: QuizSessionMode
    let onOpenInGhci: (String) -> Void

    @StateObject private var vm: QuizSessionViewModel
    @Environment(\.dismiss) private var dismiss

    private var accent: Color { Color(hex: mode.accentHex) }

    init(mode: QuizSessionMode, store: AppStore, onOpenInGhci: @escaping (String) -> Void) {
        self.mode = mode
        self.onOpenInGhci = onOpenInGhci
        _vm = StateObject(wrappedValue: QuizSessionViewModel(mode: mode, store: store))
    }

    var body: some View {
        ZStack {
            AppTheme.canvas.ignoresSafeArea()

            if vm.isFinished {
                summaryView
            } else if let exercise = vm.currentExercise {
                VStack(spacing: 0) {
                    topBar
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 16) {
                            exerciseHeader(exercise)

                            if let snippet = exercise.codeSnippet {
                                HaskellCodeView(
                                    code: snippet,
                                    title: "Challenge.hs"
                                )
                            }

                            if exercise.kind == .codeBuilder {
                                codeBuilderSection
                            } else {
                                optionsSection(exercise)
                            }

                            hintToggleSection(exercise)

                            if vm.hasSubmittedCurrent && !vm.isTimedSprint {
                                feedbackBanner(exercise)
                            }
                        }
                        .padding(.horizontal, 18)
                        .padding(.top, 12)
                        .padding(.bottom, 28)
                        .frame(maxWidth: 620)
                        .frame(maxWidth: .infinity)
                    }

                    if !vm.isTimedSprint {
                        bottomActionBar
                    }
                }
            }
        }
    }

    // MARK: - Top Progress & Timer Bar

    private var topBar: some View {
        HStack(spacing: 12) {
            Button {
                SoundManager.shared.playTap()
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(AppTheme.textSecondary)
                    .frame(width: 34, height: 34)
                    .background(Color.white)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(AppTheme.border, lineWidth: 1.2))
            }
            .buttonStyle(.plain)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(AppTheme.border)
                        .frame(height: 10)
                    Capsule()
                        .fill(vm.isTimedSprint && vm.remainingSeconds <= 10 ? AppTheme.coral : accent)
                        .frame(width: max(10, geo.size.width * vm.progressFraction), height: 10)
                        .animation(.easeInOut(duration: 0.25), value: vm.progressFraction)
                }
            }
            .frame(height: 10)

            if vm.isTimedSprint {
                HStack(spacing: 4) {
                    Image(systemName: "timer")
                        .font(.system(size: 12, weight: .bold))
                    Text("\(vm.remainingSeconds)s")
                        .font(.system(size: 13, weight: .heavy, design: .monospaced))
                }
                .foregroundColor(vm.remainingSeconds <= 10 ? AppTheme.coral : AppTheme.amberDeep)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.white)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(AppTheme.border, lineWidth: 1.2))
            } else {
                Text("\(min(vm.currentIndex + 1, vm.exercises.count))/\(vm.exercises.count)")
                    .font(.system(size: 13, weight: .heavy, design: .monospaced))
                    .foregroundColor(AppTheme.textSecondary)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .background(AppTheme.canvas)
    }

    // MARK: - Exercise Prompt

    private func exerciseHeader(_ exercise: HaskellExercise) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Label(exercise.kind.badgeLabel, systemImage: exercise.kind.badgeSymbol)
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .foregroundColor(accent)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(accent.opacity(0.13))
                    .clipShape(Capsule())

                if vm.combo >= 2 {
                    Label("\(vm.combo)x Streak", systemImage: "flame.fill")
                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                        .foregroundColor(AppTheme.coral)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(AppTheme.coral.opacity(0.12))
                        .clipShape(Capsule())
                }
                Spacer()
            }

            Text(exercise.prompt)
                .font(.system(size: 19, weight: .bold, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - Multiple Choice / Type Signature / Debug Options

    private func optionsSection(_ exercise: HaskellExercise) -> some View {
        VStack(spacing: 10) {
            ForEach(exercise.options, id: \.self) { option in
                optionRow(option, exercise: exercise)
            }
        }
    }

    private func optionRow(_ option: String, exercise: HaskellExercise) -> some View {
        let isSelected = vm.selectedOption == option
        let isCorrectOpt = option == exercise.correctAnswer

        let borderColor: Color = {
            if vm.hasSubmittedCurrent {
                if isCorrectOpt { return AppTheme.mint }
                if isSelected && !isCorrectOpt { return AppTheme.coral }
                return AppTheme.border
            }
            return isSelected ? accent : AppTheme.border
        }()

        let bgColor: Color = {
            if vm.hasSubmittedCurrent {
                if isCorrectOpt { return AppTheme.mint.opacity(0.12) }
                if isSelected && !isCorrectOpt { return AppTheme.coral.opacity(0.10) }
                return Color.white
            }
            return isSelected ? accent.opacity(0.09) : Color.white
        }()

        let useMono = exercise.kind == .typeMatcher || option.contains("->") || option.contains("[") || option.contains("Just")

        return Button {
            vm.selectOption(option)
        } label: {
            HStack(spacing: 12) {
                Text(option)
                    .font(useMono
                        ? .system(size: 14.5, weight: .semibold, design: .monospaced)
                        : .system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(AppTheme.textPrimary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 8)

                if vm.hasSubmittedCurrent && isCorrectOpt {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(AppTheme.mint)
                } else if vm.hasSubmittedCurrent && isSelected && !isCorrectOpt {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(AppTheme.coral)
                } else {
                    Circle()
                        .stroke(isSelected ? accent : AppTheme.border, lineWidth: 2)
                        .background(Circle().fill(isSelected ? accent : Color.clear).padding(4))
                        .frame(width: 20, height: 20)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(bgColor)
            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .stroke(borderColor, lineWidth: (isSelected || (vm.hasSubmittedCurrent && isCorrectOpt)) ? 2 : 1.2)
            )
        }
        .buttonStyle(.plain)
        .disabled(vm.hasSubmittedCurrent)
    }

    // MARK: - Interactive Code Token Builder

    private var codeBuilderSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("YOUR HASKELL EXPRESSION")
                        .font(.system(size: 11, weight: .heavy, design: .monospaced))
                        .foregroundColor(AppTheme.synComment)
                    Spacer()
                    if !vm.placedChips.isEmpty && !vm.hasSubmittedCurrent {
                        Button("Clear") {
                            vm.clearPlacedChips()
                        }
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.synOperator)
                    }
                }

                if vm.placedChips.isEmpty {
                    Text("Tap tokens below in order to assemble the expression...")
                        .font(.system(size: 13.5, weight: .medium, design: .monospaced))
                        .foregroundColor(AppTheme.synComment)
                        .padding(.vertical, 12)
                } else {
                    FlowChipLayout(spacing: 8, lineSpacing: 8) {
                        ForEach(vm.placedChips) { chip in
                            Button {
                                vm.removePlacedChip(chip)
                            } label: {
                                Text(chip.text)
                                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 11)
                                    .padding(.vertical, 7)
                                    .background(accent)
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            }
                            .buttonStyle(.plain)
                            .disabled(vm.hasSubmittedCurrent)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 84, alignment: .topLeading)
            .background(AppTheme.codeBg)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(
                        vm.hasSubmittedCurrent
                            ? (vm.isCurrentCorrect ? AppTheme.mint : AppTheme.coral)
                            : AppTheme.codeBorder,
                        lineWidth: 1.6
                    )
            )

            Text("TOKEN BANK (TAP TO PLACE)")
                .font(.system(size: 11, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.textSecondary)

            FlowChipLayout(spacing: 9, lineSpacing: 9) {
                ForEach(vm.availableChips) { chip in
                    Button {
                        vm.placeChip(chip)
                    } label: {
                        Text(chip.text)
                            .font(.system(size: 14, weight: .bold, design: .monospaced))
                            .foregroundColor(AppTheme.textPrimary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 9)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 11, style: .continuous)
                                    .stroke(AppTheme.border, lineWidth: 1.4)
                            )
                            .shadow(color: Color.black.opacity(0.04), radius: 2, x: 0, y: 2)
                    }
                    .buttonStyle(.plain)
                    .disabled(vm.hasSubmittedCurrent)
                }
            }
        }
    }

    // MARK: - Hint & Feedback

    private func hintToggleSection(_ exercise: HaskellExercise) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if !vm.hasSubmittedCurrent && !vm.isTimedSprint {
                Button {
                    SoundManager.shared.playTap()
                    withAnimation(.easeInOut(duration: 0.2)) {
                        vm.showHint.toggle()
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: vm.showHint ? "lightbulb.fill" : "lightbulb")
                        Text(vm.showHint ? "Hide Hint" : "Need a Hint?")
                    }
                    .font(.system(size: 13.5, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.amberDeep)
                }
                .buttonStyle(.plain)

                if vm.showHint {
                    Text(exercise.hint)
                        .font(.system(size: 13.5, weight: .medium, design: .rounded))
                        .foregroundColor(AppTheme.textPrimary)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(AppTheme.amber.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                }
            }
        }
    }

    private func feedbackBanner(_ exercise: HaskellExercise) -> some View {
        let ok = vm.isCurrentCorrect
        let tint = ok ? AppTheme.mint : AppTheme.coral

        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: ok ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(tint)
                Text(ok ? "Pure Perfection!" : "Not Quite — Let's Inspect")
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .foregroundColor(ok ? AppTheme.mintDeep : AppTheme.coralDeep)
                Spacer()
            }

            if !ok {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Expected Answer:")
                        .font(.system(size: 11.5, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.textSecondary)
                    Text(exercise.correctAnswer)
                        .font(.system(size: 13.5, weight: .bold, design: .monospaced))
                        .foregroundColor(AppTheme.textPrimary)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }

            Text(exercise.explanation)
                .font(.system(size: 13.5, weight: .medium, design: .rounded))
                .foregroundColor(AppTheme.textPrimary.opacity(0.9))
                .lineSpacing(2)

            if let trySnippet = exercise.ghciTrySnippet {
                Button {
                    onOpenInGhci(trySnippet)
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "terminal.fill")
                        Text("Experiment in Mini-GHCi")
                    }
                    .font(.system(size: 12.5, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.violet)
                }
                .buttonStyle(.plain)
                .padding(.top, 2)
            }
        }
        .padding(14)
        .background(tint.opacity(0.11))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(tint.opacity(0.45), lineWidth: 1.4)
        )
    }

    // MARK: - Bottom CTA

    private var bottomActionBar: some View {
        VStack(spacing: 0) {
            Divider()
            HStack {
                if !vm.hasSubmittedCurrent {
                    Button {
                        vm.submitAnswer()
                    } label: {
                        Text("Check Answer")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(TactileButtonStyle(
                        fill: vm.canSubmit ? accent : AppTheme.border,
                        shadow: vm.canSubmit ? accent.opacity(0.75) : AppTheme.border,
                        foreground: vm.canSubmit ? .white : AppTheme.textSecondary
                    ))
                    .disabled(!vm.canSubmit)
                } else {
                    Button {
                        SoundManager.shared.playTap()
                        vm.advanceOrFinish()
                    } label: {
                        HStack(spacing: 6) {
                            Text(vm.currentIndex + 1 < vm.exercises.count ? "Continue" : "Finish Session")
                            Image(systemName: "arrow.right")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(TactileButtonStyle(
                        fill: vm.isCurrentCorrect ? AppTheme.mint : accent,
                        shadow: vm.isCurrentCorrect ? AppTheme.mintDeep : accent.opacity(0.75)
                    ))
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)
            .padding(.bottom, 16)
            .frame(maxWidth: 620)
            .frame(maxWidth: .infinity)
            .background(Color.white)
        }
    }

    // MARK: - Completion Summary

    private var summaryView: some View {
        let accuracy = vm.answeredCount > 0 ? Int((Double(vm.correctCount) / Double(vm.answeredCount) * 100).rounded()) : 100

        return ScrollView(showsIndicators: false) {
            VStack(spacing: 22) {
                LambdaMascotView(mood: .celebrating, size: 108)
                    .padding(.top, 36)

                VStack(spacing: 6) {
                    Text(vm.isTimedSprint ? "Time's Up!" : "Session Complete!")
                        .font(.system(size: 30, weight: .heavy, design: .rounded))
                        .foregroundColor(AppTheme.textPrimary)
                    Text(mode.title)
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(AppTheme.textSecondary)
                }

                if !vm.isTimedSprint {
                    HStack(spacing: 12) {
                        ForEach(1...3, id: \.self) { star in
                            let lit = star <= vm.earnedStarsForSummary
                            Image(systemName: lit ? "star.fill" : "star")
                                .font(.system(size: 36, weight: .bold))
                                .foregroundColor(lit ? AppTheme.amber : AppTheme.border)
                        }
                    }
                }

                HStack(spacing: 12) {
                    summaryMetric(title: "Correct", value: "\(vm.correctCount)/\(max(1, vm.answeredCount))", color: AppTheme.mint)
                    summaryMetric(title: "Accuracy", value: "\(accuracy)%", color: AppTheme.violet)
                    summaryMetric(title: "Best Streak", value: "\(vm.maxCombo)x", color: AppTheme.amberDeep)
                }

                Button {
                    SoundManager.shared.playTap()
                    dismiss()
                } label: {
                    Text("Back to LambdaPath")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(TactileButtonStyle(fill: accent, shadow: accent.opacity(0.75)))
                .padding(.top, 8)
            }
            .padding(.horizontal, 24)
            .frame(maxWidth: 500)
            .frame(maxWidth: .infinity)
        }
    }

    private func summaryMetric(title: String, value: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 22, weight: .heavy, design: .rounded))
                .foregroundColor(color)
            Text(title)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundColor(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .atelierCard(cornerRadius: 16, padding: 0)
    }
}
