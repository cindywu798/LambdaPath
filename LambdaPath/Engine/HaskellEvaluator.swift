import Foundation

/// Outcome of evaluating a single Mini-GHCi REPL line.
struct HaskellEvalOutput: Equatable {
    let output: String
    let typeAnnotation: String?
    let isError: Bool
}

enum HaskellEvalError: LocalizedError {
    case syntax(String)
    case runtime(String)
    case typeError(String)
    case stepLimitExceeded

    var errorDescription: String? {
        switch self {
        case .syntax(let msg): return "Parse error: \(msg)"
        case .runtime(let msg): return "Runtime error: \(msg)"
        case .typeError(let msg): return "Type error: \(msg)"
        case .stepLimitExceeded: return "Evaluation halted: step limit exceeded (possible infinite recursion)."
        }
    }
}

/// Pure-Swift Mini-GHCi interpreter supporting core Haskell syntax, currying,
/// operator sections, list comprehensions, lazy infinite streams, Maybe/Either,
/// Functor (<$>), Applicative (<*>), and Monad (>>=).
final class HaskellEvaluator {
    private var userBindings: [String: HSValue] = [:]
    private var stepCount = 0
    private let maxSteps = 12_000

    init() {}

    func resetBindings() {
        userBindings.removeAll()
    }

    /// Evaluates a single expression in a clean, stateless context (great for verifying challenges).
    static func evaluateStateless(_ input: String) -> HaskellEvalOutput {
        let engine = HaskellEvaluator()
        return engine.evaluate(input)
    }

    func evaluate(_ rawInput: String) -> HaskellEvalOutput {
        let normalized = rawInput
            .replacingOccurrences(of: "\u{201C}", with: "\"")
            .replacingOccurrences(of: "\u{201D}", with: "\"")
            .replacingOccurrences(of: "\u{2018}", with: "'")
            .replacingOccurrences(of: "\u{2019}", with: "'")
            .replacingOccurrences(of: "\u{2014}", with: "--")
            .replacingOccurrences(of: "\u{2013}", with: "-")
        let trimmed = normalized.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return HaskellEvalOutput(output: "", typeAnnotation: nil, isError: false)
        }

        if trimmed == ":help" || trimmed == ":h" {
            return HaskellEvalOutput(
                output: "Commands: :t <expr> (inspect type), :clear (reset session bindings), let x = ... (define binding)",
                typeAnnotation: nil,
                isError: false
            )
        }

        if trimmed == ":clear" || trimmed == ":reset" {
            resetBindings()
            return HaskellEvalOutput(output: "Session bindings cleared.", typeAnnotation: nil, isError: false)
        }

        if trimmed.hasPrefix(":t ") || trimmed.hasPrefix(":type ") {
            let exprStr = trimmed.hasPrefix(":type ")
                ? String(trimmed.dropFirst(6)).trimmingCharacters(in: .whitespaces)
                : String(trimmed.dropFirst(3)).trimmingCharacters(in: .whitespaces)
            return inspectType(exprStr)
        }

        stepCount = 0

