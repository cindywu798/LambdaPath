import SwiftUI

struct ProfileTabView: View {
    @EnvironmentObject private var store: AppStore

    @State private var soundEnabled: Bool = !SoundManager.shared.isMuted
    @State private var hapticsEnabled: Bool = HapticsManager.shared.isEnabled
    @State private var showResetAlert: Bool = false

    private let badgeColumns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.canvas.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        learnerRankCard
                        statsGrid
                        weeklyActivityCard
                        moduleMasteryCard
                        badgesCard
                        settingsCard
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    .padding(.bottom, 32)
                    .frame(maxWidth: 680)
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.large)
            .alert("Reset Learning Progress?", isPresented: $showResetAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Reset", role: .destructive) {
                    store.resetAllProgress()
                }
            } message: {
                Text("This clears your XP, completed lessons, streaks, mistakes, and badges on this device.")
            }
        }
    }

    // MARK: - Learner Rank Banner

    private var learnerRankCard: some View {
        let rank = store.currentRank

        return VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                LambdaMascotView(mood: .happy, size: 62)

                VStack(alignment: .leading, spacing: 3) {
                    Text(store.profile.learnerName)
                        .font(.system(size: 21, weight: .heavy, design: .rounded))
                        .foregroundColor(AppTheme.textPrimary)

                    HStack(spacing: 6) {
                        Image(systemName: rank.symbolName)
                            .font(.system(size: 12, weight: .bold))
                        Text("Level \(rank.level) · \(rank.title)")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                    }
                    .foregroundColor(AppTheme.violet)
                }
                Spacer()
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("\(store.profile.totalXP) XP")
                        .font(.system(size: 13, weight: .heavy, design: .monospaced))
                        .foregroundColor(AppTheme.textPrimary)
                    Spacer()
                    Text("Next rank: \(rank.nextXP) XP")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundColor(AppTheme.textSecondary)
                }

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(AppTheme.subtleSurface)
                            .frame(height: 10)
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [AppTheme.violet, AppTheme.sky],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: max(10, geo.size.width * store.rankProgress), height: 10)
                    }
                }
                .frame(height: 10)
            }
        }
        .atelierCard(cornerRadius: 22, padding: 16)
    }

    // MARK: - Summary Stats

    private var statsGrid: some View {
        HStack(spacing: 10) {
            statTile(value: "\(store.completedLessonCount)/\(CurriculumCatalog.allLessons.count)", label: "Lessons", color: AppTheme.violet)
            statTile(value: "\(store.overallAccuracyPercent)%", label: "Accuracy", color: AppTheme.mintDeep)
            statTile(value: "\(store.profile.solvedChallenges.count)/\(CurriculumCatalog.playgroundChallenges.count)", label: "GHCi Tasks", color: AppTheme.skyDeep)
        }
    }

    private func statTile(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 20, weight: .heavy, design: .rounded))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                .foregroundColor(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .atelierCard(cornerRadius: 16, padding: 0)
    }

    // MARK: - 7-Day Activity Chart

    private var weeklyActivityCard: some View {
        let days = store.last7DaysActivity()
        let maxVal = max(store.profile.dailyGoalXP, days.map { $0.xp }.max() ?? 60)

        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("7-Day Activity")
                    .font(.system(size: 17, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.textPrimary)
                Spacer()
                Text("Today: \(store.todayXP) XP")
                    .font(.system(size: 12.5, weight: .bold, design: .monospaced))
                    .foregroundColor(AppTheme.violet)
            }

            HStack(alignment: .bottom, spacing: 10) {
                ForEach(days) { day in
                    let ratio = min(1.0, Double(day.xp) / Double(max(1, maxVal)))
                    VStack(spacing: 6) {
                        Text(day.xp > 0 ? "\(day.xp)" : "")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(AppTheme.textSecondary)
                            .frame(height: 14)

                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .fill(day.xp >= store.profile.dailyGoalXP ? AppTheme.mint : (day.xp > 0 ? AppTheme.violet : AppTheme.subtleSurface))
                            .frame(height: max(10, CGFloat(ratio) * 96))

                        Text(day.label)
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundColor(AppTheme.textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 136, alignment: .bottom)
        }
        .atelierCard(cornerRadius: 22, padding: 16)
    }

    // MARK: - Module Mastery

    private var moduleMasteryCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Curriculum Mastery")
                .font(.system(size: 17, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)

            ForEach(HaskellModule.allCases) { module in
                let ratio = store.moduleCompletionRatio(module)
                let color = Color(hex: module.primaryHex)

                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        Text("\(module.order). \(module.title)")
                            .font(.system(size: 13.5, weight: .bold, design: .rounded))
                            .foregroundColor(AppTheme.textPrimary)
                        Spacer()
                        Text("\(Int((ratio * 100).rounded()))%")
                            .font(.system(size: 12.5, weight: .heavy, design: .monospaced))
                            .foregroundColor(color)
                    }
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(AppTheme.subtleSurface)
                                .frame(height: 8)
                            Capsule()
                                .fill(color)
                                .frame(width: ratio > 0 ? max(8, geo.size.width * ratio) : 0, height: 8)
                        }
                    }
                    .frame(height: 8)
                }
            }
        }
        .atelierCard(cornerRadius: 22, padding: 16)
    }

    // MARK: - 12 Achievement Badges

    private var badgesCard: some View {
        let unlockedSet = Set(store.profile.unlockedBadges)

        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Achievements")
                    .font(.system(size: 17, weight: .heavy, design: .rounded))
                    .foregroundColor(AppTheme.textPrimary)
                Spacer()
                Text("\(unlockedSet.count)/\(AchievementBadge.catalog.count)")
                    .font(.system(size: 13, weight: .heavy, design: .monospaced))
                    .foregroundColor(AppTheme.violet)
            }

            LazyVGrid(columns: badgeColumns, spacing: 10) {
                ForEach(AchievementBadge.catalog) { badge in
                    let unlocked = unlockedSet.contains(badge.id)
                    let tint = Color(hex: badge.accentHex)

                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Image(systemName: badge.symbolName)
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(unlocked ? .white : AppTheme.textSecondary.opacity(0.5))
                                .frame(width: 34, height: 34)
                                .background(unlocked ? tint : AppTheme.subtleSurface)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            Spacer()
                            if unlocked {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 14))
                                    .foregroundColor(AppTheme.mint)
                            }
                        }

                        Text(badge.title)
                            .font(.system(size: 13.5, weight: .heavy, design: .rounded))
                            .foregroundColor(unlocked ? AppTheme.textPrimary : AppTheme.textSecondary)
                        Text(badge.subtitle)
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundColor(AppTheme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(11)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(unlocked ? tint.opacity(0.07) : AppTheme.canvas)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(unlocked ? tint.opacity(0.32) : AppTheme.border, lineWidth: 1.1)
                    )
                }
            }
        }
        .atelierCard(cornerRadius: 22, padding: 16)
    }

    // MARK: - Settings

    private var settingsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Preferences")
                .font(.system(size: 17, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)

            Toggle(isOn: $soundEnabled) {
                Label("Synthesized Sound Effects", systemImage: "speaker.wave.2.fill")
                    .font(.system(size: 14.5, weight: .semibold, design: .rounded))
            }
            .tint(AppTheme.violet)
            .onChange(of: soundEnabled) { enabled in
                SoundManager.shared.isMuted = !enabled
            }

            Toggle(isOn: $hapticsEnabled) {
                Label("Haptic Feedback", systemImage: "iphone.radiowaves.left.and.right")
                    .font(.system(size: 14.5, weight: .semibold, design: .rounded))
            }
            .tint(AppTheme.violet)
            .onChange(of: hapticsEnabled) { enabled in
                HapticsManager.shared.isEnabled = enabled
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Daily XP Goal")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.textPrimary)

                Picker("Daily Goal", selection: $store.profile.dailyGoalXP) {
                    Text("40 XP").tag(40)
                    Text("60 XP").tag(60)
                    Text("100 XP").tag(100)
                    Text("150 XP").tag(150)
                }
                .pickerStyle(.segmented)
            }

            Divider()

            Button(role: .destructive) {
                showResetAlert = true
            } label: {
                HStack {
                    Image(systemName: "arrow.counterclockwise")
                    Text("Reset Learning Progress")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                }
                .foregroundColor(AppTheme.coral)
            }
            .buttonStyle(.plain)
        }
        .atelierCard(cornerRadius: 22, padding: 16)
    }
}
