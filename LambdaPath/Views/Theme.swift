import SwiftUI

extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

enum AppTheme {
    // Clean Light Atelier Surfaces
    static let canvas = Color(hex: 0xF6F6FB)
    static let card = Color.white
    static let subtleSurface = Color(hex: 0xEFEDF8)
    static let border = Color(hex: 0xE3E0F0)
    static let textPrimary = Color(hex: 0x191B2A)
    static let textSecondary = Color(hex: 0x626780)

    // Dark IDE Code Surfaces
    static let codeBg = Color(hex: 0x151824)
    static let codeHeaderBg = Color(hex: 0x1D2133)
    static let codeBorder = Color(hex: 0x2B3048)

    // Brand & Semantic Palette
    static let violet = Color(hex: 0x6C5CE7)
    static let violetDeep = Color(hex: 0x4E3EC2)
    static let indigo = Color(hex: 0x4F46E5)
    static let mint = Color(hex: 0x10B981)
    static let mintDeep = Color(hex: 0x059669)
    static let sky = Color(hex: 0x0EA5E9)
    static let skyDeep = Color(hex: 0x0284C7)
    static let amber = Color(hex: 0xF59E0B)
    static let amberDeep = Color(hex: 0xD97706)
    static let coral = Color(hex: 0xEF4444)
    static let coralDeep = Color(hex: 0xDC2626)

    // Code Syntax Highlight Colors (High-Contrast Dark Editor)
    static let synPlain = Color(hex: 0xE6E9F5)
    static let synKeyword = Color(hex: 0xC792EA)
    static let synType = Color(hex: 0x5EEAD4)
    static let synString = Color(hex: 0x86EFAC)
    static let synNumber = Color(hex: 0xFCD34D)
    static let synOperator = Color(hex: 0x38BDF8)
    static let synComment = Color(hex: 0x7A829E)
}

/// Tactile extruded button style for primary learning actions.
struct TactileButtonStyle: ButtonStyle {
    let fill: Color
    let shadow: Color
    var foreground: Color = .white
    var cornerRadius: CGFloat = 16
    var depth: CGFloat = 4

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .bold, design: .rounded))
            .foregroundColor(foreground)
            .padding(.vertical, 13)
            .padding(.horizontal, 18)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(shadow)
                        .offset(y: configuration.isPressed ? 1 : depth)
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(fill)
                        .offset(y: configuration.isPressed ? depth - 1 : 0)
                }
            )
            .padding(.bottom, depth)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct AtelierCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 20
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(AppTheme.card)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(AppTheme.border, lineWidth: 1.2)
                    )
                    .shadow(color: Color(hex: 0x1E1B4B).opacity(0.045), radius: 10, x: 0, y: 4)
            )
    }
}

extension View {
    func atelierCard(cornerRadius: CGFloat = 20, padding: CGFloat = 16) -> some View {
        modifier(AtelierCardModifier(cornerRadius: cornerRadius, padding: padding))
    }
}

/// Multi-line wrapping flow layout (iOS 16+ SwiftUI Layout protocol) for Code Builder & GHCi chips.
struct FlowChipLayout: Layout {
    var spacing: CGFloat = 8
    var lineSpacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? 320
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX > 0 && currentX + size.width > maxWidth {
                currentX = 0
                currentY += rowHeight + lineSpacing
                rowHeight = 0
            }
            currentX += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: maxWidth, height: currentY + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var currentX = bounds.minX
        var currentY = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX > bounds.minX && currentX + size.width > bounds.maxX {
                currentX = bounds.minX
                currentY += rowHeight + lineSpacing
                rowHeight = 0
            }
            subview.place(
                at: CGPoint(x: currentX, y: currentY),
                proposal: ProposedViewSize(width: size.width, height: size.height)
            )
            currentX += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

// MARK: - Haskell Syntax Highlighter & Code Block View

enum HaskellSyntaxHighlighter {
    private static let keywords: Set<String> = [
        "let", "in", "if", "then", "else", "case", "of", "where", "do",
        "data", "type", "newtype", "class", "instance", "deriving", "module", "import", "otherwise"
    ]

    static func highlight(_ code: String) -> AttributedString {
        var result = AttributedString()
        let lines = code.components(separatedBy: "\n")

        for (lineIdx, line) in lines.enumerated() {
            appendHighlightedLine(line, to: &result)
            if lineIdx < lines.count - 1 {
                result.append(AttributedString("\n"))
            }
        }
        return result
    }

    private static func append(_ text: String, color: Color, to target: inout AttributedString) {
        var part = AttributedString(text)
        part.foregroundColor = color
        target.append(part)
    }

