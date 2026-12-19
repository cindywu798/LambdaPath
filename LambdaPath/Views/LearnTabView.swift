import SwiftUI

struct LearnTabView: View {
    @EnvironmentObject private var store: AppStore
    let onStartSession: (QuizSessionMode) -> Void
    let onOpenInGhci: (String) -> Void

    @State private var selectedModuleFilter: HaskellModule? = nil
    @State private var previewLesson: HaskellLesson? = nil

    private var displayedModules: [HaskellModule] {
        if let filter = selectedModuleFilter {
            return [filter]
        }
        return HaskellModule.allCases
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.canvas.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        topStatsBar
                        continueHeroCard
                        moduleFilterStrip

                        ForEach(displayedModules) { module in
                            moduleSectionCard(module)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    .padding(.bottom, 30)
                    .frame(maxWidth: 680)
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle("LambdaPath")
            .navigationBarTitleDisplayMode(.large)
            .sheet(item: $previewLesson) { lesson in
                LessonBriefingSheet(
                    lesson: lesson,
                    stars: store.stars(for: lesson.id),
                    onStartQuiz: {
                        previewLesson = nil
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                            onStartSession(.lesson(lesson))
                        }
                    },
                    onOpenInGhci: { expr in
                        previewLesson = nil
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                            onOpenInGhci(expr)
                        }
                    }
                )
            }
        }
    }

    // MARK: - Top Metrics Bar

    private var topStatsBar: some View {
        HStack(spacing: 10) {
            metricPill(
                icon: "flame.fill",
                value: "\(store.profile.streakDays)d",
                label: "Streak",
                color: AppTheme.coral
            )
            metricPill(
                icon: "sparkles",
                value: "\(store.profile.totalXP)",
                label: "Total XP",
                color: AppTheme.violet
            )
            metricPill(
                icon: "star.fill",
                value: "\(store.totalStars)/\(CurriculumCatalog.allLessons.count * 3)",
                label: "Stars",
                color: AppTheme.amberDeep
            )
        }
    }

    private func metricPill(icon: String, value: String, label: String, color: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(color)
            VStack(alignment: .leading, spacing: 1) {
                Text(value)
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.textPrimary)
                Text(label)
                    .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                    .foregroundColor(AppTheme.textSecondary)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .stroke(AppTheme.border, lineWidth: 1.2)
        )
    }

    // MARK: - Continue Hero Card

    private var continueHeroCard: some View {
        let next = store.nextRecommendedLesson()
        let modColor = Color(hex: next.module.primaryHex)
        let modDeep = Color(hex: next.module.deepHex)
        let dailyProgress = min(1.0, Double(store.todayXP) / Double(max(1, store.profile.dailyGoalXP)))

        return VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                LambdaMascotView(mood: .idle, size: 54)

                VStack(alignment: .leading, spacing: 4) {
                    Text("UP NEXT · LESSON \(next.number) OF \(CurriculumCatalog.allLessons.count)")
                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                        .foregroundColor(modColor)
                    Text(next.title)
                        .font(.system(size: 19, weight: .heavy, design: .rounded))
                        .foregroundColor(AppTheme.textPrimary)
                    Text(next.subtitle)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(AppTheme.textSecondary)
                }
                Spacer(minLength: 0)
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Daily Goal: \(store.todayXP) / \(store.profile.dailyGoalXP) XP")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.textSecondary)
                    Spacer()
                    Text("\(Int(dailyProgress * 100))%")
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                        .foregroundColor(modColor)
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(AppTheme.subtleSurface)
                            .frame(height: 8)
                        Capsule()
                            .fill(modColor)
                            .frame(width: max(8, geo.size.width * dailyProgress), height: 8)
                    }
                }
                .frame(height: 8)
            }

            Button {
                SoundManager.shared.playTap()
                HapticsManager.shared.tap()
                previewLesson = next
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "book.fill")
                    Text("Open Lesson \(next.number)")
                    Spacer()
                    Text("+\(next.xpReward) XP")
                        .font(.system(size: 13, weight: .heavy, design: .monospaced))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.white.opacity(0.22))
                        .clipShape(Capsule())
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(TactileButtonStyle(fill: modColor, shadow: modDeep))
        }
        .atelierCard(cornerRadius: 22, padding: 16)
    }

    // MARK: - Module Filter Pills

    private var moduleFilterStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterChip(title: "All 6 Modules", isSelected: selectedModuleFilter == nil, color: AppTheme.violet) {
                    selectedModuleFilter = nil
                }
                ForEach(HaskellModule.allCases) { module in
                    filterChip(
                        title: "\(module.order). \(module.title)",
                        isSelected: selectedModuleFilter == module,
                        color: Color(hex: module.primaryHex)
                    ) {
                        selectedModuleFilter = module
                    }
                }
            }
            .padding(.vertical, 2)
        }
    }

    private func filterChip(title: String, isSelected: Bool, color: Color, action: @escaping () -> Void) -> some View {
        Button {
            SoundManager.shared.playTap()
            action()
        } label: {
            Text(title)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundColor(isSelected ? .white : AppTheme.textPrimary)
                .padding(.horizontal, 13)
                .padding(.vertical, 8)
                .background(isSelected ? color : Color.white)
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(isSelected ? color : AppTheme.border, lineWidth: 1.2)
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Module Track Card

    private func moduleSectionCard(_ module: HaskellModule) -> some View {
        let lessons = CurriculumCatalog.lessons(for: module)
        let modColor = Color(hex: module.primaryHex)
        let completed = lessons.filter { store.isLessonCompleted($0.id) }.count

        return VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Image(systemName: module.symbolName)
                    .font(.system(size: 19, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(
                        LinearGradient(
                            colors: [modColor, Color(hex: module.deepHex)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text("MODULE \(module.order) · \(completed)/\(lessons.count) COMPLETED")
                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                        .foregroundColor(modColor)
                    Text(module.title)
                        .font(.system(size: 18, weight: .heavy, design: .rounded))
                        .foregroundColor(AppTheme.textPrimary)
                    Text(module.subtitle)
                        .font(.system(size: 12.5, weight: .medium, design: .rounded))
                        .foregroundColor(AppTheme.textSecondary)
                }
                Spacer(minLength: 0)
            }

            VStack(spacing: 10) {
                ForEach(lessons) { lesson in
                    lessonRowButton(lesson: lesson, modColor: modColor)
                }
            }
        }
        .atelierCard(cornerRadius: 22, padding: 16)
    }

    private func lessonRowButton(lesson: HaskellLesson, modColor: Color) -> some View {
        let earnedStars = store.stars(for: lesson.id)
        let isDone = earnedStars > 0

        return Button {
            SoundManager.shared.playTap()
            HapticsManager.shared.tap()
            previewLesson = lesson
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(isDone ? modColor : modColor.opacity(0.13))
                        .frame(width: 40, height: 40)
                    if isDone {
                        Image(systemName: "checkmark")
                            .font(.system(size: 16, weight: .heavy))
                            .foregroundColor(.white)
                    } else {
                        Text("\(lesson.number)")
                            .font(.system(size: 15, weight: .heavy, design: .rounded))
                            .foregroundColor(modColor)
                    }
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(lesson.title)
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.textPrimary)
                        .multilineTextAlignment(.leading)
                    Text("\(lesson.estimatedMinutes) min · \(lesson.exercises.count) exercises · +\(lesson.xpReward) XP")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(AppTheme.textSecondary)
                }

                Spacer(minLength: 4)

                HStack(spacing: 2) {
                    ForEach(1...3, id: \.self) { starIdx in
                        Image(systemName: starIdx <= earnedStars ? "star.fill" : "star")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(starIdx <= earnedStars ? AppTheme.amber : AppTheme.border)
                    }
                }

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(AppTheme.textSecondary.opacity(0.6))
            }
            .padding(12)
            .background(isDone ? modColor.opacity(0.06) : AppTheme.canvas)
            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .stroke(isDone ? modColor.opacity(0.28) : AppTheme.border, lineWidth: 1.1)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Lesson Concept Briefing Sheet

private struct LessonBriefingSheet: View {
    let lesson: HaskellLesson
    let stars: Int
    let onStartQuiz: () -> Void
    let onOpenInGhci: (String) -> Void

    @Environment(\.dismiss) private var dismiss

    private var modColor: Color { Color(hex: lesson.module.primaryHex) }
    private var modDeep: Color { Color(hex: lesson.module.deepHex) }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.canvas.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        headerBanner
                        HaskellDiagramCard(kind: lesson.diagramKind, accent: modColor)

                        ForEach(lesson.concepts) { concept in
                            conceptCardView(concept)
                        }

                        Button {
                            onStartQuiz()
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "play.circle.fill")
                                Text("Start Interactive Practice (\(lesson.exercises.count) Challenges)")
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(TactileButtonStyle(fill: modColor, shadow: modDeep))
                        .padding(.top, 4)
                    }
                    .padding(16)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Lesson \(lesson.number)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") { dismiss() }
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(modColor)
                }
            }
        }
    }

    private var headerBanner: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("MODULE \(lesson.module.order) · \(lesson.module.title.uppercased())")
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .foregroundColor(modColor)
                Spacer()
                HStack(spacing: 3) {
                    ForEach(1...3, id: \.self) { i in
                        Image(systemName: i <= stars ? "star.fill" : "star")
                            .font(.system(size: 13))
                            .foregroundColor(i <= stars ? AppTheme.amber : AppTheme.border)
                    }
                }
            }
            Text(lesson.title)
                .font(.system(size: 24, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)
            Text(lesson.subtitle)
                .font(.system(size: 14.5, weight: .medium, design: .rounded))
                .foregroundColor(AppTheme.textSecondary)
        }
        .atelierCard(cornerRadius: 20, padding: 16)
    }

    private func conceptCardView(_ concept: ConceptCard) -> some View {
        let trySnippet = lesson.exercises.compactMap { $0.ghciTrySnippet }.first
        let tryAction: (() -> Void)? = trySnippet.map { snippet in
            return { onOpenInGhci(snippet) }
        }

        return VStack(alignment: .leading, spacing: 12) {
            Text(concept.heading)
                .font(.system(size: 17, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)

            Text(concept.explanation)
                .font(.system(size: 14.5, weight: .regular, design: .rounded))
                .foregroundColor(AppTheme.textPrimary.opacity(0.88))
                .lineSpacing(3)

            HaskellCodeView(
                code: concept.codeSample,
                title: "Concept.hs",
                output: concept.ghciOutput,
                onTryInGhci: tryAction
            )

            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(AppTheme.amberDeep)
                    .padding(.top, 2)
                Text(concept.keyTakeaway)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(AppTheme.textPrimary)
            }
            .padding(11)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppTheme.amber.opacity(0.11))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .atelierCard(cornerRadius: 20, padding: 16)
    }
}
