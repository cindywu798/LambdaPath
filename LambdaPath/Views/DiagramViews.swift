import SwiftUI

/// Visual mental-model diagrams built in pure SwiftUI for each core Haskell pillar.
struct HaskellDiagramCard: View {
    let kind: HaskellDiagramKind
    var accent: Color = AppTheme.violet

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 6) {
                Image(systemName: "eye.fill")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(accent)
                Text("VISUAL MODEL · \(kind.title.uppercased())")
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .foregroundColor(accent)
                Spacer()
            }

            Group {
                switch kind {
                case .expressionEval:
                    expressionEvalDiagram
                case .consCells:
                    consCellsDiagram
                case .recursionTrace:
                    recursionTraceDiagram
                case .hofPipeline:
                    hofPipelineDiagram
                case .maybeBox:
                    maybeBoxDiagram
                case .functorMonad:
                    functorMonadDiagram
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(AppTheme.subtleSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(accent.opacity(0.22), lineWidth: 1.2)
                )
        )
    }

    // 1. Pure Function Pipeline
    private var expressionEvalDiagram: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                diagramPill("6", sub: "Int", bg: Color.white, border: AppTheme.violet)
                Image(systemName: "arrow.right")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(AppTheme.violet)
                VStack(spacing: 2) {
                    Text("double x = x * 2")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                    Text("Pure · No side effects")
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .foregroundColor(Color(hex: 0x5EEAD4))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(AppTheme.codeBg)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                Image(systemName: "arrow.right")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(AppTheme.mint)
                diagramPill("12", sub: "Int", bg: AppTheme.mint.opacity(0.14), border: AppTheme.mint)
            }
            .frame(maxWidth: .infinity)
            Text("Same input always maps to the exact same output—safe to reason about like algebra.")
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(AppTheme.textSecondary)
        }
    }

    // 2. Cons Cells Linked List
    private var consCellsDiagram: some View {
        VStack(alignment: .leading, spacing: 10) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    consNode("1", color: AppTheme.sky)
                    consArrow
                    consNode("2", color: AppTheme.sky)
                    consArrow
                    consNode("3", color: AppTheme.sky)
                    consArrow
                    Text("[]")
                        .font(.system(size: 14, weight: .heavy, design: .monospaced))
                        .foregroundColor(AppTheme.textPrimary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .stroke(AppTheme.border, style: StrokeStyle(lineWidth: 1.5, dash: [4]))
                        )
                }
                .padding(.vertical, 2)
            }
            Text("[1, 2, 3] is syntactic sugar for 1 : (2 : (3 : [])). Prepending at the head is O(1)!")
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(AppTheme.textSecondary)
        }
    }

    private func consNode(_ value: String, color: Color) -> some View {
        HStack(spacing: 0) {
            Text(value)
                .font(.system(size: 14, weight: .heavy, design: .monospaced))
                .foregroundColor(.white)
                .frame(width: 32, height: 34)
                .background(color)
            Text(":")
                .font(.system(size: 14, weight: .heavy, design: .monospaced))
                .foregroundColor(color)
                .frame(width: 24, height: 34)
                .background(Color.white)
        }
        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .stroke(color.opacity(0.6), lineWidth: 1.4)
        )
    }

    private var consArrow: some View {
        Image(systemName: "arrow.right")
            .font(.system(size: 11, weight: .bold))
            .foregroundColor(AppTheme.sky)
    }

    // 3. Recursion Trace
    private var recursionTraceDiagram: some View {
        VStack(alignment: .leading, spacing: 6) {
            traceRow(step: "1", expr: "fact 4", note: "4 * fact 3", highlight: false)
            traceRow(step: "2", expr: "fact 3", note: "3 * fact 2", highlight: false)
            traceRow(step: "3", expr: "fact 2", note: "2 * fact 1", highlight: false)
            traceRow(step: "Base", expr: "fact 0", note: "1  ==>  unwinds to 24", highlight: true)
        }
    }

    private func traceRow(step: String, expr: String, note: String, highlight: Bool) -> some View {
        HStack(spacing: 8) {
            Text(step)
                .font(.system(size: 10, weight: .heavy, design: .rounded))
                .foregroundColor(highlight ? .white : AppTheme.mintDeep)
                .padding(.horizontal, 7)
                .padding(.vertical, 3)
                .background(highlight ? AppTheme.mint : AppTheme.mint.opacity(0.16))
                .clipShape(Capsule())
            Text(expr)
                .font(.system(size: 12.5, weight: .bold, design: .monospaced))
                .foregroundColor(AppTheme.textPrimary)
            Image(systemName: "arrow.right")
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(AppTheme.textSecondary)
            Text(note)
                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                .foregroundColor(highlight ? AppTheme.mintDeep : AppTheme.textSecondary)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    // 4. Higher-Order Function Pipeline
    private var hofPipelineDiagram: some View {
        VStack(alignment: .leading, spacing: 8) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    pipeStage(label: "Input", value: "[1..6]", color: AppTheme.textPrimary)
                    pipeArrow
                    pipeStage(label: "filter even", value: "[2,4,6]", color: AppTheme.sky)
                    pipeArrow
                    pipeStage(label: "map (*2)", value: "[4,8,12]", color: AppTheme.amberDeep)
                    pipeArrow
                    pipeStage(label: "foldr (+) 0", value: "24", color: AppTheme.mintDeep)
                }
            }
            Text("Compose small pure transformations instead of mutating state inside a loop.")
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(AppTheme.textSecondary)
        }
    }

    private func pipeStage(label: String, value: String, color: Color) -> some View {
        VStack(spacing: 3) {
            Text(label)
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundColor(color)
            Text(value)
                .font(.system(size: 12.5, weight: .heavy, design: .monospaced))
                .foregroundColor(AppTheme.textPrimary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .stroke(color.opacity(0.35), lineWidth: 1.2)
        )
    }

    private var pipeArrow: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 11, weight: .bold))
            .foregroundColor(AppTheme.amberDeep)
    }

    // 5. Algebraic Data Type Box (Maybe a)
    private var maybeBoxDiagram: some View {
        HStack(spacing: 10) {
            VStack(spacing: 5) {
                Text("Just 42")
                    .font(.system(size: 14, weight: .heavy, design: .monospaced))
                    .foregroundColor(AppTheme.mintDeep)
                Text("Present Value")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundColor(AppTheme.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(AppTheme.mint, lineWidth: 1.6)
            )

            Text("|")
                .font(.system(size: 18, weight: .heavy, design: .monospaced))
                .foregroundColor(AppTheme.textSecondary)

            VStack(spacing: 5) {
                Text("Nothing")
                    .font(.system(size: 14, weight: .heavy, design: .monospaced))
                    .foregroundColor(AppTheme.coral)
                Text("Safe Absence")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundColor(AppTheme.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(AppTheme.coral.opacity(0.7), style: StrokeStyle(lineWidth: 1.6, dash: [5]))
            )
        }
    }

    // 6. Functor vs Monad
    private var functorMonadDiagram: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Text("<$>")
                    .font(.system(size: 12, weight: .heavy, design: .monospaced))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(AppTheme.sky)
                    .clipShape(Capsule())
                Text("fmap (+10) (Just 5)  ==>  Just 15")
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundColor(AppTheme.textPrimary)
                Spacer(minLength: 0)
            }
            .padding(9)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))

            HStack(spacing: 8) {
                Text(">>=")
                    .font(.system(size: 12, weight: .heavy, design: .monospaced))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(AppTheme.indigo)
                    .clipShape(Capsule())
                Text("Just 5 >>= safeDiv 10  ==>  Just 2")
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundColor(AppTheme.textPrimary)
                Spacer(minLength: 0)
            }
            .padding(9)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))

            Text("Functor lifts `a -> b` into a box; Monad chains `a -> m b` and flattens nested boxes.")
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(AppTheme.textSecondary)
        }
    }

    private func diagramPill(_ value: String, sub: String, bg: Color, border: Color) -> some View {
        VStack(spacing: 1) {
            Text(value)
                .font(.system(size: 15, weight: .heavy, design: .monospaced))
                .foregroundColor(AppTheme.textPrimary)
            Text(sub)
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundColor(border)
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 6)
        .background(bg)
        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .stroke(border, lineWidth: 1.5)
        )
    }
}
