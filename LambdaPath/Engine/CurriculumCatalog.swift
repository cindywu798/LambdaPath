import Foundation

enum CurriculumCatalog {
    static let allLessons: [HaskellLesson] = foundationsLessons + listsLessons + recursionLessons + higherOrderLessons + typesLessons + monadsLessons

    static func lessons(for module: HaskellModule) -> [HaskellLesson] {
        allLessons.filter { $0.module == module }.sorted { $0.number < $1.number }
    }

    static var allExercises: [HaskellExercise] {
        allLessons.flatMap { $0.exercises }
    }

    static func exercise(byId id: String) -> HaskellExercise? {
        allExercises.first { $0.id == id }
    }

    static func lesson(byId id: String) -> HaskellLesson? {
        allLessons.first { $0.id == id }
    }

    // MARK: - Module 1: Pure Foundations

    static let foundationsLessons: [HaskellLesson] = [
        HaskellLesson(
            id: "m1_l1",
            module: .foundations,
            number: 1,
            title: "Pure Expressions & Immutability",
            subtitle: "Values never mutate; everything is an expression",
            estimatedMinutes: 4,
            xpReward: 40,
            diagramKind: .expressionEval,
            concepts: [
                ConceptCard(
                    id: "m1_l1_c1",
                    heading: "No Mutation, Pure Evaluation",
                    explanation: "In Haskell, variables are mathematical bindings, not mutable memory boxes. Writing x = 10 defines x permanently in that scope. Every expression evaluates to a value without hidden side effects.",
                    codeSample: "x = 10\ny = x * 2 + 5\n-- x is always 10; y is always 25",
                    ghciOutput: "y  ==>  25",
                    keyTakeaway: "Calling a pure function with the same inputs always produces the exact same result."
                ),
                ConceptCard(
                    id: "m1_l1_c2",
                    heading: "Prefix, Infix & Negative Numbers",
                    explanation: "Function application uses spaces, not parentheses: div 17 5. Wrap any two-argument function in backticks to use it infix (`div`), and wrap negative literals in parentheses like (-3) when passed as arguments. Inequality is /=, not !=.",
                    codeSample: "17 `div` 5       -- integer division\n17 `mod` 5       -- remainder\n5 /= 4 && True   -- inequality & logical AND\nabs (-7)         -- parens around negative arg",
                    ghciOutput: "3, 2, True, 7",
                    keyTakeaway: "Use spaces for function calls, backticks for infix functions, and /= for not-equal."
                )
            ],
            exercises: [
                HaskellExercise(
                    id: "m1_l1_q1",
                    module: .foundations,
                    lessonId: "m1_l1",
                    kind: .multipleChoice,
                    prompt: "What does GHCi evaluate this expression to?",
                    codeSnippet: "17 `div` 5 + 17 `mod` 5",
                    options: ["5", "4", "6", "3.4"],
                    tokens: [],
                    correctAnswer: "5",
                    hint: "17 `div` 5 is the integer quotient (3) and 17 `mod` 5 is the remainder (2).",
                    explanation: "Integer division 17 `div` 5 gives 3, and 17 `mod` 5 gives 2. Adding them evaluates to 5.",
                    ghciTrySnippet: "17 `div` 5 + 17 `mod` 5"
                ),
                HaskellExercise(
                    id: "m1_l1_q2",
                    module: .foundations,
                    lessonId: "m1_l1",
                    kind: .bugHunt,
                    prompt: "This inequality check fails to compile in Haskell. Which fix is valid?",
                    codeSnippet: "isDifferent x y = x != y",
                    options: [
                        "isDifferent x y = x /= y",
                        "isDifferent x y = x <> y",
                        "isDifferent x y = not x == y",
                        "isDifferent(x, y) = x != y"
                    ],
                    tokens: [],
                    correctAnswer: "isDifferent x y = x /= y",
                    hint: "Haskell models the mathematical ≠ symbol using a slash and equals sign.",
                    explanation: "Haskell uses `/=` for not-equal (inspired by ≠). Note that `not x == y` parses as `(not x) == y`, which is wrong for non-Booleans.",
                    ghciTrySnippet: "5 /= 3"
                ),
                HaskellExercise(
                    id: "m1_l1_q3",
                    module: .foundations,
                    lessonId: "m1_l1",
                    kind: .codeBuilder,
                    prompt: "Assemble a valid Haskell expression that computes the absolute value of -42 plus 8.",
                    codeSnippet: nil,
                    options: [],
                    tokens: ["abs", "(-42)", "+", "8", "-42", "abs(-42)"],
                    correctAnswer: "abs (-42) + 8",
                    hint: "In Haskell, negative numbers passed to a function must be wrapped in parentheses.",
                    explanation: "`abs -42` would be parsed as subtracting 42 from the function `abs`! Wrapping `(-42)` passes -42 cleanly to `abs`, yielding 50.",
                    ghciTrySnippet: "abs (-42) + 8"
                ),
                HaskellExercise(
                    id: "m1_l1_q4",
                    module: .foundations,
                    lessonId: "m1_l1",
                    kind: .multipleChoice,
                    prompt: "Which boolean expression evaluates to True?",
                    codeSnippet: nil,
                    options: [
                        "not False && (3 == 3)",
                        "True && False || False",
                        "5 /= 5 || False",
                        "not (4 > 2)"
                    ],
                    tokens: [],
                    correctAnswer: "not False && (3 == 3)",
                    hint: "`not False` is `True`, and `&&` requires both sides to be `True`.",
                    explanation: "`not False` evaluates to `True`, and `3 == 3` is `True`, so `True && True` produces `True`.",
                    ghciTrySnippet: "not False && (3 == 3)"
                )
            ]
        ),
        HaskellLesson(
            id: "m1_l2",
            module: .foundations,
            number: 2,
            title: "Static Types & Signatures",
            subtitle: "Strong compile-time safety with effortless inference",
            estimatedMinutes: 5,
            xpReward: 45,
            diagramKind: .expressionEval,
            concepts: [
                ConceptCard(
                    id: "m1_l2_c1",
                    heading: "Core Built-In Types",
                    explanation: "Every expression in Haskell has a static type checked at compile time. `::` is read as \"has type\". `Int` is fixed-precision, `Integer` is arbitrary-precision, `Char` uses single quotes `'a'`, and `String` is simply a synonym for `[Char]` (a list of characters).",
                    codeSample: "age     :: Int\nage     = 24\npiVal   :: Double\npiVal   = 3.14159\ninitial :: Char\ninitial = 'H'\ngreet   :: String\ngreet   = \"Haskell\"",
                    ghciOutput: ":t \"Haskell\"  ==>  [Char]",
                    keyTakeaway: "Single quotes denote Char ('H'); double quotes denote String, which is literally [Char]."
                ),
                ConceptCard(
                    id: "m1_l2_c2",
                    heading: "No Implicit Coercion",
                    explanation: "Haskell never silently converts strings to numbers or integers to booleans. Functions declare their input and output types separated by `->`. Use `show` to convert values into `String`.",
                    codeSample: "describe :: Int -> String\ndescribe n = \"Score: \" ++ show n",
                    ghciOutput: "describe 99  ==>  \"Score: 99\"",
                    keyTakeaway: "If types do not line up, GHC catches the bug before your program ever runs."
                )
            ],
            exercises: [
                HaskellExercise(
                    id: "m1_l2_q1",
                    module: .foundations,
                    lessonId: "m1_l2",
                    kind: .typeMatcher,
                    prompt: "Choose the most accurate concrete type for this expression:",
                    codeSnippet: "('λ', True, \"FP\")",
                    options: [
                        "(Char, Bool, String)",
                        "[Char, Bool, String]",
                        "Char -> Bool -> String",
                        "(String, Bool, String)"
                    ],
                    tokens: [],
                    correctAnswer: "(Char, Bool, String)",
                    hint: "Single quotes make a Char, True is a Bool, and double quotes make a String inside a 3-tuple.",
                    explanation: "A tuple carries the exact type of each position in order: `(Char, Bool, String)`.",
                    ghciTrySnippet: ":t ('H', True, \"FP\")"
                ),
                HaskellExercise(
                    id: "m1_l2_q2",
                    module: .foundations,
                    lessonId: "m1_l2",
                    kind: .bugHunt,
                    prompt: "Why does GHC reject `\"Level \" ++ 5`?",
                    codeSnippet: "banner = \"Level \" ++ 5",
                    options: [
                        "`++` expects two lists of the same type; `5` is not a String (use `show 5`).",
                        "`++` only works on Int lists, not Strings.",
                        "Strings must be concatenated with `+` in Haskell.",
                        "The number `5` must be wrapped in parentheses as `(5)`."
                    ],
                    tokens: [],
                    correctAnswer: "`++` expects two lists of the same type; `5` is not a String (use `show 5`).",
                    hint: "Haskell does not auto-convert integers to strings when concatenating.",
                    explanation: "`String` is `[Char]`, so `++` expects another `[Char]`. Converting `5` with `show 5` gives `\"Level \" ++ show 5` ==> `\"Level 5\"`.",
                    ghciTrySnippet: "\"Level \" ++ show 5"
                ),
                HaskellExercise(
                    id: "m1_l2_q3",
                    module: .foundations,
                    lessonId: "m1_l2",
                    kind: .typeMatcher,
                    prompt: "Which type signature matches this function?",
                    codeSnippet: "isAdult age = age >= 18",
                    options: [
                        "isAdult :: Int -> Bool",
                        "isAdult :: Bool -> Int",
                        "isAdult :: Int -> Int -> Bool",
                        "isAdult :: (Int, Bool)"
                    ],
                    tokens: [],
                    correctAnswer: "isAdult :: Int -> Bool",
                    hint: "It takes one number (`age`) and returns a comparison result (`True` or `False`).",
                    explanation: "`age` is compared with `18`, producing a `Bool`. A valid concrete signature is `Int -> Bool`.",
                    ghciTrySnippet: "let isAdult age = age >= 18 in isAdult 21"
                ),
                HaskellExercise(
                    id: "m1_l2_q4",
                    module: .foundations,
                    lessonId: "m1_l2",
                    kind: .codeBuilder,
                    prompt: "Build the type signature for a function `repeatText` that takes a String and an Int and returns a String.",
                    codeSnippet: nil,
                    options: [],
                    tokens: ["repeatText", "::", "String", "->", "Int", "->", "String", "=>", "Bool"],
                    correctAnswer: "repeatText :: String -> Int -> String",
                    hint: "Write the name, then `::`, then each parameter type separated by `->`, ending with the return type.",
                    explanation: "Multi-argument function types chain arrows right-to-left: `String -> Int -> String`.",
                    ghciTrySnippet: nil
                )
            ]
        ),
        HaskellLesson(
            id: "m1_l3",
            module: .foundations,
            number: 3,
            title: "Functions, Guards & Let/Where",
            subtitle: "Branch cleanly with expressions, guards, and local bindings",
            estimatedMinutes: 5,
            xpReward: 50,
            diagramKind: .expressionEval,
            concepts: [
                ConceptCard(
                    id: "m1_l3_c1",
                    heading: "if-then-else & Guards",
                    explanation: "Because `if` is an expression that must always return a value, the `else` branch is mandatory in Haskell. For multi-way conditions, guards (`|`) are cleaner and read like piecewise math definitions, ending with `otherwise` (which is just `True`).",
                    codeSample: "grade :: Int -> String\ngrade score\n  | score >= 90 = \"A\"\n  | score >= 80 = \"B\"\n  | score >= 70 = \"C\"\n  | otherwise   = \"Keep Practicing\"",
                    ghciOutput: "grade 85  ==>  \"B\"",
                    keyTakeaway: "Always include an `else` in `if` expressions, or use `|` guards with `otherwise`."
                ),
                ConceptCard(
                    id: "m1_l3_c2",
                    heading: "Local Bindings: let ... in vs where",
                    explanation: "`let <bindings> in <expr>` is itself an expression you can place anywhere. `where` attaches local definitions at the end of a function equation and stays visible across all its guards.",
                    codeSample: "cylinderArea r h =\n  let side = 2 * pi * r * h\n      top  = pi * r * r\n  in  side + 2 * top",
                    ghciOutput: "let x = 4 in x * x + 1  ==>  17",
                    keyTakeaway: "Use `let ... in` inside any expression; use `where` to share helpers across guards."
                )
            ],
            exercises: [
                HaskellExercise(
                    id: "m1_l3_q1",
                    module: .foundations,
                    lessonId: "m1_l3",
                    kind: .multipleChoice,
                    prompt: "What does this `let` expression evaluate to?",
                    codeSnippet: "let double x = x * 2\n    base   = 6\nin  double (base + 1)",
                    options: ["14", "13", "12", "16"],
                    tokens: [],
                    correctAnswer: "14",
                    hint: "Evaluate `base + 1` first, then pass it to `double`.",
                    explanation: "`base + 1` is `7`, and `double 7` evaluates to `14`.",
                    ghciTrySnippet: "let double x = x * 2 in double (6 + 1)"
                ),
                HaskellExercise(
                    id: "m1_l3_q2",
                    module: .foundations,
                    lessonId: "m1_l3",
                    kind: .bugHunt,
                    prompt: "Why will GHC reject this `if` expression?",
                    codeSnippet: "clamp x = if x < 0 then 0",
                    options: [
                        "Every `if` in Haskell is an expression and MUST have an `else` branch.",
                        "Parentheses are required around `(x < 0)`.",
                        "`clamp` needs a type signature before it can compile.",
                        "`0` cannot be returned from an `if` expression."
                    ],
                    tokens: [],
                    correctAnswer: "Every `if` in Haskell is an expression and MUST have an `else` branch.",
                    hint: "What value would `clamp 5` return if `x < 0` is False?",
                    explanation: "In Haskell, `if` returns a value in every path, so `else` is strictly required: `if x < 0 then 0 else x`.",
                    ghciTrySnippet: "let clamp x = if x < 0 then 0 else x in clamp (-4)"
                ),
                HaskellExercise(
                    id: "m1_l3_q3",
                    module: .foundations,
                    lessonId: "m1_l3",
                    kind: .codeBuilder,
                    prompt: "Build an inline expression that returns `x` if `x >= 0`, otherwise `-x`.",
                    codeSnippet: nil,
                    options: [],
                    tokens: ["if", "x >= 0", "then", "x", "else", "(-x)", "otherwise", "->"],
                    correctAnswer: "if x >= 0 then x else (-x)",
                    hint: "Follow the structure: `if <cond> then <expr1> else <expr2>`.",
                    explanation: "`if x >= 0 then x else (-x)` produces the absolute value cleanly in both branches.",
                    ghciTrySnippet: "let x = -9 in if x >= 0 then x else (-x)"
                ),
                HaskellExercise(
                    id: "m1_l3_q4",
                    module: .foundations,
                    lessonId: "m1_l3",
                    kind: .multipleChoice,
                    prompt: "In Haskell's Prelude, what is `otherwise` actually defined as?",
                    codeSnippet: "sign n\n  | n > 0     = 1\n  | n < 0     = -1\n  | otherwise = 0",
                    options: [
                        "Simply the constant `True`",
                        "A built-in compiler keyword like `default` in C",
                        "A function returning `Nothing`",
                        "An alias for `else`"
                    ],
                    tokens: [],
                    correctAnswer: "Simply the constant `True`",
                    hint: "Guards are just Boolean expressions checked top to bottom.",
                    explanation: "In the Prelude, `otherwise = True`! It is a readable catch-all guard because it always succeeds if earlier guards fail.",
                    ghciTrySnippet: nil
                )
            ]
        )
    ]

