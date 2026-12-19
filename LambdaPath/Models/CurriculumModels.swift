import Foundation

enum HaskellModule: String, CaseIterable, Identifiable, Codable, Hashable {
    case foundations
    case lists
    case recursion
    case higherOrder
    case types
    case monads

    var id: String { rawValue }

    var order: Int {
        switch self {
        case .foundations: return 1
        case .lists: return 2
        case .recursion: return 3
        case .higherOrder: return 4
        case .types: return 5
        case .monads: return 6
        }
    }

    var title: String {
        switch self {
        case .foundations: return "Pure Foundations"
        case .lists: return "Lists & Laziness"
        case .recursion: return "Pattern Matching"
        case .higherOrder: return "Higher-Order FP"
        case .types: return "Types & Classes"
        case .monads: return "Functors & Monads"
        }
    }

    var subtitle: String {
        switch self {
        case .foundations: return "Expressions, static types, guards & let/where"
        case .lists: return "Cons cells, comprehensions, tuples & infinite streams"
        case .recursion: return "Base cases, list deconstruction & case expressions"
        case .higherOrder: return "Currying, lambdas, map, filter, folds & composition"
        case .types: return "Algebraic data types, typeclasses, Maybe & Either"
        case .monads: return "fmap, Applicative, bind (>>=), do-notation & pure IO"
        }
    }

    var symbolName: String {
        switch self {
        case .foundations: return "function"
        case .lists: return "list.bullet.rectangle.portrait.fill"
        case .recursion: return "arrow.triangle.2.circlepath"
        case .higherOrder: return "sparkles.rectangle.stack.fill"
        case .types: return "cube.transparent.fill"
        case .monads: return "wand.and.stars"
        }
    }

    var primaryHex: UInt {
        switch self {
        case .foundations: return 0x6C5CE7
        case .lists: return 0x0EA5E9
        case .recursion: return 0x10B981
        case .higherOrder: return 0xF59E0B
        case .types: return 0xEC4899
        case .monads: return 0x4F46E5
        }
    }

    var deepHex: UInt {
        switch self {
        case .foundations: return 0x4E3EC2
        case .lists: return 0x0284C7
        case .recursion: return 0x059669
        case .higherOrder: return 0xD97706
        case .types: return 0xDB2777
        case .monads: return 0x3730A3
        }
    }
}

enum HaskellDiagramKind: String, Codable, Hashable {
    case expressionEval
    case consCells
    case recursionTrace
    case hofPipeline
    case maybeBox
    case functorMonad

    var title: String {
        switch self {
        case .expressionEval: return "Pure Function Pipeline"
        case .consCells: return "Linked Cons Cells (:)"
        case .recursionTrace: return "Recursive Call Unfolding"
        case .hofPipeline: return "Higher-Order Data Pipeline"
        case .maybeBox: return "Safe Algebraic Container"
        case .functorMonad: return "Functor fmap vs Monad >>="
        }
    }
}

struct ConceptCard: Identifiable, Hashable {
    let id: String
    let heading: String
    let explanation: String
    let codeSample: String
    let ghciOutput: String
    let keyTakeaway: String
}

enum ExerciseKind: String, Codable, Hashable {
    case multipleChoice
    case codeBuilder
    case typeMatcher
    case bugHunt

    var badgeLabel: String {
        switch self {
        case .multipleChoice: return "EVALUATE"
        case .codeBuilder: return "BUILD CODE"
        case .typeMatcher: return "TYPE SIGNATURE"
        case .bugHunt: return "DEBUG GHC"
        }
    }

    var badgeSymbol: String {
        switch self {
        case .multipleChoice: return "play.fill"
        case .codeBuilder: return "puzzlepiece.extension.fill"
        case .typeMatcher: return "tag.fill"
        case .bugHunt: return "ladybug.fill"
        }
    }
}

struct HaskellExercise: Identifiable, Hashable {
    let id: String
    let module: HaskellModule
    let lessonId: String
    let kind: ExerciseKind
    let prompt: String
    let codeSnippet: String?
    let options: [String]
    let tokens: [String]
    let correctAnswer: String
    let hint: String
    let explanation: String
    let ghciTrySnippet: String?
}

struct HaskellLesson: Identifiable, Hashable {
    let id: String
    let module: HaskellModule
    let number: Int
    let title: String
    let subtitle: String
    let estimatedMinutes: Int
    let xpReward: Int
    let diagramKind: HaskellDiagramKind
    let concepts: [ConceptCard]
    let exercises: [HaskellExercise]
}

enum CheatSheetCategory: String, CaseIterable, Identifiable, Hashable {
    case basics = "Basics"
    case types = "Types"
    case lists = "Lists"
    case patterns = "Patterns"
    case hof = "HOFs"
    case adts = "ADTs"
    case monads = "Monads"
    case operators = "Operators"

    var id: String { rawValue }
}

struct CheatSheetItem: Identifiable, Hashable {
    let id: String
    let category: CheatSheetCategory
    let title: String
    let signature: String?
    let summary: String
    let exampleCode: String
    let exampleOutput: String
    let tryInGhci: String?
}

struct PlaygroundChallenge: Identifiable, Hashable {
    let id: String
    let title: String
    let module: HaskellModule
    let difficulty: String
    let prompt: String
    let starterCode: String
    let expectedOutput: String
    let hint: String
    let solution: String
}

struct GhciExample: Identifiable, Hashable {
    var id: String { title }
    let title: String
    let expr: String
}

enum QuizSessionMode: Identifiable, Hashable {
    case lesson(HaskellLesson)
    case typeSprint
    case mistakeClinic
    case topicDrill(HaskellModule)

    var id: String {
        switch self {
        case .lesson(let lesson): return "lesson-\(lesson.id)"
        case .typeSprint: return "type-sprint"
        case .mistakeClinic: return "mistake-clinic"
        case .topicDrill(let module): return "drill-\(module.rawValue)"
        }
    }

    var title: String {
        switch self {
        case .lesson(let lesson): return lesson.title
        case .typeSprint: return "60s Type & Eval Sprint"
        case .mistakeClinic: return "Mistake Clinic"
        case .topicDrill(let module): return "\(module.title) Drill"
        }
    }

    var accentHex: UInt {
        switch self {
        case .lesson(let lesson): return lesson.module.primaryHex
        case .typeSprint: return 0xF59E0B
        case .mistakeClinic: return 0xEF4444
        case .topicDrill(let module): return module.primaryHex
        }
    }
}