    private static func appendHighlightedLine(_ line: String, to target: inout AttributedString) {
        let chars = Array(line)
        var i = 0

        while i < chars.count {
            let c = chars[i]

            // Line comment --
            if c == "-" && i + 1 < chars.count && chars[i + 1] == "-" {
                append(String(chars[i...]), color: AppTheme.synComment, to: &target)
                return
            }

            // String literal
            if c == "\"" {
                var j = i + 1
                while j < chars.count {
                    if chars[j] == "\\" && j + 1 < chars.count {
                        j += 2
                    } else if chars[j] == "\"" {
                        j += 1
                        break
                    } else {
                        j += 1
                    }
                }
                append(String(chars[i..<j]), color: AppTheme.synString, to: &target)
                i = j
                continue
            }

            // Char literal
            if c == "'" {
                var j = i + 1
                if j < chars.count && chars[j] == "\\" { j += 2 } else if j < chars.count { j += 1 }
                if j < chars.count && chars[j] == "'" {
                    j += 1
                    append(String(chars[i..<j]), color: AppTheme.synString, to: &target)
                    i = j
                    continue
                }
            }

            // Backtick infix
            if c == "`" {
                var j = i + 1
                while j < chars.count && chars[j] != "`" { j += 1 }
                if j < chars.count { j += 1 }
                append(String(chars[i..<j]), color: AppTheme.synOperator, to: &target)
                i = j
                continue
            }

            // Number
            if c.isNumber {
                var j = i
                while j < chars.count && (chars[j].isNumber || chars[j] == ".") {
                    if chars[j] == "." && j + 1 < chars.count && chars[j + 1] == "." { break }
                    j += 1
                }
                append(String(chars[i..<j]), color: AppTheme.synNumber, to: &target)
                i = j
                continue
            }

            // Identifier / Keyword / Type
            if c.isLetter || c == "_" {
                var j = i
                while j < chars.count && (chars[j].isLetter || chars[j].isNumber || chars[j] == "_" || chars[j] == "'") {
                    j += 1
                }
                let word = String(chars[i..<j])
                if keywords.contains(word) {
                    append(word, color: AppTheme.synKeyword, to: &target)
                } else if let first = word.first, first.isUppercase {
                    append(word, color: AppTheme.synType, to: &target)
                } else {
                    append(word, color: AppTheme.synPlain, to: &target)
                }
                i = j
                continue
            }

            // Operators
            if "+-*/:<>=|&$\\.^!".contains(c) {
                var j = i
                while j < chars.count && "+-*/:<>=|&$\\.^!".contains(chars[j]) {
                    j += 1
                }
                append(String(chars[i..<j]), color: AppTheme.synOperator, to: &target)
                i = j
                continue
            }

            append(String(c), color: AppTheme.synPlain, to: &target)
            i += 1
        }
    }
}

/// Dark IDE-styled syntax-highlighted Haskell code card with optional GHCi output & Try button.
struct HaskellCodeView: View {
    let code: String
    var title: String = "Haskell"
    var output: String? = nil
    var onTryInGhci: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                HStack(spacing: 5) {
                    Circle().fill(Color(hex: 0xFF5F56)).frame(width: 8, height: 8)
                    Circle().fill(Color(hex: 0xFFBD2E)).frame(width: 8, height: 8)
                    Circle().fill(Color(hex: 0x27C93F)).frame(width: 8, height: 8)
                }
                Text(title)
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundColor(AppTheme.synComment)
                Spacer()
                if let onTryInGhci = onTryInGhci {
                    Button(action: onTryInGhci) {
                        HStack(spacing: 4) {
                            Image(systemName: "play.fill")
                                .font(.system(size: 9, weight: .bold))
                            Text("Try in GHCi")
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                        }
                        .foregroundColor(Color(hex: 0x5EEAD4))
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(Color(hex: 0x5EEAD4).opacity(0.14))
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(AppTheme.codeHeaderBg)

            ScrollView(.horizontal, showsIndicators: false) {
                Text(HaskellSyntaxHighlighter.highlight(code))
                    .font(.system(size: 13.5, weight: .medium, design: .monospaced))
                    .lineSpacing(4)
                    .textSelection(.enabled)
                    .padding(12)
            }

            if let output = output, !output.isEmpty {
                Divider()
                    .background(AppTheme.codeBorder)
                HStack(alignment: .top, spacing: 6) {
                    Text("λ>")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(AppTheme.synKeyword)
                    Text(output)
                        .font(.system(size: 12.5, weight: .medium, design: .monospaced))
                        .foregroundColor(AppTheme.synType)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color(hex: 0x11131D))
            }
        }
        .background(AppTheme.codeBg)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(AppTheme.codeBorder, lineWidth: 1)
        )
    }
}