    // MARK: - Module 2: Lists & Laziness

    static let listsLessons: [HaskellLesson] = [
        HaskellLesson(
            id: "m2_l1",
            module: .lists,
            number: 4,
            title: "Lists, Cons (:) & Ranges",
            subtitle: "Singly linked homogeneous lists and O(1) prepending",
            estimatedMinutes: 5,
            xpReward: 45,
            diagramKind: .consCells,
            concepts: [
                ConceptCard(
                    id: "m2_l1_c1",
                    heading: "Cons (:) vs Append (++)",
                    explanation: "Haskell lists are singly linked lists whose elements must all share one type. `[1, 2, 3]` is syntactic sugar for `1 : 2 : 3 : []`. Prepending one element with `:` is O(1) instant, whereas `++` walks the entire left list.",
                    codeSample: "0 : [1, 2, 3]          -- [0,1,2,3]  (O(1))\n'H' : \"askell\"         -- \"Haskell\"\n[1, 2] ++ [3, 4]       -- [1,2,3,4]\n[2, 4 .. 10]           -- [2,4,6,8,10]",
                    ghciOutput: "0 : [1,2,3]  ==>  [0,1,2,3]",
                    keyTakeaway: "Use `:` to prepend a single element to a list; use `++` to join two lists."
                ),
                ConceptCard(
                    id: "m2_l1_c2",
                    heading: "Inspecting Lists",
                    explanation: "Standard Prelude helpers slice and inspect lists without mutating them: `head` (first element), `tail` (all except first), `init` (all except last), `last`, `null` (is empty?), `length`, `reverse`, `take`, and `drop`.",
                    codeSample: "head [10, 20, 30]   -- 10\ntail [10, 20, 30]   -- [20, 30]\ntake 2 [10, 20, 30] -- [10, 20]\ndrop 2 [10, 20, 30] -- [30]",
                    ghciOutput: "tail [10,20,30]  ==>  [20,30]",
                    keyTakeaway: "Never call `head` or `tail` on an empty list `[]`—they raise a runtime exception."
                )
            ],
            exercises: [
                HaskellExercise(
                    id: "m2_l1_q1",
                    module: .lists,
                    lessonId: "m2_l1",
                    kind: .multipleChoice,
                    prompt: "What does this expression evaluate to?",
                    codeSnippet: "1 : 2 : [3, 4]",
                    options: ["[1,2,3,4]", "[[1,2],3,4]", "[3,4,2,1]", "Type error"],
                    tokens: [],
                    correctAnswer: "[1,2,3,4]",
                    hint: "`:` is right-associative, so it groups as `1 : (2 : [3, 4])`.",
                    explanation: "Prepending `2` to `[3,4]` gives `[2,3,4]`, then prepending `1` yields `[1,2,3,4]`.",
                    ghciTrySnippet: "1 : 2 : [3, 4]"
                ),
                HaskellExercise(
                    id: "m2_l1_q2",
                    module: .lists,
                    lessonId: "m2_l1",
                    kind: .bugHunt,
                    prompt: "Spot the type error in this list expression:",
                    codeSnippet: "badList = [1, 2, \"three\"]",
                    options: [
                        "All elements in a Haskell list must have the exact same type.",
                        "Lists cannot contain Strings.",
                        "Commas are not allowed in Haskell lists.",
                        "Numbers inside lists must be Floats."
                    ],
                    tokens: [],
                    correctAnswer: "All elements in a Haskell list must have the exact same type.",
                    hint: "Haskell lists are homogeneous (`[a]`).",
                    explanation: "A list `[a]` requires every element to share type `a`. Mixing numbers (`Num`) and `String` fails at compile time. Use a tuple or custom ADT for mixed types.",
                    ghciTrySnippet: nil
                ),
                HaskellExercise(
                    id: "m2_l1_q3",
                    module: .lists,
                    lessonId: "m2_l1",
                    kind: .codeBuilder,
                    prompt: "Assemble an expression that generates `[3,6,9,12,15]` using a range, then reverses it.",
                    codeSnippet: nil,
                    options: [],
                    tokens: ["reverse", "[3,6..15]", "[3..15]", "tail", ":"],
                    correctAnswer: "reverse [3,6..15]",
                    hint: "Specify the first two elements `[3,6..15]` to set a step size of 3.",
                    explanation: "`[3,6..15]` steps by `6 - 3 = 3` up to `15`, and `reverse` flips it to `[15,12,9,6,3]`.",
                    ghciTrySnippet: "reverse [3,6..15]"
                ),
                HaskellExercise(
                    id: "m2_l1_q4",
                    module: .lists,
                    lessonId: "m2_l1",
                    kind: .multipleChoice,
                    prompt: "What does `head (tail [10, 20, 30, 40])` return?",
                    codeSnippet: "head (tail [10, 20, 30, 40])",
                    options: ["20", "10", "[20,30,40]", "30"],
                    tokens: [],
                    correctAnswer: "20",
                    hint: "Compute `tail` first, then take the `head` of that result.",
                    explanation: "`tail [10,20,30,40]` is `[20,30,40]`, and its `head` is `20`.",
                    ghciTrySnippet: "head (tail [10, 20, 30, 40])"
                )
            ]
        ),
        HaskellLesson(
            id: "m2_l2",
            module: .lists,
            number: 5,
            title: "List Comprehensions",
            subtitle: "Declarative set-builder notation for transforming and filtering",
            estimatedMinutes: 5,
            xpReward: 50,
            diagramKind: .consCells,
            concepts: [
                ConceptCard(
                    id: "m2_l2_c1",
                    heading: "Generators & Predicates",
                    explanation: "Inspired by mathematical set notation, a list comprehension has an output expression, a `|` separator, one or more generators (`x <- list`), and optional boolean filters (predicates).",
                    codeSample: "[x * x | x <- [1..6], even x]",
                    ghciOutput: "[4,16,36]",
                    keyTakeaway: "Read `[expr | x <- xs, cond]` as \"expr for each x in xs where cond holds\"."
                ),
                ConceptCard(
                    id: "m2_l2_c2",
                    heading: "Multiple Generators",
                    explanation: "Listing two generators produces all combinations (a Cartesian product), where the rightmost generator varies fastest—just like nested loops without mutable indices.",
                    codeSample: "[(x, y) | x <- [1, 2], y <- ['a', 'b']]",
                    ghciOutput: "[(1,'a'),(1,'b'),(2,'a'),(2,'b')]",
                    keyTakeaway: "Multiple generators express nested combinations in a single readable line."
                )
            ],
            exercises: [
                HaskellExercise(
                    id: "m2_l2_q1",
                    module: .lists,
                    lessonId: "m2_l2",
                    kind: .multipleChoice,
                    prompt: "What does this list comprehension produce?",
                    codeSnippet: "[x * 10 | x <- [1..5], odd x]",
                    options: ["[10,30,50]", "[20,40]", "[10,20,30,40,50]", "[1,3,5]"],
                    tokens: [],
                    correctAnswer: "[10,30,50]",
                    hint: "Filter `[1..5]` down to odd numbers (`1, 3, 5`), then multiply each by 10.",
                    explanation: "The odd values in `[1..5]` are `1`, `3`, and `5`; multiplying each by `10` yields `[10,30,50]`.",
                    ghciTrySnippet: "[x * 10 | x <- [1..5], odd x]"
                ),
                HaskellExercise(
                    id: "m2_l2_q2",
                    module: .lists,
                    lessonId: "m2_l2",
                    kind: .codeBuilder,
                    prompt: "Build a list comprehension that doubles every number `x` from `[1..8]` that is greater than 4.",
                    codeSnippet: nil,
                    options: [],
                    tokens: ["[x * 2", "|", "x <- [1..8],", "x > 4]", "x < 4]", "->"],
                    correctAnswer: "[x * 2 | x <- [1..8], x > 4]",
                    hint: "Output `x * 2`, then `|`, then generator `x <- [1..8],`, then predicate `x > 4]`.",
                    explanation: "Values `5, 6, 7, 8` pass `x > 4`, producing `[10,12,14,16]`.",
                    ghciTrySnippet: "[x * 2 | x <- [1..8], x > 4]"
                ),
                HaskellExercise(
                    id: "m2_l2_q3",
                    module: .lists,
                    lessonId: "m2_l2",
                    kind: .multipleChoice,
                    prompt: "How many pairs are in `[(x, y) | x <- [1..3], y <- [1..2]]`?",
                    codeSnippet: "length [(x, y) | x <- [1..3], y <- [1..2]]",
                    options: ["6", "5", "3", "9"],
                    tokens: [],
                    correctAnswer: "6",
                    hint: "Every element of `[1..3]` pairs with every element of `[1..2]`.",
                    explanation: "3 choices for `x` times 2 choices for `y` gives 6 tuples total.",
                    ghciTrySnippet: "length [(x, y) | x <- [1..3], y <- [1..2]]"
                ),
                HaskellExercise(
                    id: "m2_l2_q4",
                    module: .lists,
                    lessonId: "m2_l2",
                    kind: .multipleChoice,
                    prompt: "What does `[c | c <- \"Haskell\", c /= 'l']` evaluate to?",
                    codeSnippet: "[c | c <- \"Haskell\", c /= 'l']",
                    options: ["\"Haske\"", "\"ll\"", "\"Haskell\"", "Type error"],
                    tokens: [],
                    correctAnswer: "\"Haske\"",
                    hint: "Remember a String is a `[Char]`, so comprehensions work directly on strings!",
                    explanation: "Removing every `'l'` character from `\"Haskell\"` leaves `\"Haske\"`.",
                    ghciTrySnippet: "[c | c <- \"Haskell\", c /= 'l']"
                )
            ]
        ),
        HaskellLesson(
            id: "m2_l3",
            module: .lists,
            number: 6,
            title: "Tuples, Zip & Lazy Infinite Lists",
            subtitle: "Non-strict evaluation lets you work safely with infinite streams",
            estimatedMinutes: 5,
            xpReward: 55,
            diagramKind: .consCells,
            concepts: [
                ConceptCard(
                    id: "m2_l3_c1",
                    heading: "Tuples & zip",
                    explanation: "Unlike lists, tuples have a fixed length baked into their type and can mix different element types. `fst` and `snd` extract elements of a 2-tuple (pair), and `zip` combines two lists element-by-element into pairs.",
                    codeSample: "fst (\"Haskell\", 1990)            -- \"Haskell\"\nsnd (\"Haskell\", 1990)            -- 1990\nzip [1, 2, 3] [\"a\", \"b\", \"c\"]    -- [(1,\"a\"),(2,\"b\"),(3,\"c\")]",
                    ghciOutput: "zip [1..3] [\"a\",\"b\"]  ==>  [(1,\"a\"),(2,\"b\")]",
                    keyTakeaway: "`zip` stops as soon as the shorter list runs out—even if the other list is infinite!"
                ),
                ConceptCard(
                    id: "m2_l3_c2",
                    heading: "Lazy Evaluation & Infinite Streams",
                    explanation: "Haskell evaluates expressions lazily (call-by-need): values are computed only when demanded. That means `[1..]` (all positive integers) or `repeat 7` are completely legal—as long as you only demand a finite prefix with `take` or `zip`.",
                    codeSample: "take 5 [1..]                 -- [1,2,3,4,5]\ntake 4 (repeat \"λ\")          -- [\"λ\",\"λ\",\"λ\",\"λ\"]\nzip [1..] [\"Mon\",\"Tue\",\"Wed\"] -- [(1,\"Mon\"),(2,\"Tue\"),(3,\"Wed\")]",
                    ghciOutput: "take 5 [1..]  ==>  [1,2,3,4,5]",
                    keyTakeaway: "Laziness separates generating data from deciding how much of it to consume."
                )
            ],
            exercises: [
                HaskellExercise(
                    id: "m2_l3_q1",
                    module: .lists,
                    lessonId: "m2_l3",
                    kind: .multipleChoice,
                    prompt: "What does `zip [1..] [\"a\", \"b\", \"c\"]` evaluate to?",
                    codeSnippet: "zip [1..] [\"a\", \"b\", \"c\"]",
                    options: [
                        "[(1,\"a\"),(2,\"b\"),(3,\"c\")]",
                        "Infinite loop / crash",
                        "[(1,\"a\")]",
                        "Type error"
                    ],
                    tokens: [],
                    correctAnswer: "[(1,\"a\"),(2,\"b\"),(3,\"c\")]",
                    hint: "Laziness only pulls 3 numbers from `[1..]` because the second list has length 3.",
                    explanation: "`zip` consumes one element from each list at a time and terminates as soon as either list ends.",
                    ghciTrySnippet: "zip [1..] [\"a\", \"b\", \"c\"]"
                ),
                HaskellExercise(
                    id: "m2_l3_q2",
                    module: .lists,
                    lessonId: "m2_l3",
                    kind: .typeMatcher,
                    prompt: "What is the polymorphic type of `fst`?",
                    codeSnippet: "fst (42, \"answer\")  ==>  42",
                    options: [
                        "(a, b) -> a",
                        "(a, b) -> b",
                        "[a] -> a",
                        "a -> b -> (a, b)"
                    ],
                    tokens: [],
                    correctAnswer: "(a, b) -> a",
                    hint: "`fst` accepts a pair of any two types `a` and `b` and returns the first component.",
                    explanation: "`fst :: (a, b) -> a` works on pairs of any types, preserving the exact type `a`.",
                    ghciTrySnippet: ":t fst"
                ),
                HaskellExercise(
                    id: "m2_l3_q3",
                    module: .lists,
                    lessonId: "m2_l3",
                    kind: .codeBuilder,
                    prompt: "Assemble an expression that takes the first 5 even positive integers from an infinite stream.",
                    codeSnippet: nil,
                    options: [],
                    tokens: ["take", "5", "[2,4..]", "drop", "[1..5]", "repeat"],
                    correctAnswer: "take 5 [2,4..]",
                    hint: "`[2,4..]` defines the infinite stream of even positive integers; slice 5 with `take`.",
                    explanation: "`[2,4..]` lazily generates `2, 4, 6, 8, 10, ...`, and `take 5` evaluates only the first five: `[2,4,6,8,10]`.",
                    ghciTrySnippet: "take 5 [2,4..]"
                ),
                HaskellExercise(
                    id: "m2_l3_q4",
                    module: .lists,
                    lessonId: "m2_l3",
                    kind: .bugHunt,
                    prompt: "Which of these will NOT terminate in GHCi?",
                    codeSnippet: nil,
                    options: [
                        "length [1..]",
                        "take 3 [1..]",
                        "head [1..]",
                        "zip [1..] [10, 20]"
                    ],
                    tokens: [],
                    correctAnswer: "length [1..]",
                    hint: "Which function must walk all the way to the end of the list to return an answer?",
                    explanation: "`head`, `take 3`, and `zip` with a finite list all inspect only a finite prefix. `length` must traverse every element to count them, so `length [1..]` runs forever.",
                    ghciTrySnippet: "head [1..]"
                )
            ]
        )
    ]

