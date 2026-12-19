import SwiftUI

enum MainTab: Hashable {
    case learn
    case ghci
    case practice
    case reference
    case profile
}

struct ContentView: View {
    @EnvironmentObject private var store: AppStore
    @State private var selectedTab: MainTab = .learn
    @State private var activeSession: QuizSessionMode? = nil

    var body: some View {
        Group {
            if !store.profile.hasCompletedOnboarding {
                OnboardingView()
            } else {
                TabView(selection: $selectedTab) {
                    LearnTabView(
                        onStartSession: startSession,
                        onOpenInGhci: openInGhci
                    )
                    .tabItem {
                        Label("Learn", systemImage: "map.fill")
                    }
                    .tag(MainTab.learn)

                    PlaygroundTabView()
                        .tabItem {
                            Label("GHCi", systemImage: "terminal.fill")
                        }
                        .tag(MainTab.ghci)

                    PracticeTabView(onStartSession: startSession)
                        .tabItem {
                            Label("Practice", systemImage: "bolt.fill")
                        }
                        .tag(MainTab.practice)

                    ReferenceTabView(onOpenInGhci: openInGhci)
                        .tabItem {
                            Label("Reference", systemImage: "book.closed.fill")
                        }
                        .tag(MainTab.reference)

                    ProfileTabView()
                        .tabItem {
                            Label("Profile", systemImage: "person.crop.circle.fill")
                        }
                        .tag(MainTab.profile)
                }
                .tint(AppTheme.violet)
                .fullScreenCover(item: $activeSession) { mode in
                    QuizSessionView(
                        mode: mode,
                        store: store,
                        onOpenInGhci: { expr in
                            activeSession = nil
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                                openInGhci(expr)
                            }
                        }
                    )
                }
            }
        }
    }

    private func startSession(_ mode: QuizSessionMode) {
        SoundManager.shared.playTap()
        HapticsManager.shared.tap()
        activeSession = mode
    }

    private func openInGhci(_ expression: String) {
        SoundManager.shared.playTap()
        HapticsManager.shared.tap()
        store.pendingGhciExpression = expression
        selectedTab = .ghci
    }
}

/// First-launch onboarding experience introducing Haskell and personalizing the learner profile.
private struct OnboardingView: View {
    @EnvironmentObject private var store: AppStore
    @State private var learnerName: String = ""
    @State private var selectedLevel: ExperienceLevel = .beginner

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: 0xF3F1FC), AppTheme.canvas, Color.white],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 22) {
                    LambdaMascotView(mood: .happy, size: 102)
                        .padding(.top, 20)

                    VStack(spacing: 8) {
                        Text("Welcome to LambdaPath")
                            .font(.system(size: 30, weight: .heavy, design: .rounded))
                            .foregroundColor(AppTheme.textPrimary)
                            .multilineTextAlignment(.center)
                        Text("Master pure functional programming in Haskell—from expressions & types to Functors, Monads, and live GHCi.")
                            .font(.system(size: 15, weight: .medium, design: .rounded))
                            .foregroundColor(AppTheme.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 8)
                    }

                    HaskellCodeView(
                        code: "-- Pure, expressive, type-safe\nquicksort []     = []\nquicksort (p:xs) = quicksort [x | x <- xs, x <= p]\n                ++ [p]\n                ++ quicksort [x | x <- xs, x > p]",
                        title: "Welcome.hs",
                        output: "quicksort [5,1,4,2,3]  ==>  [1,2,3,4,5]"
                    )

                    VStack(alignment: .leading, spacing: 8) {
                        Text("YOUR NAME (OPTIONAL)")
                            .font(.system(size: 11, weight: .heavy, design: .rounded))
                            .foregroundColor(AppTheme.textSecondary)
                        TextField("e.g., Ada, Alonzo, Haskell Explorer", text: $learnerName)
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(AppTheme.border, lineWidth: 1.5)
                            )
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("YOUR BACKGROUND")
                            .font(.system(size: 11, weight: .heavy, design: .rounded))
                            .foregroundColor(AppTheme.textSecondary)

                        ForEach(ExperienceLevel.allCases) { level in
                            let isSelected = selectedLevel == level
                            Button {
                                SoundManager.shared.playTap()
                                HapticsManager.shared.tap()
                                selectedLevel = level
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: level.symbolName)
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundColor(isSelected ? .white : AppTheme.violet)
                                        .frame(width: 40, height: 40)
                                        .background(isSelected ? AppTheme.violet : AppTheme.subtleSurface)
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(level.title)
                                            .font(.system(size: 15, weight: .bold, design: .rounded))
                                            .foregroundColor(AppTheme.textPrimary)
                                        Text(level.subtitle)
                                            .font(.system(size: 12.5, weight: .medium, design: .rounded))
                                            .foregroundColor(AppTheme.textSecondary)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }

                                    Spacer()

                                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                                        .font(.system(size: 20, weight: .semibold))
                                        .foregroundColor(isSelected ? AppTheme.violet : AppTheme.border)
                                }
                                .padding(13)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .stroke(isSelected ? AppTheme.violet : AppTheme.border, lineWidth: isSelected ? 2 : 1.2)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Button {
                        SoundManager.shared.playVictory()
                        HapticsManager.shared.success()
                        store.completeOnboarding(name: learnerName, level: selectedLevel)
                    } label: {
                        HStack(spacing: 8) {
                            Text("Start Learning Haskell")
                            Image(systemName: "arrow.right.circle.fill")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(TactileButtonStyle(fill: AppTheme.violet, shadow: AppTheme.violetDeep))
                    .padding(.top, 4)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 36)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
        }
    }
}