        do {
            let tokens = try tokenize(trimmed)
            guard !tokens.isEmpty else {
                return HaskellEvalOutput(output: "", typeAnnotation: nil, isError: false)
            }

            // Support top-level REPL `let name params = body` (without `in`)
            if case .keyword("let") = tokens[0], !tokens.contains(.keyword("in")) {
                var parser = HSParser(tokens: tokens)
                _ = parser.advance() // consume `let`
                let binding = try parser.parseBinding()
                guard parser.isAtEnd else {
                    throw HaskellEvalError.syntax("Unexpected tokens after let binding.")
                }
                let env = makeBaseEnvironment()
                let value = try evalBinding(binding, in: env)
                userBindings[binding.name] = value
                let inferred = inferType(of: value)
                return HaskellEvalOutput(
                    output: "\(binding.name) = \(formatValue(value))",
                    typeAnnotation: inferred,
                    isError: false
                )
            }

            var parser = HSParser(tokens: tokens)
            let expr = try parser.parseExpr()
            guard parser.isAtEnd else {
                throw HaskellEvalError.syntax("Unexpected token '\(parser.peekDescription)' near end of expression.")
            }

            let env = makeBaseEnvironment()
            let value = try eval(expr, env: env)
            let formatted = formatValue(value)
            let inferred = inferType(of: value)
            return HaskellEvalOutput(output: formatted, typeAnnotation: inferred, isError: false)
        } catch let err as HaskellEvalError {
            return HaskellEvalOutput(output: err.localizedDescription, typeAnnotation: nil, isError: true)
        } catch {
            return HaskellEvalOutput(output: "Error: \(error.localizedDescription)", typeAnnotation: nil, isError: true)
        }
    }

    private func inspectType(_ exprStr: String) -> HaskellEvalOutput {
        let key = exprStr.trimmingCharacters(in: .whitespaces)
        if let known = Self.knownSignatures[key] {
            return HaskellEvalOutput(output: "\(key) :: \(known)", typeAnnotation: known, isError: false)
        }
        let result = evaluate(key)
        if result.isError {
            return result
        }
        let sig = result.typeAnnotation ?? "a"
        return HaskellEvalOutput(output: "\(key) :: \(sig)", typeAnnotation: sig, isError: false)
    }

    private static let knownSignatures: [String: String] = [
        "map": "(a -> b) -> [a] -> [b]",
        "filter": "(a -> Bool) -> [a] -> [a]",
        "foldr": "(a -> b -> b) -> b -> [a] -> b",
        "foldl": "(b -> a -> b) -> b -> [a] -> b",
        "(.)": "(b -> c) -> (a -> b) -> a -> c",
        "($)": "(a -> b) -> a -> b",
        "fst": "(a, b) -> a",
        "snd": "(a, b) -> b",
        "zip": "[a] -> [b] -> [(a, b)]",
        "zipWith": "(a -> b -> c) -> [a] -> [b] -> [c]",
        "head": "[a] -> a",
        "tail": "[a] -> [a]",
        "take": "Int -> [a] -> [a]",
        "drop": "Int -> [a] -> [a]",
        "length": "[a] -> Int",
        "reverse": "[a] -> [a]",
        "elem": "Eq a => a -> [a] -> Bool",
        "sum": "Num a => [a] -> a",
        "product": "Num a => [a] -> a",
        "id": "a -> a",
        "const": "a -> b -> a",
        "flip": "(a -> b -> c) -> b -> a -> c",
        "fmap": "Functor f => (a -> b) -> f a -> f b",
        "(<$>)": "Functor f => (a -> b) -> f a -> f b",
        "(<*>)": "Applicative f => f (a -> b) -> f a -> f b",
        "pure": "Applicative f => a -> f a",
        "(>>=)": "Monad m => m a -> (a -> m b) -> m b",
        "Just": "a -> Maybe a",
        "Nothing": "Maybe a",
        "Left": "e -> Either e a",
        "Right": "a -> Either e a",
        "fromMaybe": "a -> Maybe a -> a",
        "show": "Show a => a -> String",
        "(==)": "Eq a => a -> a -> Bool",
        "(+)": "Num a => a -> a -> a"
    ]

    // MARK: - Runtime Values

    private indirect enum HSValue {
        case int(Int)
        case double(Double)
        case bool(Bool)
        case char(Character)
        case string(String)
        case list([HSValue])
        case lazyRange(start: Int, step: Int)
        case tuple([HSValue])
        case maybeJust(HSValue)
        case maybeNothing
        case eitherLeft(HSValue)
        case eitherRight(HSValue)
        case closure(selfName: String?, param: String, body: HSExpr, env: [String: HSValue])
        case builtin(name: String, arity: Int, collected: [HSValue], impl: ([HSValue]) throws -> HSValue)
    }

    // MARK: - AST

    private struct HSBinding {
        let name: String
        let params: [String]
        let body: HSExpr
    }

    private enum HSComprehensionClause {
        case generator(String, HSExpr)
        case guardExpr(HSExpr)
    }

    private indirect enum HSExpr {
        case intLit(Int)
        case doubleLit(Double)
        case boolLit(Bool)
        case charLit(Character)
        case stringLit(String)
        case variable(String)
        case listLit([HSExpr])
        case range(start: HSExpr, next: HSExpr?, end: HSExpr?)
        case comprehension(output: HSExpr, clauses: [HSComprehensionClause])
        case tupleLit([HSExpr])
        case lambda(params: [String], body: HSExpr)
        case letIn(bindings: [HSBinding], body: HSExpr)
        case ifElse(cond: HSExpr, thenExpr: HSExpr, elseExpr: HSExpr)
        case apply(HSExpr, HSExpr)
        case binary(op: String, lhs: HSExpr, rhs: HSExpr)
        case unaryNeg(HSExpr)
        case leftSection(lhs: HSExpr, op: String)
        case rightSection(op: String, rhs: HSExpr)
        case opFunction(String)
    }

    // MARK: - Tokens & Lexer

    private enum HSToken: Equatable {
        case int(Int)
        case double(Double)
        case char(Character)
        case string(String)
        case ident(String)
        case upperIdent(String)
        case keyword(String)
        case op(String)
        case backtickIdent(String)
        case lParen, rParen
        case lBracket, rBracket
        case comma, bar, backslash, dotDot, semicolon
    }

    private static let keywords: Set<String> = ["let", "in", "if", "then", "else", "True", "False"]

    private func tokenize(_ input: String) throws -> [HSToken] {
        var tokens: [HSToken] = []
        let chars = Array(input)
        var i = 0

        while i < chars.count {
            let c = chars[i]

            if c.isWhitespace {
                i += 1
                continue
            }

            // Line comment --
            if c == "-" && i + 1 < chars.count && chars[i + 1] == "-" {
                while i < chars.count && chars[i] != "\n" {
                    i += 1
                }
                continue
            }

            // String literal
            if c == "\"" {
                i += 1
                var str = ""
                var closed = false
                while i < chars.count {
                    if chars[i] == "\\" && i + 1 < chars.count {
                        let next = chars[i + 1]
                        switch next {
                        case "n": str.append("\n")
                        case "t": str.append("\t")
                        case "\"": str.append("\"")
                        case "\\": str.append("\\")
                        default: str.append(next)
                        }
                        i += 2
                    } else if chars[i] == "\"" {
                        closed = true
                        i += 1
                        break
                    } else {
                        str.append(chars[i])
                        i += 1
                    }
                }
                guard closed else {
                    throw HaskellEvalError.syntax("Unterminated string literal.")
                }
                tokens.append(.string(str))
                continue
            }

            // Char literal
            if c == "'" {
                if i + 2 < chars.count && chars[i + 2] == "'" {
                    tokens.append(.char(chars[i + 1]))
                    i += 3
                    continue
                } else if i + 3 < chars.count && chars[i + 1] == "\\" && chars[i + 3] == "'" {
                    let esc = chars[i + 2]
                    let ch: Character = esc == "n" ? "\n" : (esc == "t" ? "\t" : esc)
                    tokens.append(.char(ch))
                    i += 4
                    continue
                } else {
                    throw HaskellEvalError.syntax("Invalid character literal.")
                }
            }

            // Backtick infix identifier like `div`
            if c == "`" {
                i += 1
                var name = ""
                while i < chars.count && chars[i] != "`" {
                    name.append(chars[i])
                    i += 1
                }
                guard i < chars.count && chars[i] == "`" && !name.isEmpty else {
                    throw HaskellEvalError.syntax("Unterminated backtick infix function.")
                }
                i += 1
                tokens.append(.backtickIdent(name))
                continue
            }

            // Numbers
            if c.isNumber {
                var numStr = ""
                var hasDot = false
                while i < chars.count && chars[i].isNumber {
                    numStr.append(chars[i])
                    i += 1
                }
                if i + 1 < chars.count && chars[i] == "." && chars[i + 1].isNumber {
                    hasDot = true
                    numStr.append(".")
                    i += 1
                    while i < chars.count && chars[i].isNumber {
                        numStr.append(chars[i])
                        i += 1
                    }
                }
                if hasDot, let d = Double(numStr) {
                    tokens.append(.double(d))
                } else if let n = Int(numStr) {
                    tokens.append(.int(n))
                } else {
                    throw HaskellEvalError.syntax("Invalid number '\(numStr)'.")
                }
                continue
            }

            // Identifiers & Keywords
            if c.isLetter || c == "_" {
                var ident = ""
                while i < chars.count && (chars[i].isLetter || chars[i].isNumber || chars[i] == "_" || chars[i] == "'") {
                    ident.append(chars[i])
                    i += 1
                }
                if Self.keywords.contains(ident) {
                    tokens.append(.keyword(ident))
                } else if let first = ident.first, first.isUppercase {
                    tokens.append(.upperIdent(ident))
                } else {
                    tokens.append(.ident(ident))
                }
                continue
            }

            // Punctuation
            switch c {
            case "(": tokens.append(.lParen); i += 1; continue
            case ")": tokens.append(.rParen); i += 1; continue
            case "[": tokens.append(.lBracket); i += 1; continue
            case "]": tokens.append(.rBracket); i += 1; continue
            case ",": tokens.append(.comma); i += 1; continue
            case "\\": tokens.append(.backslash); i += 1; continue
            case ";": tokens.append(.semicolon); i += 1; continue
            default: break
            }

            // Multi-char operators (longest match first)
            let threeChar = i + 2 < chars.count ? String(chars[i...(i + 2)]) : ""
            if threeChar == "<$>" || threeChar == "<*>" || threeChar == ">>=" {
                tokens.append(.op(threeChar))
                i += 3
                continue
            }

            let twoChar = i + 1 < chars.count ? String(chars[i...(i + 1)]) : ""
            if twoChar == ".." {
                tokens.append(.dotDot)
                i += 2
                continue
            }
            if ["->", "<-", "++", "==", "/=", "<=", ">=", "&&", "||", ">>", "::"].contains(twoChar) {
                tokens.append(.op(twoChar))
                i += 2
                continue
            }

            if c == "|" {
                tokens.append(.bar)
                i += 1
                continue
            }

            if "+-*/^:<>=.$".contains(c) {
                tokens.append(.op(String(c)))
                i += 1
                continue
            }

            throw HaskellEvalError.syntax("Unexpected character '\(c)'.")
        }

        return tokens
    }

    // MARK: - Recursive-Descent Parser

    private struct HSParser {
        let tokens: [HSToken]
        var index: Int = 0

        var isAtEnd: Bool { index >= tokens.count }
        var current: HSToken? { isAtEnd ? nil : tokens[index] }
        var peekDescription: String {
            guard let t = current else { return "EOF" }
            return "\(t)"
        }

        @discardableResult
        mutating func advance() -> HSToken {
            let t = tokens[index]
            index += 1
            return t
        }

        mutating func match(_ expected: HSToken) -> Bool {
            if current == expected {
                index += 1
                return true
            }
            return false
        }

        mutating func expect(_ expected: HSToken, message: String) throws {
            guard match(expected) else {
                throw HaskellEvalError.syntax(message)
            }
        }

        mutating func parseExpr() throws -> HSExpr {
            if case .keyword("let") = current {
                return try parseLetIn()
            }
            if case .keyword("if") = current {
                return try parseIfElse()
            }
            if case .backslash = current {
                return try parseLambda()
            }
            return try parseDollar()
        }

        mutating func parseBinding() throws -> HSBinding {
            guard case .ident(let name) = current else {
                throw HaskellEvalError.syntax("Expected an identifier name after 'let'.")
            }
            _ = advance()
            var params: [String] = []
            while case .ident(let p) = current {
                params.append(p)
                _ = advance()
            }
            try expect(.op("="), message: "Expected '=' in let binding for '\(name)'.")
            let body = try parseExpr()
            return HSBinding(name: name, params: params, body: body)
        }

        mutating func parseLetIn() throws -> HSExpr {
            _ = advance() // consume `let`
            var bindings: [HSBinding] = []
            bindings.append(try parseBinding())
            while match(.semicolon) {
                if case .keyword("in") = current { break }
                bindings.append(try parseBinding())
            }
            try expect(.keyword("in"), message: "Expected 'in' to complete `let ... in ...` expression.")
            let body = try parseExpr()
            return .letIn(bindings: bindings, body: body)
        }

        mutating func parseIfElse() throws -> HSExpr {
            _ = advance() // consume `if`
            let cond = try parseExpr()
            try expect(.keyword("then"), message: "Expected 'then' in `if` expression.")
            let thenExpr = try parseExpr()
            try expect(.keyword("else"), message: "Expected 'else' in `if` expression (Haskell requires an `else` branch).")
            let elseExpr = try parseExpr()
            return .ifElse(cond: cond, thenExpr: thenExpr, elseExpr: elseExpr)
        }

        mutating func parseLambda() throws -> HSExpr {
            _ = advance() // consume `\`
            var params: [String] = []
            while case .ident(let p) = current {
                params.append(p)
                _ = advance()
            }
            guard !params.isEmpty else {
                throw HaskellEvalError.syntax("Lambda requires at least one parameter before '->'.")
            }
            try expect(.op("->"), message: "Expected '->' in lambda expression.")
            let body = try parseExpr()
            return .lambda(params: params, body: body)
        }

        private var nextIsRParen: Bool {
            index + 1 < tokens.count && tokens[index + 1] == .rParen
        }

        // Level 0: $ (right-associative)
        mutating func parseDollar() throws -> HSExpr {
            let lhs = try parseMonadBind()
            if !nextIsRParen && match(.op("$")) {
                let rhs = try parseExpr()
                return .binary(op: "$", lhs: lhs, rhs: rhs)
            }
            return lhs
        }

        // Level 1: >>= and >> (left-associative)
        mutating func parseMonadBind() throws -> HSExpr {
            var lhs = try parseOr()
            while !nextIsRParen, let tok = current, tok == .op(">>=") || tok == .op(">>") {
                _ = advance()
                let op = tok == .op(">>=") ? ">>=" : ">>"
                let rhs = try parseOr()
                lhs = .binary(op: op, lhs: lhs, rhs: rhs)
            }
            return lhs
        }

        // Level 2: || (right-associative)
        mutating func parseOr() throws -> HSExpr {
            let lhs = try parseAnd()
            if !nextIsRParen && match(.op("||")) {
                let rhs = try parseOr()
                return .binary(op: "||", lhs: lhs, rhs: rhs)
            }
            return lhs
        }

        // Level 3: && (right-associative)
        mutating func parseAnd() throws -> HSExpr {
            let lhs = try parseComparisonAndApplicative()
            if !nextIsRParen && match(.op("&&")) {
                let rhs = try parseAnd()
                return .binary(op: "&&", lhs: lhs, rhs: rhs)
            }
            return lhs
        }

        // Level 4: ==, /=, <, <=, >, >=, <$>, <*> (left-associative)
        mutating func parseComparisonAndApplicative() throws -> HSExpr {
            var lhs = try parseConsAppend()
            let ops: Set<String> = ["==", "/=", "<", "<=", ">", ">=", "<$>", "<*>"]
            while !nextIsRParen, case .op(let op) = current, ops.contains(op) {
                _ = advance()
                let rhs = try parseConsAppend()
                lhs = .binary(op: op, lhs: lhs, rhs: rhs)
            }
            return lhs
        }

        // Level 5: : and ++ (right-associative)
        mutating func parseConsAppend() throws -> HSExpr {
            let lhs = try parseAdditive()
            if !nextIsRParen, case .op(let op) = current, (op == ":" || op == "++") {
                _ = advance()
                let rhs = try parseConsAppend()
                return .binary(op: op, lhs: lhs, rhs: rhs)
            }
            return lhs
        }

        // Level 6: +, - (left-associative)
        mutating func parseAdditive() throws -> HSExpr {
            var lhs = try parseMultiplicative()
            while !nextIsRParen, case .op(let op) = current, (op == "+" || op == "-") {
                _ = advance()
                let rhs = try parseMultiplicative()
                lhs = .binary(op: op, lhs: lhs, rhs: rhs)
            }
            return lhs
        }

        // Level 7: *, /, `div`, `mod`, or any backtick infix function (left-associative)
        mutating func parseMultiplicative() throws -> HSExpr {
            var lhs = try parsePower()
            while true {
                if !nextIsRParen, case .op(let op) = current, (op == "*" || op == "/") {
                    _ = advance()
                    let rhs = try parsePower()
                    lhs = .binary(op: op, lhs: lhs, rhs: rhs)
                } else if !nextIsRParen, case .backtickIdent(let fnName) = current {
                    _ = advance()
                    let rhs = try parsePower()
                    lhs = .apply(.apply(.variable(fnName), lhs), rhs)
                } else {
                    break
                }
            }
            return lhs
        }

        // Level 8: ^ (right-associative)
        mutating func parsePower() throws -> HSExpr {
            let lhs = try parseComposition()
            if !nextIsRParen && match(.op("^")) {
                let rhs = try parsePower()
                return .binary(op: "^", lhs: lhs, rhs: rhs)
            }
            return lhs
        }

        // Level 9: . (right-associative)
        mutating func parseComposition() throws -> HSExpr {
            let lhs = try parseUnaryAndApply()
            if !nextIsRParen && match(.op(".")) {
                let rhs = try parseComposition()
                return .binary(op: ".", lhs: lhs, rhs: rhs)
            }
            return lhs
        }

        // Level 10: Unary minus and left-associative function application
        mutating func parseUnaryAndApply() throws -> HSExpr {
            if match(.op("-")) {
                let target = try parseUnaryAndApply()
                return .unaryNeg(target)
            }
            var expr = try parseAtom()
            while canStartAtom(current) {
                let arg = try parseAtom()
                expr = .apply(expr, arg)
            }
            return expr
        }

        private func canStartAtom(_ tok: HSToken?) -> Bool {
            guard let tok = tok else { return false }
            switch tok {
            case .int, .double, .char, .string, .ident, .upperIdent, .lParen, .lBracket:
                return true
            case .keyword("True"), .keyword("False"):
                return true
            default:
                return false
            }
        }

        private static let sectionableOps: Set<String> = [
            "+", "-", "*", "/", "^", ":", "++", "==", "/=", "<", "<=", ">", ">=", "&&", "||", ".", "$", "<$>", "<*>", ">>="
        ]

        mutating func parseAtom() throws -> HSExpr {
            guard let tok = current else {
                throw HaskellEvalError.syntax("Unexpected end of expression.")
            }

            switch tok {
            case .int(let n):
                _ = advance()
                return .intLit(n)
            case .double(let d):
                _ = advance()
                return .doubleLit(d)
            case .char(let c):
                _ = advance()
                return .charLit(c)
            case .string(let s):
                _ = advance()
                return .stringLit(s)
            case .keyword("True"):
                _ = advance()
                return .boolLit(true)
            case .keyword("False"):
                _ = advance()
                return .boolLit(false)
            case .ident(let name), .upperIdent(let name):
                _ = advance()
                return .variable(name)
            case .lParen:
                return try parseParenGroup()
            case .lBracket:
                return try parseListOrRangeOrComprehension()
            default:
                throw HaskellEvalError.syntax("Unexpected token '\(tok)' where a value was expected.")
            }
        }

        mutating func parseParenGroup() throws -> HSExpr {
            _ = advance() // consume `(`

            // Empty unit tuple ()
            if match(.rParen) {
                return .tupleLit([])
            }

            // Operator as prefix function (+) or right section (+10), (*2), (> 3), (++ "!")
            // Note: (-x) is unary minus negation, NOT a right section!
            if case .op(let op) = current, Self.sectionableOps.contains(op) {
                if index + 1 < tokens.count && tokens[index + 1] == .rParen {
                    _ = advance() // op
                    _ = advance() // )
                    return .opFunction(op)
                }
                if op != "-" {
                    _ = advance() // op
                    let rhs = try parseExpr()
                    try expect(.rParen, message: "Expected ')' after operator section.")
                    return .rightSection(op: op, rhs: rhs)
                }
            }

            // Parse first expression inside parens
            let first = try parseExpr()

            // Left operator section: (10 -), (2 *), ("Hi " ++)
            if case .op(let op) = current, Self.sectionableOps.contains(op),
               index + 1 < tokens.count && tokens[index + 1] == .rParen {
                _ = advance() // op
                _ = advance() // )
                return .leftSection(lhs: first, op: op)
            }

            // Tuple: (a, b, ...)
            if match(.comma) {
                var elems = [first]
                elems.append(try parseExpr())
                while match(.comma) {
                    elems.append(try parseExpr())
                }
                try expect(.rParen, message: "Expected ')' to close tuple.")
                return .tupleLit(elems)
            }

            try expect(.rParen, message: "Expected ')' to close parenthesized expression.")
            return first
        }

        mutating func parseListOrRangeOrComprehension() throws -> HSExpr {
            _ = advance() // consume `[`
            if match(.rBracket) {
                return .listLit([])
            }

            let first = try parseExpr()

            // List comprehension: [expr | clause1, clause2, ...]
            if match(.bar) {
                var clauses: [HSComprehensionClause] = []
                repeat {
                    if case .ident(let varName) = current,
                       index + 1 < tokens.count && tokens[index + 1] == .op("<-") {
                        _ = advance() // varName
                        _ = advance() // <-
                        let listExpr = try parseExpr()
                        clauses.append(.generator(varName, listExpr))
                    } else {
                        let predExpr = try parseExpr()
                        clauses.append(.guardExpr(predExpr))
                    }
                } while match(.comma)
                try expect(.rBracket, message: "Expected ']' to close list comprehension.")
                return .comprehension(output: first, clauses: clauses)
            }

            // Range without step: [start .. end] or [start ..]
            if match(.dotDot) {
                if match(.rBracket) {
                    return .range(start: first, next: nil, end: nil)
                }
                let endExpr = try parseExpr()
                try expect(.rBracket, message: "Expected ']' after range upper bound.")
                return .range(start: first, next: nil, end: endExpr)
            }

            // Comma-separated list OR stepped range [a, b .. end] / [a, b ..]
            if match(.comma) {
                let second = try parseExpr()
                if match(.dotDot) {
                    if match(.rBracket) {
                        return .range(start: first, next: second, end: nil)
                    }
                    let endExpr = try parseExpr()
                    try expect(.rBracket, message: "Expected ']' after stepped range upper bound.")
                    return .range(start: first, next: second, end: endExpr)
                }

                var items = [first, second]
                while match(.comma) {
                    items.append(try parseExpr())
                }
                try expect(.rBracket, message: "Expected ']' to close list.")
                return .listLit(items)
            }

            try expect(.rBracket, message: "Expected ']' to close singleton list.")
            return .listLit([first])
        }
    }

    // MARK: - Evaluator Core

    private func tick() throws {
        stepCount += 1
        if stepCount > maxSteps {
            throw HaskellEvalError.stepLimitExceeded
        }
    }

    private func evalBinding(_ binding: HSBinding, in env: [String: HSValue]) throws -> HSValue {
        if binding.params.isEmpty {
            return try eval(binding.body, env: env)
        }
        return makeLambda(params: binding.params, body: binding.body, env: env, selfName: binding.name)
    }

    private func makeLambda(params: [String], body: HSExpr, env: [String: HSValue], selfName: String? = nil) -> HSValue {
        guard let first = params.first else {
            return .tuple([])
        }
        if params.count == 1 {
            return .closure(selfName: selfName, param: first, body: body, env: env)
        }
        let rest = Array(params.dropFirst())
        return .closure(selfName: selfName, param: first, body: .lambda(params: rest, body: body), env: env)
    }

    private func eval(_ expr: HSExpr, env: [String: HSValue]) throws -> HSValue {
        try tick()

        switch expr {
        case .intLit(let n):
            return .int(n)
        case .doubleLit(let d):
            return .double(d)
        case .boolLit(let b):
            return .bool(b)
        case .charLit(let c):
            return .char(c)
        case .stringLit(let s):
            return .string(s)
        case .variable(let name):
            if let val = env[name] {
                return val
            }
            throw HaskellEvalError.runtime("Variable not in scope: '\(name)'")
        case .listLit(let exprs):
            let vals = try exprs.map { try eval($0, env: env) }
            return normalizeCharList(vals)
        case .range(let startExpr, let nextExpr, let endExpr):
            let startVal = try eval(startExpr, env: env)
            guard case .int(let s) = startVal else {
                throw HaskellEvalError.typeError("Range bounds must be Int values.")
            }
            let step: Int
            if let nextExpr = nextExpr {
                guard case .int(let n) = try eval(nextExpr, env: env) else {
                    throw HaskellEvalError.typeError("Range step must be an Int.")
                }
                step = n - s
            } else {
                step = 1
            }
            if let endExpr = endExpr {
                guard case .int(let e) = try eval(endExpr, env: env) else {
                    throw HaskellEvalError.typeError("Range upper bound must be an Int.")
                }
                if step == 0 {
                    throw HaskellEvalError.runtime("Range step cannot be 0.")
                }
                var out: [HSValue] = []
                var cur = s
                while (step > 0 ? cur <= e : cur >= e) {
                    out.append(.int(cur))
                    if out.count > 1000 {
                        throw HaskellEvalError.runtime("Finite range exceeded 1000 elements.")
                    }
                    cur += step
                }
                return .list(out)
            } else {
                return .lazyRange(start: s, step: step)
            }
        case .comprehension(let outputExpr, let clauses):
            let results = try evalComprehension(outputExpr: outputExpr, clauses: clauses, idx: 0, env: env)
            return normalizeCharList(results)
        case .tupleLit(let exprs):
            return .tuple(try exprs.map { try eval($0, env: env) })
        case .lambda(let params, let body):
            return makeLambda(params: params, body: body, env: env)
        case .letIn(let bindings, let body):
            var localEnv = env
            for b in bindings {
                let val = try evalBinding(b, in: localEnv)
                localEnv[b.name] = val
            }
            return try eval(body, env: localEnv)
        case .ifElse(let cond, let thenExpr, let elseExpr):
            let condVal = try eval(cond, env: env)
            guard case .bool(let flag) = condVal else {
                throw HaskellEvalError.typeError("Condition in `if` must be a Bool.")
            }
            return try eval(flag ? thenExpr : elseExpr, env: env)
        case .apply(let fnExpr, let argExpr):
            let fnVal = try eval(fnExpr, env: env)
            let argVal = try eval(argExpr, env: env)
            return try applyFunction(fnVal, to: argVal)
        case .unaryNeg(let inner):
            let val = try eval(inner, env: env)
            switch val {
            case .int(let n): return .int(-n)
            case .double(let d): return .double(-d)
            default: throw HaskellEvalError.typeError("Unary '-' requires a numeric value.")
            }
        case .binary(let op, let lhsExpr, let rhsExpr):
            if op == "&&" {
                let lv = try eval(lhsExpr, env: env)
                guard case .bool(let lb) = lv else { throw HaskellEvalError.typeError("'&&' expects Bool.") }
                if !lb { return .bool(false) }
                let rv = try eval(rhsExpr, env: env)
                guard case .bool(let rb) = rv else { throw HaskellEvalError.typeError("'&&' expects Bool.") }
                return .bool(rb)
            }
            if op == "||" {
                let lv = try eval(lhsExpr, env: env)
                guard case .bool(let lb) = lv else { throw HaskellEvalError.typeError("'||' expects Bool.") }
                if lb { return .bool(true) }
                let rv = try eval(rhsExpr, env: env)
                guard case .bool(let rb) = rv else { throw HaskellEvalError.typeError("'||' expects Bool.") }
                return .bool(rb)
            }
            let lv = try eval(lhsExpr, env: env)
            let rv = try eval(rhsExpr, env: env)
            return try evalBinaryOp(op, lv, rv)
        case .opFunction(let op):
            return makeOperatorFunction(op)
        case .leftSection(let lhsExpr, let op):
            let lv = try eval(lhsExpr, env: env)
            return .builtin(name: "(\(formatValue(lv)) \(op))", arity: 1, collected: []) { args in
                try self.evalBinaryOp(op, lv, args[0])
            }
        case .rightSection(let op, let rhsExpr):
            let rv = try eval(rhsExpr, env: env)
            return .builtin(name: "(\(op) \(formatValue(rv)))", arity: 1, collected: []) { args in
                try self.evalBinaryOp(op, args[0], rv)
            }
        }
    }

    private func evalComprehension(
        outputExpr: HSExpr,
        clauses: [HSComprehensionClause],
        idx: Int,
        env: [String: HSValue]
    ) throws -> [HSValue] {
        try tick()
        if idx >= clauses.count {
            return [try eval(outputExpr, env: env)]
        }

        switch clauses[idx] {
        case .generator(let name, let listExpr):
            let src = try eval(listExpr, env: env)
            let items = try asFiniteElements(src, context: "list comprehension generator")
            var acc: [HSValue] = []
            for item in items {
                var nextEnv = env
                nextEnv[name] = item
                acc.append(contentsOf: try evalComprehension(outputExpr: outputExpr, clauses: clauses, idx: idx + 1, env: nextEnv))
            }
            return acc
        case .guardExpr(let predExpr):
            let cond = try eval(predExpr, env: env)
            guard case .bool(let keep) = cond else {
                throw HaskellEvalError.typeError("Comprehension guard must evaluate to Bool.")
            }
            if keep {
                return try evalComprehension(outputExpr: outputExpr, clauses: clauses, idx: idx + 1, env: env)
            }
            return []
        }
    }

    private func applyFunction(_ fn: HSValue, to arg: HSValue) throws -> HSValue {
        try tick()
        switch fn {
        case .closure(let selfName, let param, let body, var env):
            if let selfName = selfName {
                env[selfName] = fn
            }
            env[param] = arg
            return try eval(body, env: env)
        case .builtin(let name, let arity, var collected, let impl):
            collected.append(arg)
            if collected.count == arity {
                return try impl(collected)
            } else {
                return .builtin(name: name, arity: arity, collected: collected, impl: impl)
            }
        default:
            throw HaskellEvalError.typeError("Cannot apply non-function value '\(formatValue(fn))' to '\(formatValue(arg))'.")
        }
    }

    private func makeOperatorFunction(_ op: String) -> HSValue {
        .builtin(name: "(\(op))", arity: 2, collected: []) { args in
            try self.evalBinaryOp(op, args[0], args[1])
        }
    }

    private func evalBinaryOp(_ op: String, _ lhs: HSValue, _ rhs: HSValue) throws -> HSValue {
        switch op {
        case "$":
            return try applyFunction(lhs, to: rhs)
        case ".":
            return .builtin(name: "(f . g)", arity: 1, collected: []) { args in
                let inner = try self.applyFunction(rhs, to: args[0])
                return try self.applyFunction(lhs, to: inner)
            }
        case "+":
            return try numericOp(lhs, rhs, intOp: +, doubleOp: +)
        case "-":
            return try numericOp(lhs, rhs, intOp: -, doubleOp: -)
        case "*":
            return try numericOp(lhs, rhs, intOp: *, doubleOp: *)
        case "/":
            let a = try asDouble(lhs)
            let b = try asDouble(rhs)
            guard b != 0 else { throw HaskellEvalError.runtime("Division by zero.") }
            return .double(a / b)
        case "^":
            guard case .int(let e) = rhs, e >= 0 else {
                throw HaskellEvalError.typeError("Exponent '^' expects a non-negative Int exponent.")
            }
            switch lhs {
            case .int(let base):
                return .int(Int(pow(Double(base), Double(e))))
            case .double(let base):
                return .double(pow(base, Double(e)))
            default:
                throw HaskellEvalError.typeError("'^' requires a numeric base.")
            }
        case ":":
            switch rhs {
            case .string(let s):
                guard case .char(let ch) = lhs else {
                    throw HaskellEvalError.typeError("Cannot cons non-Char onto String.")
                }
                return .string(String(ch) + s)
            case .list(let arr):
                return normalizeCharList([lhs] + arr)
            default:
                throw HaskellEvalError.typeError("Second argument to ':' must be a list.")
            }
        case "++":
            if case .string(let a) = lhs, case .string(let b) = rhs {
                return .string(a + b)
            }
            let a = try asFiniteElements(lhs, context: "'++'")
            let b = try asFiniteElements(rhs, context: "'++'")
            return normalizeCharList(a + b)
        case "==":
            return .bool(try valuesEqual(lhs, rhs))
        case "/=":
            return .bool(!(try valuesEqual(lhs, rhs)))
        case "<":
            return .bool(try compareValues(lhs, rhs) < 0)
        case "<=":
            return .bool(try compareValues(lhs, rhs) <= 0)
        case ">":
            return .bool(try compareValues(lhs, rhs) > 0)
        case ">=":
            return .bool(try compareValues(lhs, rhs) >= 0)
        case "&&":
            guard case .bool(let a) = lhs, case .bool(let b) = rhs else {
                throw HaskellEvalError.typeError("'&&' requires Bool values.")
            }
            return .bool(a && b)
        case "||":
            guard case .bool(let a) = lhs, case .bool(let b) = rhs else {
                throw HaskellEvalError.typeError("'||' requires Bool values.")
            }
            return .bool(a || b)
        case "<$>":
            return try evalFmap(fn: lhs, container: rhs)
        case "<*>":
            return try evalApplicative(fnContainer: lhs, valContainer: rhs)
        case ">>=":
            return try evalBind(monad: lhs, fn: rhs)
        case ">>":
            return try evalBind(monad: lhs, fn: .builtin(name: "const", arity: 1, collected: []) { _ in rhs })
        default:
            throw HaskellEvalError.runtime("Unsupported operator '\(op)'.")
        }
    }

    private func evalFmap(fn: HSValue, container: HSValue) throws -> HSValue {
        switch container {
        case .maybeNothing:
            return .maybeNothing
        case .maybeJust(let inner):
            return .maybeJust(try applyFunction(fn, to: inner))
        case .eitherLeft(let err):
            return .eitherLeft(err)
        case .eitherRight(let val):
            return .eitherRight(try applyFunction(fn, to: val))
        case .list(let items):
            return normalizeCharList(try items.map { try applyFunction(fn, to: $0) })
        case .string(let s):
            let mapped = try s.map { try applyFunction(fn, to: .char($0)) }
            return normalizeCharList(mapped)
        default:
            throw HaskellEvalError.typeError("fmap / <$> requires a Functor (Maybe, Either, or List).")
        }
    }

    private func evalApplicative(fnContainer: HSValue, valContainer: HSValue) throws -> HSValue {
        switch (fnContainer, valContainer) {
        case (.maybeNothing, _), (_, .maybeNothing):
            return .maybeNothing
        case (.maybeJust(let fn), .maybeJust(let val)):
            return .maybeJust(try applyFunction(fn, to: val))
        case (.eitherLeft(let e), _):
            return .eitherLeft(e)
        case (.eitherRight, .eitherLeft(let e)):
            return .eitherLeft(e)
        case (.eitherRight(let fn), .eitherRight(let val)):
            return .eitherRight(try applyFunction(fn, to: val))
        case (.list(let fns), .list(let vals)):
            var out: [HSValue] = []
            for f in fns {
                for v in vals {
                    out.append(try applyFunction(f, to: v))
                }
            }
            return normalizeCharList(out)
        default:
            throw HaskellEvalError.typeError("'<*>' expects matching Applicative containers (Maybe, Either, or List).")
        }
    }

    private func evalBind(monad: HSValue, fn: HSValue) throws -> HSValue {
        switch monad {
        case .maybeNothing:
            return .maybeNothing
        case .maybeJust(let val):
            let res = try applyFunction(fn, to: val)
            switch res {
            case .maybeNothing, .maybeJust:
                return res
            default:
                throw HaskellEvalError.typeError("Function passed to Maybe (>>=) must return a Maybe.")
            }
        case .eitherLeft(let e):
            return .eitherLeft(e)
        case .eitherRight(let val):
            let res = try applyFunction(fn, to: val)
            switch res {
            case .eitherLeft, .eitherRight:
                return res
            default:
                throw HaskellEvalError.typeError("Function passed to Either (>>=) must return an Either.")
            }
        case .list(let items):
            var out: [HSValue] = []
            for item in items {
                let sub = try applyFunction(fn, to: item)
                let subElems = try asFiniteElements(sub, context: "list (>>=)")
                out.append(contentsOf: subElems)
            }
            return normalizeCharList(out)
        default:
            throw HaskellEvalError.typeError("'(>>=)' requires a Monad (Maybe, Either, or List).")
        }
    }

    // MARK: - Prelude Built-ins

    private func makeBaseEnvironment() -> [String: HSValue] {
        var env: [String: HSValue] = [
            "pi": .double(Double.pi),
            "otherwise": .bool(true),
            "Nothing": .maybeNothing,
            "Just": .builtin(name: "Just", arity: 1, collected: []) { .maybeJust($0[0]) },
            "Left": .builtin(name: "Left", arity: 1, collected: []) { .eitherLeft($0[0]) },
            "Right": .builtin(name: "Right", arity: 1, collected: []) { .eitherRight($0[0]) },
            "pure": .builtin(name: "pure", arity: 1, collected: []) { .maybeJust($0[0]) },
            "id": .builtin(name: "id", arity: 1, collected: []) { $0[0] },
            "const": .builtin(name: "const", arity: 2, collected: []) { $0[0] },
            "flip": .builtin(name: "flip", arity: 3, collected: []) { args in
                let step1 = try self.applyFunction(args[0], to: args[2])
                return try self.applyFunction(step1, to: args[1])
            },
            "not": .builtin(name: "not", arity: 1, collected: []) { args in
                guard case .bool(let b) = args[0] else { throw HaskellEvalError.typeError("'not' expects Bool.") }
                return .bool(!b)
            },
            "even": .builtin(name: "even", arity: 1, collected: []) { args in
                guard case .int(let n) = args[0] else { throw HaskellEvalError.typeError("'even' expects Int.") }
                return .bool(n % 2 == 0)
            },
            "odd": .builtin(name: "odd", arity: 1, collected: []) { args in
                guard case .int(let n) = args[0] else { throw HaskellEvalError.typeError("'odd' expects Int.") }
                return .bool(n % 2 != 0)
            },
            "abs": .builtin(name: "abs", arity: 1, collected: []) { args in
                switch args[0] {
                case .int(let n): return .int(Swift.abs(n))
                case .double(let d): return .double(Swift.abs(d))
                default: throw HaskellEvalError.typeError("'abs' expects a number.")
                }
            },
            "negate": .builtin(name: "negate", arity: 1, collected: []) { args in
                switch args[0] {
                case .int(let n): return .int(-n)
                case .double(let d): return .double(-d)
                default: throw HaskellEvalError.typeError("'negate' expects a number.")
                }
            },
            "succ": .builtin(name: "succ", arity: 1, collected: []) { args in
                guard case .int(let n) = args[0] else { throw HaskellEvalError.typeError("'succ' expects Int.") }
                return .int(n + 1)
            },
            "pred": .builtin(name: "pred", arity: 1, collected: []) { args in
                guard case .int(let n) = args[0] else { throw HaskellEvalError.typeError("'pred' expects Int.") }
                return .int(n - 1)
            },
            "subtract": .builtin(name: "subtract", arity: 2, collected: []) { args in
                try self.numericOp(args[1], args[0], intOp: -, doubleOp: -)
            },
            "div": .builtin(name: "div", arity: 2, collected: []) { args in
                guard case .int(let a) = args[0], case .int(let b) = args[1] else {
                    throw HaskellEvalError.typeError("'div' expects Int arguments.")
                }
                guard b != 0 else { throw HaskellEvalError.runtime("Division by zero in `div`.") }
                return .int(Int(floor(Double(a) / Double(b))))
            },
            "mod": .builtin(name: "mod", arity: 2, collected: []) { args in
                guard case .int(let a) = args[0], case .int(let b) = args[1] else {
                    throw HaskellEvalError.typeError("'mod' expects Int arguments.")
                }
                guard b != 0 else { throw HaskellEvalError.runtime("Division by zero in `mod`.") }
                let r = a % b
                return .int((r != 0 && ((r < 0) != (b < 0))) ? r + b : r)
            },
            "min": .builtin(name: "min", arity: 2, collected: []) { args in
                try self.compareValues(args[0], args[1]) <= 0 ? args[0] : args[1]
            },
            "max": .builtin(name: "max", arity: 2, collected: []) { args in
                try self.compareValues(args[0], args[1]) >= 0 ? args[0] : args[1]
            },
            "fst": .builtin(name: "fst", arity: 1, collected: []) { args in
                guard case .tuple(let t) = args[0], t.count == 2 else {
                    throw HaskellEvalError.typeError("'fst' expects a 2-tuple.")
                }
                return t[0]
            },
            "snd": .builtin(name: "snd", arity: 1, collected: []) { args in
                guard case .tuple(let t) = args[0], t.count == 2 else {
                    throw HaskellEvalError.typeError("'snd' expects a 2-tuple.")
                }
                return t[1]
            },
            "head": .builtin(name: "head", arity: 1, collected: []) { args in
                if case .lazyRange(let s, _) = args[0] { return .int(s) }
                let elems = try self.asFiniteElements(args[0], context: "head")
                guard let first = elems.first else {
                    throw HaskellEvalError.runtime("Exception: Prelude.head: empty list")
                }
                return first
            },
            "tail": .builtin(name: "tail", arity: 1, collected: []) { args in
                if case .lazyRange(let s, let step) = args[0] {
                    return .lazyRange(start: s + step, step: step)
                }
                let elems = try self.asFiniteElements(args[0], context: "tail")
                guard !elems.isEmpty else {
                    throw HaskellEvalError.runtime("Exception: Prelude.tail: empty list")
                }
                return self.normalizeCharList(Array(elems.dropFirst()))
            },
            "last": .builtin(name: "last", arity: 1, collected: []) { args in
                let elems = try self.asFiniteElements(args[0], context: "last")
                guard let item = elems.last else {
                    throw HaskellEvalError.runtime("Exception: Prelude.last: empty list")
                }
                return item
            },
            "init": .builtin(name: "init", arity: 1, collected: []) { args in
                let elems = try self.asFiniteElements(args[0], context: "init")
                guard !elems.isEmpty else {
                    throw HaskellEvalError.runtime("Exception: Prelude.init: empty list")
                }
                return self.normalizeCharList(Array(elems.dropLast()))
            },
            "null": .builtin(name: "null", arity: 1, collected: []) { args in
                if case .lazyRange = args[0] { return .bool(false) }
                let elems = try self.asFiniteElements(args[0], context: "null")
                return .bool(elems.isEmpty)
            },
            "length": .builtin(name: "length", arity: 1, collected: []) { args in
                if case .lazyRange = args[0] {
                    throw HaskellEvalError.runtime("Cannot compute `length` of an infinite list (would not terminate).")
                }
                let elems = try self.asFiniteElements(args[0], context: "length")
                return .int(elems.count)
            },
            "reverse": .builtin(name: "reverse", arity: 1, collected: []) { args in
                if case .string(let s) = args[0] {
                    return .string(String(s.reversed()))
                }
                let elems = try self.asFiniteElements(args[0], context: "reverse")
                return self.normalizeCharList(Array(elems.reversed()))
            },
            "take": .builtin(name: "take", arity: 2, collected: []) { args in
                guard case .int(let n) = args[0] else {
                    throw HaskellEvalError.typeError("'take' expects an Int count.")
                }
                let count = max(0, min(n, 500))
                if case .lazyRange(let s, let step) = args[1] {
                    return .list((0..<count).map { .int(s + $0 * step) })
                }
                if case .string(let str) = args[1] {
                    return .string(String(str.prefix(count)))
                }
                let elems = try self.asFiniteElements(args[1], context: "take")
                return self.normalizeCharList(Array(elems.prefix(count)))
            },
            "drop": .builtin(name: "drop", arity: 2, collected: []) { args in
                guard case .int(let n) = args[0] else {
                    throw HaskellEvalError.typeError("'drop' expects an Int count.")
                }
                let count = max(0, n)
                if case .lazyRange(let s, let step) = args[1] {
                    return .lazyRange(start: s + count * step, step: step)
                }
                if case .string(let str) = args[1] {
                    return .string(String(str.dropFirst(count)))
                }
                let elems = try self.asFiniteElements(args[1], context: "drop")
                return self.normalizeCharList(Array(elems.dropFirst(count)))
            },
            "elem": .builtin(name: "elem", arity: 2, collected: []) { args in
                let elems = try self.asFiniteElements(args[1], context: "elem")
                for item in elems {
                    if try self.valuesEqual(args[0], item) {
                        return .bool(true)
                    }
                }
                return .bool(false)
            },
            "sum": .builtin(name: "sum", arity: 1, collected: []) { args in
                let elems = try self.asFiniteElements(args[0], context: "sum")
                var acc: HSValue = .int(0)
                for item in elems {
                    acc = try self.numericOp(acc, item, intOp: +, doubleOp: +)
                }
                return acc
            },
            "product": .builtin(name: "product", arity: 1, collected: []) { args in
                let elems = try self.asFiniteElements(args[0], context: "product")
                var acc: HSValue = .int(1)
                for item in elems {
                    acc = try self.numericOp(acc, item, intOp: *, doubleOp: *)
                }
                return acc
            },
            "maximum": .builtin(name: "maximum", arity: 1, collected: []) { args in
                let elems = try self.asFiniteElements(args[0], context: "maximum")
                guard var best = elems.first else {
                    throw HaskellEvalError.runtime("Exception: Prelude.maximum: empty list")
                }
                for item in elems.dropFirst() {
                    if try self.compareValues(item, best) > 0 { best = item }
                }
                return best
            },
            "minimum": .builtin(name: "minimum", arity: 1, collected: []) { args in
                let elems = try self.asFiniteElements(args[0], context: "minimum")
                guard var best = elems.first else {
                    throw HaskellEvalError.runtime("Exception: Prelude.minimum: empty list")
                }
                for item in elems.dropFirst() {
                    if try self.compareValues(item, best) < 0 { best = item }
                }
                return best
            },
            "concat": .builtin(name: "concat", arity: 1, collected: []) { args in
                let outer = try self.asFiniteElements(args[0], context: "concat")
                var flat: [HSValue] = []
                for sub in outer {
                    flat.append(contentsOf: try self.asFiniteElements(sub, context: "concat inner list"))
                }
                return self.normalizeCharList(flat)
            },
            "zip": .builtin(name: "zip", arity: 2, collected: []) { args in
                return try self.evalZip(args[0], args[1])
            },
            "zipWith": .builtin(name: "zipWith", arity: 3, collected: []) { args in
                let pairs = try self.evalZip(args[1], args[2])
                guard case .list(let items) = pairs else { return .list([]) }
                var out: [HSValue] = []
                for pair in items {
                    if case .tuple(let t) = pair, t.count == 2 {
                        let partial = try self.applyFunction(args[0], to: t[0])
                        out.append(try self.applyFunction(partial, to: t[1]))
                    }
                }
                return self.normalizeCharList(out)
            },
            "map": .builtin(name: "map", arity: 2, collected: []) { args in
                let elems = try self.asFiniteElements(args[1], context: "map")
                let mapped = try elems.map { try self.applyFunction(args[0], to: $0) }
                return self.normalizeCharList(mapped)
            },
            "filter": .builtin(name: "filter", arity: 2, collected: []) { args in
                let elems = try self.asFiniteElements(args[1], context: "filter")
                var kept: [HSValue] = []
                for item in elems {
                    let res = try self.applyFunction(args[0], to: item)
                    guard case .bool(let ok) = res else {
                        throw HaskellEvalError.typeError("'filter' predicate must return Bool.")
                    }
                    if ok { kept.append(item) }
                }
                return self.normalizeCharList(kept)
            },
            "foldl": .builtin(name: "foldl", arity: 3, collected: []) { args in
                let elems = try self.asFiniteElements(args[2], context: "foldl")
                var acc = args[1]
                for item in elems {
                    let partial = try self.applyFunction(args[0], to: acc)
                    acc = try self.applyFunction(partial, to: item)
                }
                return acc
            },
            "foldr": .builtin(name: "foldr", arity: 3, collected: []) { args in
                let elems = try self.asFiniteElements(args[2], context: "foldr")
                var acc = args[1]
                for item in elems.reversed() {
                    let partial = try self.applyFunction(args[0], to: item)
                    acc = try self.applyFunction(partial, to: acc)
                }
                return acc
            },
            "any": .builtin(name: "any", arity: 2, collected: []) { args in
                let elems = try self.asFiniteElements(args[1], context: "any")
                for item in elems {
                    if case .bool(true) = try self.applyFunction(args[0], to: item) {
                        return .bool(true)
                    }
                }
                return .bool(false)
            },
            "all": .builtin(name: "all", arity: 2, collected: []) { args in
                let elems = try self.asFiniteElements(args[1], context: "all")
                for item in elems {
                    if case .bool(false) = try self.applyFunction(args[0], to: item) {
                        return .bool(false)
                    }
                }
                return .bool(true)
            },
            "replicate": .builtin(name: "replicate", arity: 2, collected: []) { args in
                guard case .int(let n) = args[0] else {
                    throw HaskellEvalError.typeError("'replicate' expects an Int count.")
                }
                let count = max(0, min(n, 200))
                return self.normalizeCharList(Array(repeating: args[1], count: count))
            },
            "repeat": .builtin(name: "repeat", arity: 1, collected: []) { args in
                // Bounded practical stream for `take n (repeat x)`
                return self.normalizeCharList(Array(repeating: args[0], count: 64))
            },
            "show": .builtin(name: "show", arity: 1, collected: []) { args in
                return .string(self.formatValue(args[0]))
            },
            "words": .builtin(name: "words", arity: 1, collected: []) { args in
                let s = try self.asString(args[0], context: "words")
                let parts = s.split(whereSeparator: { $0.isWhitespace }).map { HSValue.string(String($0)) }
                return .list(parts)
            },
            "unwords": .builtin(name: "unwords", arity: 1, collected: []) { args in
                let elems = try self.asFiniteElements(args[0], context: "unwords")
                let strs = try elems.map { try self.asString($0, context: "unwords") }
                return .string(strs.joined(separator: " "))
            },
            "fmap": .builtin(name: "fmap", arity: 2, collected: []) { args in
                try self.evalFmap(fn: args[0], container: args[1])
            },
            "fromMaybe": .builtin(name: "fromMaybe", arity: 2, collected: []) { args in
                switch args[1] {
                case .maybeNothing: return args[0]
                case .maybeJust(let x): return x
                default: throw HaskellEvalError.typeError("'fromMaybe' expects a Maybe value as its 2nd argument.")
                }
            },
            "maybe": .builtin(name: "maybe", arity: 3, collected: []) { args in
                switch args[2] {
                case .maybeNothing: return args[0]
                case .maybeJust(let x): return try self.applyFunction(args[1], to: x)
                default: throw HaskellEvalError.typeError("'maybe' expects a Maybe value as its 3rd argument.")
                }
            },
            "either": .builtin(name: "either", arity: 3, collected: []) { args in
                switch args[2] {
                case .eitherLeft(let l): return try self.applyFunction(args[0], to: l)
                case .eitherRight(let r): return try self.applyFunction(args[1], to: r)
                default: throw HaskellEvalError.typeError("'either' expects an Either value as its 3rd argument.")
                }
            }
        ]

        for (k, v) in userBindings {
            env[k] = v
        }
        return env
    }

    // MARK: - Helpers & Formatting

    private func evalZip(_ left: HSValue, _ right: HSValue) throws -> HSValue {
        switch (left, right) {
        case (.lazyRange(let s, let step), _):
            let rElems = try asFiniteElements(right, context: "zip")
            let pairs = rElems.enumerated().map { idx, rv in
                HSValue.tuple([.int(s + idx * step), rv])
            }
            return .list(pairs)
        case (_, .lazyRange(let s, let step)):
            let lElems = try asFiniteElements(left, context: "zip")
            let pairs = lElems.enumerated().map { idx, lv in
                HSValue.tuple([lv, .int(s + idx * step)])
            }
            return .list(pairs)
        default:
            let lElems = try asFiniteElements(left, context: "zip")
            let rElems = try asFiniteElements(right, context: "zip")
            let count = min(lElems.count, rElems.count)
            let pairs = (0..<count).map { HSValue.tuple([lElems[$0], rElems[$0]]) }
            return .list(pairs)
        }
    }

    private func normalizeCharList(_ vals: [HSValue]) -> HSValue {
        guard !vals.isEmpty else { return .list([]) }
        var chars: [Character] = []
        chars.reserveCapacity(vals.count)
        for v in vals {
            if case .char(let c) = v {
                chars.append(c)
            } else {
                return .list(vals)
            }
        }
        return .string(String(chars))
    }

    private func asFiniteElements(_ val: HSValue, context: String) throws -> [HSValue] {
        switch val {
        case .list(let items): return items
        case .string(let s): return s.map { .char($0) }
        case .lazyRange:
            throw HaskellEvalError.runtime("Infinite list cannot be fully evaluated in '\(context)'. Wrap it with `take n` first.")
        default:
            throw HaskellEvalError.typeError("Expected a list in '\(context)', got '\(formatValue(val))'.")
        }
    }

    private func asString(_ val: HSValue, context: String) throws -> String {
        switch val {
        case .string(let s): return s
        case .list(let arr) where arr.isEmpty: return ""
        default:
            throw HaskellEvalError.typeError("Expected String in '\(context)'.")
        }
    }

    private func asDouble(_ val: HSValue) throws -> Double {
        switch val {
        case .int(let n): return Double(n)
        case .double(let d): return d
        default: throw HaskellEvalError.typeError("Expected numeric value.")
        }
    }

    private func numericOp(
        _ lhs: HSValue,
        _ rhs: HSValue,
        intOp: (Int, Int) -> Int,
        doubleOp: (Double, Double) -> Double
    ) throws -> HSValue {
        switch (lhs, rhs) {
        case (.int(let a), .int(let b)):
            return .int(intOp(a, b))
        case (.double(let a), .double(let b)):
            return .double(doubleOp(a, b))
        case (.int(let a), .double(let b)):
            return .double(doubleOp(Double(a), b))
        case (.double(let a), .int(let b)):
            return .double(doubleOp(a, Double(b)))
        default:
            throw HaskellEvalError.typeError("Numeric operator cannot combine '\(formatValue(lhs))' and '\(formatValue(rhs))'.")
        }
    }

    private func valuesEqual(_ a: HSValue, _ b: HSValue) throws -> Bool {
        switch (a, b) {
        case (.int(let x), .int(let y)): return x == y
        case (.double(let x), .double(let y)): return x == y
        case (.int(let x), .double(let y)): return Double(x) == y
        case (.double(let x), .int(let y)): return x == Double(y)
        case (.bool(let x), .bool(let y)): return x == y
        case (.char(let x), .char(let y)): return x == y
        case (.string(let x), .string(let y)): return x == y
        case (.maybeNothing, .maybeNothing): return true
        case (.maybeJust(let x), .maybeJust(let y)): return try valuesEqual(x, y)
        case (.eitherLeft(let x), .eitherLeft(let y)): return try valuesEqual(x, y)
        case (.eitherRight(let x), .eitherRight(let y)): return try valuesEqual(x, y)
        case (.list(let xs), .list(let ys)):
            guard xs.count == ys.count else { return false }
            for (u, v) in zip(xs, ys) {
                if !(try valuesEqual(u, v)) { return false }
            }
            return true
        case (.tuple(let xs), .tuple(let ys)):
            guard xs.count == ys.count else { return false }
            for (u, v) in zip(xs, ys) {
                if !(try valuesEqual(u, v)) { return false }
            }
            return true
        case (.maybeNothing, .maybeJust), (.maybeJust, .maybeNothing),
             (.eitherLeft, .eitherRight), (.eitherRight, .eitherLeft):
            return false
        default:
            throw HaskellEvalError.typeError("Cannot compare values of incompatible types.")
        }
    }

    private func compareValues(_ a: HSValue, _ b: HSValue) throws -> Int {
        switch (a, b) {
        case (.int(let x), .int(let y)): return x < y ? -1 : (x > y ? 1 : 0)
        case (.double(let x), .double(let y)): return x < y ? -1 : (x > y ? 1 : 0)
        case (.int(let x), .double(let y)): return Double(x) < y ? -1 : (Double(x) > y ? 1 : 0)
        case (.double(let x), .int(let y)): return x < Double(y) ? -1 : (x > Double(y) ? 1 : 0)
        case (.char(let x), .char(let y)): return x < y ? -1 : (x > y ? 1 : 0)
        case (.string(let x), .string(let y)): return x < y ? -1 : (x > y ? 1 : 0)
        case (.bool(let x), .bool(let y)): return (x == y) ? 0 : (x ? 1 : -1)
        default:
            throw HaskellEvalError.typeError("Ordering comparison requires compatible Ord values.")
        }
    }

    private func formatValue(_ val: HSValue, nested: Bool = false) -> String {
        switch val {
        case .int(let n):
            return "\(n)"
        case .double(let d):
            if d.rounded() == d && abs(d) < 1e12 {
                return String(format: "%.1f", d)
            }
            return "\(d)"
        case .bool(let b):
            return b ? "True" : "False"
        case .char(let c):
            return "'\(c)'"
        case .string(let s):
            return "\"\(s)\""
        case .list(let items):
            let body = items.map { formatValue($0) }.joined(separator: ",")
            return "[\(body)]"
        case .lazyRange(let s, let step):
            let preview = (0..<6).map { "\(s + $0 * step)" }.joined(separator: ",")
            return "[\(preview),...]"
        case .tuple(let items):
            let body = items.map { formatValue($0) }.joined(separator: ",")
            return "(\(body))"
        case .maybeNothing:
            return "Nothing"
        case .maybeJust(let inner):
            let innerStr = formatValue(inner, nested: true)
            let raw = "Just \(innerStr)"
            return nested ? "(\(raw))" : raw
        case .eitherLeft(let inner):
            let raw = "Left \(formatValue(inner, nested: true))"
            return nested ? "(\(raw))" : raw
        case .eitherRight(let inner):
            let raw = "Right \(formatValue(inner, nested: true))"
            return nested ? "(\(raw))" : raw
        case .closure(_, let param, _, _):
            return "<function \\\(param) -> ...>"
        case .builtin(let name, _, _, _):
            return "<function \(name)>"
        }
    }

    private func inferType(of val: HSValue) -> String {
        switch val {
        case .int: return "Int"
        case .double: return "Double"
        case .bool: return "Bool"
        case .char: return "Char"
        case .string: return "String"
        case .lazyRange: return "[Int]"
        case .list(let items):
            if let first = items.first {
                return "[\(inferType(of: first))]"
            }
            return "[a]"
        case .tuple(let items):
            return "(\(items.map { inferType(of: $0) }.joined(separator: ", ")))"
        case .maybeNothing:
            return "Maybe a"
        case .maybeJust(let inner):
            let t = inferType(of: inner)
            return t.contains(" ") ? "Maybe (\(t))" : "Maybe \(t)"
        case .eitherLeft(let inner):
            let t = inferType(of: inner)
            return "Either \(t) b"
        case .eitherRight(let inner):
            let t = inferType(of: inner)
            return "Either e \(t)"
        case .closure:
            return "a -> b"
        case .builtin(let name, _, _, _):
            return Self.knownSignatures[name] ?? "a -> b"
        }
    }
}