    // MARK: - Module 3: Pattern Matching & Recursion

    static let recursionLessons: [HaskellLesson] = [
        HaskellLesson(
            id: "m3_l1",
            module: .recursion,
            number: 7,
            title: "Pattern Matching Essentials",
            subtitle: "Deconstruct values cleanly by matching their structure",
            estimatedMinutes: 5,
            xpReward: 50,
            diagramKind: .recursionTrace,
            concepts: [
                ConceptCard(
                    id: "m3_l1_c1",
                    heading: "Top-to-Bottom Equations",
                    explanation: "Functions in Haskell can be defined with multiple equations matched from top to bottom. Specific patterns come first, and `_` is the wildcard pattern that matches anything you don't need to name.",
                    codeSample: "lucky :: Int -> String\nlucky 7 = \"Jackpot!\"\nlucky _ = \"Try again\"",
                    ghciOutput: "lucky 7  ==>  \"Jackpot!\"",
                    keyTakeaway: "Always put specific patterns above catch-all patterns like `x` or `_`."
                ),
                ConceptCard(
                    id: "m3_l1_c2",
                    heading: "Deconstructing Lists with (x:xs)",
                    explanation: "Since every non-empty list is built with `:`, pattern matching `(x:xs)` safely splits it into its head `x` and tail `xs` without ever calling the unsafe `head` function!",
                    codeSample: "describeList :: [a] -> String\ndescribeList []      = \"Empty\"\ndescribeList [x]     = \"Singleton\"\ndescribeList (x:y:_) = \"At least two\"",
                    ghciOutput: "describeList [1,2,3]  ==>  \"At least two\"",
                    keyTakeaway: "Pattern matching `(x:xs)` is idiomatic, readable, and lets GHC warn about missing cases."
                )
            ],
            exercises: [
                HaskellExercise(
                    id: "m3_l1_q1",
                    module: .recursion,
                    lessonId: "m3_l1",
                    kind: .multipleChoice,
                    prompt: "Given `second (_:y:_) = y`, what does `second [10, 20, 30]` return?",
                    codeSnippet: "second :: [a] -> a\nsecond (_:y:_) = y",
                    options: ["20", "10", "[20,30]", "30"],
                    tokens: [],
                    correctAnswer: "20",
                    hint: "The first `_` matches `10`, `y` matches the second element, and the trailing `_` matches `[30]`.",
                    explanation: "`[10,20,30]` is `10 : 20 : [30]`, so `(_:y:_)` binds `y = 20`.",
                    ghciTrySnippet: nil
                ),
                HaskellExercise(
                    id: "m3_l1_q2",
                    module: .recursion,
                    lessonId: "m3_l1",
                    kind: .bugHunt,
                    prompt: "Why does `greet \"Alice\"` return \"Hello stranger\" in this buggy definition?",
                    codeSnippet: "greet _       = \"Hello stranger\"\ngreet \"Alice\" = \"Welcome back, Alice!\"",
                    options: [
                        "Patterns are matched top-to-bottom, so `_` catches everything first.",
                        "Strings cannot be pattern-matched in Haskell.",
                        "`_ ` only matches empty strings.",
                        "A guard is required to match strings."
                    ],
                    tokens: [],
                    correctAnswer: "Patterns are matched top-to-bottom, so `_` catches everything first.",
                    hint: "Look closely at the order of the two equations.",
                    explanation: "GHC checks equations in order. Placing the catch-all `_` first makes the `\"Alice\"` branch completely unreachable!",
                    ghciTrySnippet: nil
                ),
                HaskellExercise(
                    id: "m3_l1_q3",
                    module: .recursion,
                    lessonId: "m3_l1",
                    kind: .codeBuilder,
                    prompt: "Build a pattern-matching clause that extracts the head `x` of a non-empty list and ignores its tail.",
                    codeSnippet: nil,
                    options: [],
                    tokens: ["safeFirst", "(x:_)", "=", "x", "xs", "(x:xs)", "[]"],
                    correctAnswer: "safeFirst (x:_) = x",
                    hint: "Wrap the cons pattern in parentheses and use `_` for the unused tail.",
                    explanation: "`safeFirst (x:_) = x` matches any non-empty list and binds only its first element.",
                    ghciTrySnippet: nil
                ),
                HaskellExercise(
                    id: "m3_l1_q4",
                    module: .recursion,
                    lessonId: "m3_l1",
                    kind: .multipleChoice,
                    prompt: "Which list matches the pattern `(x:[])`?",
                    codeSnippet: "matchOne (x:[]) = x",
                    options: [
                        "A list with exactly one element, e.g. [42]",
                        "An empty list []",
                        "Any non-empty list of any length",
                        "A list with at least two elements"
                    ],
                    tokens: [],
                    correctAnswer: "A list with exactly one element, e.g. [42]",
                    hint: "`x : []` is literally the desugared form of `[x]`.",
                    explanation: "`x : []` matches a single head `x` followed by the empty tail `[]`—a 1-element list.",
                    ghciTrySnippet: "42 : []"
                )
            ]
        ),
        HaskellLesson(
            id: "m3_l2",
            module: .recursion,
            number: 8,
            title: "Thinking Recursively",
            subtitle: "Base cases, structural induction, and tail accumulators",
            estimatedMinutes: 6,
            xpReward: 55,
            diagramKind: .recursionTrace,
            concepts: [
                ConceptCard(
                    id: "m3_l2_c1",
                    heading: "Base Case + Inductive Step",
                    explanation: "Haskell has no `for` or `while` loops! Instead, you define what happens on the simplest input (the base case, like `0` or `[]`), and define larger inputs in terms of smaller ones.",
                    codeSample: "fact :: Integer -> Integer\nfact 0 = 1\nfact n = n * fact (n - 1)\n\nmySum :: [Int] -> Int\nmySum []     = 0\nmySum (x:xs) = x + mySum xs",
                    ghciOutput: "fact 5  ==>  120",
                    keyTakeaway: "Every recursive function needs a terminating base case and a step that shrinks toward it."
                ),
                ConceptCard(
                    id: "m3_l2_c2",
                    heading: "Structural Recursion on Lists",
                    explanation: "Most list functions follow one clean skeleton: handle `[]` for the base case, and combine `x` with a recursive call on `xs`. You can also thread an accumulator parameter for O(n) reversal.",
                    codeSample: "myLen :: [a] -> Int\nmyLen []     = 0\nmyLen (_:xs) = 1 + myLen xs\n\nrevAcc :: [a] -> [a] -> [a]\nrevAcc acc []     = acc\nrevAcc acc (x:xs) = revAcc (x:acc) xs",
                    ghciOutput: "myLen \"Haskell\"  ==>  7",
                    keyTakeaway: "Match `[]` and `(x:xs)` to guarantee structural progress toward termination."
                )
            ],
            exercises: [
                HaskellExercise(
                    id: "m3_l2_q1",
                    module: .recursion,
                    lessonId: "m3_l2",
                    kind: .multipleChoice,
                    prompt: "What does `mystery [1, 2, 3, 4]` evaluate to?",
                    codeSnippet: "mystery []     = 1\nmystery (x:xs) = x * mystery xs",
                    options: ["24", "10", "0", "12"],
                    tokens: [],
                    correctAnswer: "24",
                    hint: "Trace: `1 * (2 * (3 * (4 * 1)))`.",
                    explanation: "`mystery` computes the product of a list! The identity element for multiplication is `1`, so `1 * 2 * 3 * 4 * 1 = 24`.",
                    ghciTrySnippet: "product [1, 2, 3, 4]"
                ),
                HaskellExercise(
                    id: "m3_l2_q2",
                    module: .recursion,
                    lessonId: "m3_l2",
                    kind: .codeBuilder,
                    prompt: "Assemble the recursive step for `myLength` on a non-empty list.",
                    codeSnippet: "myLength [] = 0",
                    options: [],
                    tokens: ["myLength", "(_:xs)", "=", "1", "+", "myLength", "xs", "x"],
                    correctAnswer: "myLength (_:xs) = 1 + myLength xs",
                    hint: "You don't need the head element's value—count 1 for it plus the length of `xs`.",
                    explanation: "Each `(_:xs)` step adds `1` and recurses on the strictly shorter tail `xs` until reaching `[]`.",
                    ghciTrySnippet: "length [10, 20, 30, 40]"
                ),
                HaskellExercise(
                    id: "m3_l2_q3",
                    module: .recursion,
                    lessonId: "m3_l2",
                    kind: .bugHunt,
                    prompt: "What goes wrong if you call `mySum [1, 2, 3]` with this base case?",
                    codeSnippet: "mySum []     = 1\nmySum (x:xs) = x + mySum xs",
                    options: [
                        "Every result is off by +1 because the empty sum should be `0`.",
                        "It causes infinite recursion.",
                        "It fails to compile with a type error.",
                        "It returns `0` for every list."
                    ],
                    tokens: [],
                    correctAnswer: "Every result is off by +1 because the empty sum should be `0`.",
                    hint: "What is the identity element for addition?",
                    explanation: "`1 + 2 + 3 + 1 = 7` instead of `6`. The base case of summation must be the additive identity `0`.",
                    ghciTrySnippet: "sum [1, 2, 3]"
                ),
                HaskellExercise(
                    id: "m3_l2_q4",
                    module: .recursion,
                    lessonId: "m3_l2",
                    kind: .multipleChoice,
                    prompt: "What does `revAcc [] [1, 2, 3]` evaluate to?",
                    codeSnippet: "revAcc acc []     = acc\nrevAcc acc (x:xs) = revAcc (x:acc) xs",
                    options: ["[3,2,1]", "[1,2,3]", "[3,1,2]", "[]"],
                    tokens: [],
                    correctAnswer: "[3,2,1]",
                    hint: "Follow `acc`: `[]` -> `[1]` -> `[2,1]` -> `[3,2,1]`.",
                    explanation: "Prepending each head onto `acc` reverses the list in O(n) linear time!",
                    ghciTrySnippet: "reverse [1, 2, 3]"
                )
            ]
        ),
        HaskellLesson(
            id: "m3_l3",
            module: .recursion,
            number: 9,
            title: "case Expressions & As-Patterns",
            subtitle: "Inline pattern matching anywhere an expression is expected",
            estimatedMinutes: 5,
            xpReward: 55,
            diagramKind: .recursionTrace,
            concepts: [
                ConceptCard(
                    id: "m3_l3_c1",
                    heading: "case ... of Expressions",
                    explanation: "Function-level pattern matching is actually syntactic sugar for `case ... of`. Because `case` is an expression, you can pattern-match inside `let`, lambdas, or the middle of another expression.",
                    codeSample: "safeHead :: [a] -> a -> a\nsafeHead xs fallback = case xs of\n  []    -> fallback\n  (x:_) -> x",
                    ghciOutput: "safeHead [] 0  ==>  0",
                    keyTakeaway: "Use `case expr of` whenever you want to branch on a value's shape inline."
                ),
                ConceptCard(
                    id: "m3_l3_c2",
                    heading: "As-Patterns with @",
                    explanation: "An as-pattern like `all@(x:xs)` lets you break a value apart while keeping a name for the original whole value—avoiding rebuilding `x:xs`.",
                    codeSample: "firstLetter :: String -> String\nfirstLetter \"\"         = \"Empty string\"\nfirstLetter all@(x:_) = \"First of \" ++ all ++ \" is \" ++ [x]",
                    ghciOutput: "firstLetter \"GHC\"  ==>  \"First of GHC is G\"",
                    keyTakeaway: "Write `whole@(part1:part2)` to access both the entire value and its pieces."
                )
            ],
            exercises: [
                HaskellExercise(
                    id: "m3_l3_q1",
                    module: .recursion,
                    lessonId: "m3_l3",
                    kind: .multipleChoice,
                    prompt: "What does `dupHead [5, 6, 7]` return?",
                    codeSnippet: "dupHead :: [a] -> [a]\ndupHead []         = []\ndupHead xs@(x:_)   = x : xs",
                    options: ["[5,5,6,7]", "[5,6,7]", "[5,5]", "[6,7]"],
                    tokens: [],
                    correctAnswer: "[5,5,6,7]",
                    hint: "`xs` refers to the entire list `[5,6,7]`, and `x` is `5`.",
                    explanation: "The as-pattern binds `xs = [5,6,7]` and `x = 5`, so `x : xs` yields `[5,5,6,7]`.",
                    ghciTrySnippet: "let xs = [5,6,7] in head xs : xs"
                ),
                HaskellExercise(
                    id: "m3_l3_q2",
                    module: .recursion,
                    lessonId: "m3_l3",
                    kind: .codeBuilder,
                    prompt: "Build the `case` branch that matches an empty list and returns `0`.",
                    codeSnippet: "case xs of ...",
                    options: [],
                    tokens: ["[]", "->", "0", "=", "(x:_)", "=>"],
                    correctAnswer: "[] -> 0",
                    hint: "`case` branches use `->` (not `=`) between pattern and result.",
                    explanation: "Function equations use `=`, whereas `case ... of` alternatives always use `->`.",
                    ghciTrySnippet: nil
                ),
                HaskellExercise(
                    id: "m3_l3_q3",
                    module: .recursion,
                    lessonId: "m3_l3",
                    kind: .bugHunt,
                    prompt: "Why does GHC reject this `case` expression?",
                    codeSnippet: "classify xs = case xs of\n  []    = \"none\"\n  (x:_) = \"some\"",
                    options: [
                        "`case` branches must use `->` instead of `=`.",
                        "`case` cannot match lists.",
                        "`xs` must be wrapped in parentheses.",
                        "`of` should be replaced by `in`."
                    ],
                    tokens: [],
                    correctAnswer: "`case` branches must use `->` instead of `=`.",
                    hint: "Compare `case` syntax to lambda syntax—both use arrows.",
                    explanation: "In `case expr of`, each branch separates its pattern from its expression with `->`: `[] -> \"none\"`.",
                    ghciTrySnippet: nil
                ),
                HaskellExercise(
                    id: "m3_l3_q4",
                    module: .recursion,
                    lessonId: "m3_l3",
                    kind: .typeMatcher,
                    prompt: "What is the most general type of `safeHead`?",
                    codeSnippet: "safeHead xs fallback = case xs of\n  []    -> fallback\n  (x:_) -> x",
                    options: [
                        "[a] -> a -> a",
                        "[Int] -> Int -> Bool",
                        "[a] -> [a] -> a",
                        "a -> [a] -> [a]"
                    ],
                    tokens: [],
                    correctAnswer: "[a] -> a -> a",
                    hint: "Both branches of a `case` must return the same type `a`.",
                    explanation: "`xs` has type `[a]`, `x` has type `a`, so `fallback` and the return value must both have type `a`.",
                    ghciTrySnippet: nil
                )
            ]
        )
    ]
}
