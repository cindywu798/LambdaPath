import SwiftUI

private struct GhciLogEntry: Identifiable {
    let id = UUID()
    let input: String
    let result: HaskellEvalOutput
}

private enum PlaygroundSubMode: String, CaseIterable {
    case repl = "Mini-GHCi"
    case challenges = "Challenges"
}

struct PlaygroundTabView: View {
    @EnvironmentObject private var store: AppStore

    @State private var subMode: PlaygroundSubMode = .repl
    @State private var evaluator = HaskellEvaluator()
    @State private var inputCode: String = "map (*2) $ filter even [1..10]"
    @State private var history: [GhciLogEntry] = [
        GhciLogEntry(
            input: "map (*2) $ filter even [1..6]",
            result: HaskellEvalOutput(output: "[4,8,12]", typeAnnotation: "[Int]", isError: false)
        )
    ]

    // Challenge workspace state
    @State private var selectedChallenge: PlaygroundChallenge = CurriculumCatalog.playgroundChallenges[0]
    @State private var challengeCode: String = CurriculumCatalog.playgroundChallenges[0].starterCode
    @State private var challengeOutput: HaskellEvalOutput? = nil
    @State private var challengePassed: Bool = false
    @State private var showChallengeHint: Bool = false

    private let quickTokens: [String] = [
        "->", "<-", "::", "\\", "++", ":", "$", ".", "<$>", "<*>", ">>=", "[1..10]", ":t "
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.canvas.ignoresSafeArea()

                VStack(spacing: 12) {
                    Picker("Mode", selection: $subMode) {
                        ForEach(PlaygroundSubMode.allCases, id: \.self) { m in
                            Text(m.rawValue).tag(m)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 16)
                    .padding(.top, 6)

                    if subMode == .repl {
                        replWorkspace
                    } else {
                        challengesWorkspace
                    }
                }
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
            }
            .navigationTitle("GHCi Sandbox")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if subMode == .repl {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Clear") {
                            SoundManager.shared.playTap()
                            history.removeAll()
                            evaluator.resetBindings()
                        }
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.violet)
                    }
                }
            }
            .onAppear {
                consumePendingExpression()
            }
            .onChange(of: store.pendingGhciExpression) { _ in
                consumePendingExpression()
            }
        }
    }

    private func consumePendingExpression() {
        guard let pending = store.pendingGhciExpression, !pending.isEmpty else { return }
        store.pendingGhciExpression = nil
        subMode = .repl
        inputCode = pending
        runReplInput()
    }

    // MARK: - Interactive Mini-GHCi REPL

    private var replWorkspace: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) {
                terminalHistoryBox
                replInputCard
                quickTokenStrip
                examplesSection
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 28)
        }
    }

    private var terminalHistoryBox: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                HStack(spacing: 5) {
                    Circle().fill(Color(hex: 0xFF5F56)).frame(width: 8, height: 8)
                    Circle().fill(Color(hex: 0xFFBD2E)).frame(width: 8, height: 8)
                    Circle().fill(Color(hex: 0x27C93F)).frame(width: 8, height: 8)
                }
                Text("Mini-GHCi 9.8 · Pure Swift Evaluator")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundColor(AppTheme.synComment)
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(AppTheme.codeHeaderBg)

            if history.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("GHCi ready. Try typing a Haskell expression, a `let` binding, or `:t map`.")
                        .font(.system(size: 12.5, weight: .medium, design: .monospaced))
                        .foregroundColor(AppTheme.synComment)
                }
                .padding(14)
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(Array(history.suffix(12))) { entry in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(alignment: .top, spacing: 6) {
                                Text("λ>")
                                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                                    .foregroundColor(AppTheme.synKeyword)
                                Text(HaskellSyntaxHighlighter.highlight(entry.input))
                                    .font(.system(size: 13, weight: .medium, design: .monospaced))
                                    .fixedSize(horizontal: false, vertical: true)
                            }

                            HStack(alignment: .top, spacing: 8) {
                                Text(entry.result.output)
                                    .font(.system(size: 13, weight: .semibold, design: .monospaced))
                                    .foregroundColor(entry.result.isError ? Color(hex: 0xFCA5A5) : AppTheme.synString)
                                    .fixedSize(horizontal: false, vertical: true)
                                Spacer(minLength: 4)
                                if let ty = entry.result.typeAnnotation, !entry.result.isError {
                                    Text(":: \(ty)")
                                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                                        .foregroundColor(AppTheme.synType)
                                        .padding(.horizontal, 7)
                                        .padding(.vertical, 2)
                                        .background(AppTheme.synType.opacity(0.14))
                                        .clipShape(Capsule())
                                }
                            }
                            .padding(.leading, 22)
                        }
                    }
                }
                .padding(14)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.codeBg)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(AppTheme.codeBorder, lineWidth: 1.2)
        )
    }

    private var replInputCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Text("λ>")
                    .font(.system(size: 15, weight: .heavy, design: .monospaced))
                    .foregroundColor(AppTheme.violet)

                TextField("Type Haskell expression or :t map", text: $inputCode)
                    .font(.system(size: 14.5, weight: .semibold, design: .monospaced))
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
                    .submitLabel(.go)
                    .onSubmit { runReplInput() }

                if !inputCode.isEmpty {
                    Button {
                        inputCode = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(AppTheme.textSecondary.opacity(0.6))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 11)
            .background(AppTheme.canvas)
            .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .stroke(AppTheme.border, lineWidth: 1.2)
            )

            Button {
                runReplInput()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "play.fill")
                    Text("Evaluate Expression")
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(TactileButtonStyle(fill: AppTheme.violet, shadow: AppTheme.violetDeep))
        }
        .atelierCard(cornerRadius: 20, padding: 14)
    }

    private var quickTokenStrip: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("QUICK HASKELL SYMBOLS")
                .font(.system(size: 11, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.textSecondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 7) {
                    ForEach(quickTokens, id: \.self) { tok in
                        Button {
                            SoundManager.shared.playTap()
                            insertToken(tok, into: &inputCode)
                        } label: {
                            Text(tok)
                                .font(.system(size: 13.5, weight: .bold, design: .monospaced))
                                .foregroundColor(AppTheme.violetDeep)
                                .padding(.horizontal, 11)
                                .padding(.vertical, 7)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .stroke(AppTheme.border, lineWidth: 1.2)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }

    private var examplesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("ONE-TAP EXAMPLES")
                .font(.system(size: 11, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.textSecondary)

            FlowChipLayout(spacing: 8, lineSpacing: 8) {
                ForEach(CurriculumCatalog.ghciExamples) { example in
                    Button {
                        inputCode = example.expr
                        runReplInput()
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "sparkle")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(AppTheme.violet)
                            Text(example.title)
                                .font(.system(size: 12.5, weight: .bold, design: .rounded))
                                .foregroundColor(AppTheme.textPrimary)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color.white)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(AppTheme.border, lineWidth: 1.2))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func runReplInput() {
        let trimmed = inputCode.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let result = evaluator.evaluate(trimmed)
        if result.isError {
            SoundManager.shared.playWrong()
            HapticsManager.shared.error()
        } else {
            SoundManager.shared.playEval()
            HapticsManager.shared.tap()
        }
        history.append(GhciLogEntry(input: trimmed, result: result))
        store.recordGhciEvaluation()
    }

    // MARK: - Guided Coding Challenges

    private var challengesWorkspace: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                challengePickerStrip
                activeChallengeCard
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 28)
        }
    }

    private var challengePickerStrip: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("GUIDED CHALLENGES")
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.textSecondary)
                Spacer()
                Text("\(store.profile.solvedChallenges.count)/\(CurriculumCatalog.playgroundChallenges.count) Solved")
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.mintDeep)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(CurriculumCatalog.playgroundChallenges) { ch in
                        let isSelected = selectedChallenge.id == ch.id
                        let isSolved = store.profile.solvedChallenges.contains(ch.id)
                        Button {
                            SoundManager.shared.playTap()
                            selectChallenge(ch)
                        } label: {
                            HStack(spacing: 6) {
                                if isSolved {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 13))
                                        .foregroundColor(isSelected ? .white : AppTheme.mint)
                                }
                                Text(ch.title)
                                    .font(.system(size: 12.5, weight: .bold, design: .rounded))
                            }
                            .foregroundColor(isSelected ? .white : AppTheme.textPrimary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(isSelected ? Color(hex: ch.module.primaryHex) : Color.white)
                            .clipShape(Capsule())
                            .overlay(
                                Capsule().stroke(isSelected ? Color(hex: ch.module.primaryHex) : AppTheme.border, lineWidth: 1.2)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }

    private var activeChallengeCard: some View {
        let modColor = Color(hex: selectedChallenge.module.primaryHex)
        let modDeep = Color(hex: selectedChallenge.module.deepHex)
        let isAlreadySolved = store.profile.solvedChallenges.contains(selectedChallenge.id)

        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(selectedChallenge.difficulty.uppercased())
                    .font(.system(size: 10.5, weight: .heavy, design: .rounded))
                    .foregroundColor(modColor)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(modColor.opacity(0.14))
                    .clipShape(Capsule())

                Text(selectedChallenge.module.title)
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.textSecondary)

                Spacer()

                if isAlreadySolved {
                    Label("Solved", systemImage: "checkmark.seal.fill")
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                        .foregroundColor(AppTheme.mintDeep)
                }
            }

            Text(selectedChallenge.title)
                .font(.system(size: 20, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)

            Text(selectedChallenge.prompt)
                .font(.system(size: 14.5, weight: .medium, design: .rounded))
                .foregroundColor(AppTheme.textPrimary.opacity(0.88))
                .lineSpacing(3)

            HStack(spacing: 6) {
                Text("Expected output:")
                    .font(.system(size: 12.5, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.textSecondary)
                Text(selectedChallenge.expectedOutput)
                    .font(.system(size: 13, weight: .heavy, design: .monospaced))
                    .foregroundColor(AppTheme.violetDeep)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(AppTheme.subtleSurface)
                    .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("YOUR EXPRESSION")
                    .font(.system(size: 10.5, weight: .heavy, design: .monospaced))
                    .foregroundColor(AppTheme.synComment)
                TextField("Write Haskell expression...", text: $challengeCode)
                    .font(.system(size: 14, weight: .semibold, design: .monospaced))
                    .foregroundColor(AppTheme.synPlain)
                    .tint(AppTheme.synType)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
                    .padding(11)
                    .background(Color(hex: 0x1D2133))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .padding(12)
            .background(AppTheme.codeBg)
            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(Array(quickTokens.prefix(11)), id: \.self) { tok in
                        Button {
                            SoundManager.shared.playTap()
                            insertToken(tok, into: &challengeCode)
                        } label: {
                            Text(tok)
                                .font(.system(size: 12.5, weight: .bold, design: .monospaced))
                                .foregroundColor(AppTheme.violetDeep)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 6)
                                .background(AppTheme.subtleSurface)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            Button {
                runChallengeCheck()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "play.circle.fill")
                    Text("Run & Verify Solution")
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(TactileButtonStyle(fill: modColor, shadow: modDeep))

            if let out = challengeOutput {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: challengePassed ? "checkmark.seal.fill" : "xmark.octagon.fill")
                        .font(.system(size: 18))
                        .foregroundColor(challengePassed ? AppTheme.mint : AppTheme.coral)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(challengePassed ? "Challenge Passed! (+35 XP)" : (out.isError ? "Evaluation Error" : "Output Mismatch"))
                            .font(.system(size: 14.5, weight: .heavy, design: .rounded))
                            .foregroundColor(challengePassed ? AppTheme.mintDeep : AppTheme.coralDeep)
                        Text("Got: \(out.output)")
                            .font(.system(size: 13, weight: .semibold, design: .monospaced))
                            .foregroundColor(AppTheme.textPrimary)
                    }
                    Spacer()
                }
                .padding(12)
                .background((challengePassed ? AppTheme.mint : AppTheme.coral).opacity(0.11))
                .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
            }

            HStack(spacing: 16) {
                Button {
                    SoundManager.shared.playTap()
                    showChallengeHint.toggle()
                } label: {
                    Label(showChallengeHint ? "Hide Hint" : "Show Hint", systemImage: "lightbulb.fill")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.amberDeep)
                }
                .buttonStyle(.plain)

                Spacer()

                Button {
                    SoundManager.shared.playTap()
                    challengeCode = selectedChallenge.solution
                } label: {
                    Label("Load Solution", systemImage: "wand.and.stars")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.violet)
                }
                .buttonStyle(.plain)
            }

            if showChallengeHint {
                Text(selectedChallenge.hint)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(AppTheme.textPrimary)
                    .padding(11)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(AppTheme.amber.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
            }
        }
        .atelierCard(cornerRadius: 22, padding: 16)
    }

    private func selectChallenge(_ ch: PlaygroundChallenge) {
        selectedChallenge = ch
        challengeCode = ch.starterCode
        challengeOutput = nil
        challengePassed = false
        showChallengeHint = false
    }

    private func runChallengeCheck() {
        let res = HaskellEvaluator.evaluateStateless(challengeCode)
        challengeOutput = res
        let normalizedGot = res.output.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedExp = selectedChallenge.expectedOutput.trimmingCharacters(in: .whitespacesAndNewlines)

        if !res.isError && normalizedGot == normalizedExp {
            challengePassed = true
            SoundManager.shared.playVictory()
            HapticsManager.shared.success()
            store.recordGhciEvaluation(solvedChallengeId: selectedChallenge.id)
        } else {
            challengePassed = false
            SoundManager.shared.playWrong()
            HapticsManager.shared.error()
            store.recordGhciEvaluation()
        }
    }

    private func insertToken(_ token: String, into text: inout String) {
        if token == ":t " {
            text = ":t " + text
            return
        }
        if !text.isEmpty && !text.hasSuffix(" ") && !token.hasPrefix(" ") {
            text += " "
        }
        text += token
    }
}
