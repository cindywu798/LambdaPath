import SwiftUI

enum LambdaMood {
    case idle
    case happy
    case thinking
    case celebrating
}

/// Custom vector Haskell λ emblem matching the LambdaPath app icon aesthetic.
struct LambdaMascotView: View {
    var mood: LambdaMood = .idle
    var size: CGFloat = 88

    private var ringColor: Color {
        switch mood {
        case .idle: return Color(hex: 0xA78BFA)
        case .happy: return Color(hex: 0x34D399)
        case .thinking: return Color(hex: 0x38BDF8)
        case .celebrating: return Color(hex: 0xFBBF24)
        }
    }

    var body: some View {
        ZStack {
            // Soft outer halo
            Circle()
                .fill(ringColor.opacity(0.18))
                .frame(width: size * 1.12, height: size * 1.12)

            // Squircle emblem background
            RoundedRectangle(cornerRadius: size * 0.27, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0x241B54), Color(hex: 0x5B46C6), Color(hex: 0x6C5CE7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)
                .overlay(
                    RoundedRectangle(cornerRadius: size * 0.27, style: .continuous)
                        .stroke(ringColor.opacity(0.65), lineWidth: 2)
                )
                .shadow(color: AppTheme.violet.opacity(0.28), radius: size * 0.14, x: 0, y: size * 0.08)

            // Vector Haskell-inspired >λ= glyph
            Canvas { context, canvasSize in
                let w = canvasSize.width
                let h = canvasSize.height

                func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
                    CGPoint(x: x * w, y: y * h)
                }

                // Left chevron '>'
                var leftChevron = Path()
                leftChevron.move(to: pt(0.17, 0.27))
                leftChevron.addLine(to: pt(0.26, 0.27))
                leftChevron.addLine(to: pt(0.42, 0.50))
                leftChevron.addLine(to: pt(0.26, 0.73))
                leftChevron.addLine(to: pt(0.17, 0.73))
                leftChevron.addLine(to: pt(0.33, 0.50))
                leftChevron.closeSubpath()
                context.fill(leftChevron, with: .color(Color(hex: 0xC4B5FD)))

                // Main Lambda 'λ'
                var lambdaPath = Path()
                lambdaPath.move(to: pt(0.32, 0.27))
                lambdaPath.addLine(to: pt(0.41, 0.27))
                lambdaPath.addLine(to: pt(0.70, 0.73))
                lambdaPath.addLine(to: pt(0.61, 0.73))
                lambdaPath.addLine(to: pt(0.51, 0.56))
                lambdaPath.addLine(to: pt(0.40, 0.73))
                lambdaPath.addLine(to: pt(0.31, 0.73))
                lambdaPath.addLine(to: pt(0.46, 0.49))
                lambdaPath.closeSubpath()
                context.fill(lambdaPath, with: .color(.white))

                // Top bind '=' bar
                var topBar = Path()
                topBar.move(to: pt(0.63, 0.42))
                topBar.addLine(to: pt(0.83, 0.42))
                topBar.addLine(to: pt(0.83, 0.49))
                topBar.addLine(to: pt(0.67, 0.49))
                topBar.closeSubpath()
                context.fill(topBar, with: .color(Color(hex: 0x38EFD4)))

                // Bottom bind '=' bar
                var botBar = Path()
                botBar.move(to: pt(0.69, 0.53))
                botBar.addLine(to: pt(0.83, 0.53))
                botBar.addLine(to: pt(0.83, 0.60))
                botBar.addLine(to: pt(0.73, 0.60))
                botBar.closeSubpath()
                context.fill(botBar, with: .color(Color(hex: 0x38EFD4)))
            }
            .frame(width: size, height: size)

            if mood == .celebrating {
                Image(systemName: "sparkles")
                    .font(.system(size: size * 0.22, weight: .bold))
                    .foregroundColor(Color(hex: 0xFBBF24))
                    .offset(x: size * 0.42, y: -size * 0.42)
            }
        }
    }
}
