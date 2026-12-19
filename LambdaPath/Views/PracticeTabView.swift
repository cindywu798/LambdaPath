import SwiftUI

struct PracticeTabView: View {
    @EnvironmentObject private var store: AppStore
    let onStartSession: (QuizSessionMode) -> Void

    private let gridColumns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.canvas.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        sprintHeroCard
                        mistakeClinicCard
                        topicDrillsSection
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    .padding(.bottom, 30)
                    .frame(maxWidth: 680)
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle("Practice")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var sprintHeroCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Image(systemName: "bolt.circle.fill")
                    .font(.system(size: 40, weight: .bold))
                    .foregroundColor(AppTheme.amber)

                VStack(alignment: .leading, spacing: 3) {
                    Text("TIMED CHALLENGE")
                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                        .foregroundColor(AppTheme.amberDeep)
                    Text("60s Type & Eval Sprint")
                        .font(.system(size: 20, weight: .heavy, design: .rounded))
                        .foregroundColor(AppTheme.textPrimary)
                    Text("Predict GHCi outputs, infer polymorphic signatures, and spot type bugs against the clock.")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(AppTheme.textSecondary)
                }
            }

            HStack {
                Label("Personal Best: \(store.profile.bestSprintScore) pts", systemImage: "trophy.fill")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.amberDeep)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 6)
                    .background(AppTheme.amber.opacity(0.14))
                    .clipShape(Capsule())
                Spacer()
            }

            Button {
                onStartSession(.typeSprint)
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "timer")
                    Text("Start 60-Second Sprint")
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(TactileButtonStyle(fill: AppTheme.amber, shadow: AppTheme.amberDeep))
        }
        .atelierCard(cornerRadius: 22, padding: 16)
    }

    private var mistakeClinicCard: some View {
        let count = store.profile.mistakes.count

        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: count == 0 ? "checkmark.shield.fill" : "stethoscope")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(count == 0 ? AppTheme.mint : AppTheme.coral)
                    .frame(width: 46, height: 46)
                    .background((count == 0 ? AppTheme.mint : AppTheme.coral).opacity(0.13))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                VStack(alignment: .leading, spacing: 3) {
                    Text("Mistake Clinic")
                        .font(.system(size: 18, weight: .heavy, design: .rounded))
                        .foregroundColor(AppTheme.textPrimary)
                    Text(count == 0
                        ? "Zero pending mistakes! Run a refresher drill anytime."
                        : "\(count) tricky concept\(count == 1 ? "" : "s") queued for spaced review.")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(AppTheme.textSecondary)
                }
                Spacer()
            }

            Button {
                onStartSession(.mistakeClinic)
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: count == 0 ? "sparkles" : "arrow.clockwise")
                    Text(count == 0 ? "Run Mixed Refresher" : "Clear \(count) Queued Mistake\(count == 1 ? "" : "s")")
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(TactileButtonStyle(
                fill: count == 0 ? AppTheme.mint : AppTheme.coral,
                shadow: count == 0 ? AppTheme.mintDeep : AppTheme.coralDeep
            ))
        }
        .atelierCard(cornerRadius: 22, padding: 16)
    }

    private var topicDrillsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("FOCUSED TOPIC DRILLS")
                .font(.system(size: 12, weight: .heavy, design: .rounded))
                .foregroundColor(AppTheme.textSecondary)

            LazyVGrid(columns: gridColumns, spacing: 12) {
                ForEach(HaskellModule.allCases) { module in
                    let color = Color(hex: module.primaryHex)
                    Button {
                        onStartSession(.topicDrill(module))
                    } label: {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Image(systemName: module.symbolName)
                                    .font(.system(size: 17, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(width: 36, height: 36)
                                    .background(color)
                                    .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                                Spacer()
                                Image(systemName: "play.fill")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(color)
                            }
                            Text(module.title)
                                .font(.system(size: 15, weight: .heavy, design: .rounded))
                                .foregroundColor(AppTheme.textPrimary)
                                .multilineTextAlignment(.leading)
                            Text("6 shuffled drills")
                                .font(.system(size: 12, weight: .semibold, design: .rounded))
                                .foregroundColor(AppTheme.textSecondary)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(AppTheme.border, lineWidth: 1.2)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
