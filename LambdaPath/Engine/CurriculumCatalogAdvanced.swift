import Foundation

extension CurriculumCatalog {

    // MARK: - Module 4: Higher-Order FP

    static let higherOrderLessons: [HaskellLesson] = [
        HaskellLesson(
            id: "m4_l1",
            module: .higherOrder,
            number: 10,
            title: "Currying & Operator Sections",
            subtitle: "Every multi-argument function is really a chain of 1-arg functions",
            estimatedMinutes: 5,
            xpReward: 55,
            diagramKind: .hofPipeline,
            concepts: [
                ConceptCard(
                    id: "m4_l1_c1",
                    heading: "Partial Application for Free",
                    explanation: "In Haskell, `->` is right-associative, so `Int -> Int -> Int` is literally `Int -> (Int -> Int)`. Passing just one argument to `add :: Int -> Int -> Int` returns a brand-new function waiting for the second argument!",
                    codeSample: "add :: Int -> Int -> Int\nadd x y = x + y\n\naddTen :: Int -> Int\naddTen = add 10",
                    ghciOutput: "addTen 7  ==>  17",
                    keyTakeaway: "Calling a function with fewer arguments creates a specialized reusable function."
                ),
                ConceptCard(
                    id: "m4_l1_c2",
                    heading: "Operator Sections",
                    explanation: "Infix operators can be partially applied on either side by wrapping them in parentheses. `(+10)` adds 10, `(*2)` doubles, and `(100 /)` divides 100 by its argument.",
                    codeSample: "(* 3) 7         -- 21\n(> 5) 8         -- True\n(10 -) 3        -- 7\n(++ \"!\") \"Hi\"   -- \"Hi!\"",
                    ghciOutput: "(++ \"!\") \"Pure\"  ==>  \"Pure!\"",
                    keyTakeaway: "Sections like `(*2)` and `(> 0)` eliminate boilerplate lambdas cleanly."
                )
            ],
            exercises: [
                HaskellExercise(
                    id: "m4_l1_q1",
                    module: .higherOrder,
                    lessonId: "m4_l1",
                    kind: .multipleChoice,
                    prompt: "What does `map (10 -) [1, 3, 5]` evaluate to?",
                    codeSnippet: "map (10 -) [1, 3, 5]",
                    options: ["[9,7,5]", "[-9,-7,-5]", "[11,13,15]", "Type error"],
                    tokens: [],
                    correctAnswer: "[9,7,5]",
                    hint: "In `(10 -)`, `10` is on the left side of subtraction: `\\x -> 10 - x`.",
                    explanation: "Applying `\\x -> 10 - x` to `1`, `3`, and `5` yields `[9,7,5]`.",
                    ghciTrySnippet: "map (10 -) [1, 3, 5]"
                ),
                HaskellExercise(
                    id: "m4_l1_q2",
                    module: .higherOrder,
                    lessonId: "m4_l1",
                    kind: .typeMatcher,
                    prompt: "Given `max :: Ord a => a -> a -> a`, what is the type of `max 10` (with `10 :: Int`)?",
                    codeSnippet: "clampMin = max 10",
                    options: [
                        "Int -> Int",
                        "Int -> Int -> Int",
                        "Int",
                        "(Int, Int) -> Int"
                    ],
                    tokens: [],
                    correctAnswer: "Int -> Int",
                    hint: "Supplying the first `Int` peels off the leftmost `Int ->`.",
                    explanation: "Because `Int -> (Int -> Int)` is curried, supplying one `Int` leaves a function `Int -> Int`.",
                    ghciTrySnippet: "let clampMin = max 10 in clampMin 4"
                ),
                HaskellExercise(
                    id: "m4_l1_q3",
                    module: .higherOrder,
                    lessonId: "m4_l1",
                    kind: .codeBuilder,
                    prompt: "Build an expression using an operator section to append `\"!\"` to every string in `[\"hi\", \"fp\"]`.",
                    codeSnippet: nil,
                    options: [],
                    tokens: ["map", "(++ \"!\")", "[\"hi\", \"fp\"]", "(\"!\" ++)", "filter"],
                    correctAnswer: "map (++ \"!\") [\"hi\", \"fp\"]",
                    hint: "Put `\"!\"` on the right of `++` so each string comes first.",
                    explanation: "`(++ \"!\")` means `\\s -> s ++ \"!\"`, turning `[\"hi\", \"fp\"]` into `[\"hi!\", \"fp!\"]`.",
                    ghciTrySnippet: "map (++ \"!\") [\"hi\", \"fp\"]"
                ),
                HaskellExercise(
                    id: "m4_l1_q4",
                    module: .higherOrder,
                    lessonId: "m4_l1",
                    kind: .bugHunt,
                    prompt: "Why does `map (-1) [1, 2, 3]` fail to type-check in GHC?",
                    codeSnippet: "map (-1) [1, 2, 3]",
                    options: [
                        "`(-1)` is parsed as the negative number -1, not a subtraction section (use `subtract 1`).",
                        "`map` cannot work on negative numbers.",
                        "`1` needs to be a Double.",
                        "`map` requires parentheses around `[1, 2, 3]`."
                    ],
                    tokens: [],
                    correctAnswer: "`(-1)` is parsed as the negative number -1, not a subtraction section (use `subtract 1`).",
                    hint: "How does Haskell distinguish the unary minus literal `(-1)` from a section?",
                    explanation: "Haskell parses `(-1)` as the integer `-1`, not `\\x -> x - 1`. Use `subtract 1` or `(\\x -> x - 1)` instead!",
                    ghciTrySnippet: "map (\\x -> x - 1) [1, 2, 3]"
                )
            ]
        ),
        HaskellLesson(
            id: "m4_l2",
            module: .higherOrder,
            number: 11,
            title: "Lambdas, map & filter",
            subtitle: "Replace manual recursion with composable list combinators",
            estimatedMinutes: 5,
            xpReward: 60,
            diagramKind: .hofPipeline,
            concepts: [
                ConceptCard(
                    id: "m4_l2_c1",
                    heading: "Anonymous Lambdas (\\x -> ...)",
                    explanation: "A backslash `\\` looks like the Greek letter λ! Lambdas let you write one-off anonymous functions inline without giving them a top-level name.",
                    codeSample: "(\\x -> x * x + 1) 5         -- 26\nzipWith (\\x y -> x + y) [1,2] [10,20]  -- [11,22]",
                    ghciOutput: "(\\x -> x * x + 1) 5  ==>  26",
                    keyTakeaway: "Write `\\arg1 arg2 -> body` for quick inline functions."
                ),
                ConceptCard(
                    id: "m4_l2_c2",
                    heading: "map & filter",
                    explanation: "`map` transforms every element of a list without changing its length; `filter` keeps only elements satisfying a predicate (`a -> Bool`). Together they replace most imperative loops.",
                    codeSample: "map    :: (a -> b) -> [a] -> [b]\nfilter :: (a -> Bool) -> [a] -> [a]\n\nmap (*2) (filter even [1..6])   -- [4,8,12]",
                    ghciOutput: "map (*2) (filter even [1..6])  ==>  [4,8,12]",
                    keyTakeaway: "`map` changes element values (and even types); `filter` keeps a subset of the same type."
                )
            ],
            exercises: [
                HaskellExercise(
                    id: "m4_l2_q1",
                    module: .higherOrder,
                    lessonId: "m4_l2",
                    kind: .typeMatcher,
                    prompt: "What is the type signature of `filter`?",
                    codeSnippet: "filter even [1..6]  ==>  [2,4,6]",
                    options: [
                        "(a -> Bool) -> [a] -> [a]",
                        "(a -> b) -> [a] -> [b]",
                        "Bool -> [a] -> [a]",
                        "[a] -> (a -> Bool) -> [a]"
                    ],
                    tokens: [],
                    correctAnswer: "(a -> Bool) -> [a] -> [a]",
                    hint: "Its first argument is a predicate testing each `a`, and the output keeps the same element type `a`.",
                    explanation: "`filter :: (a -> Bool) -> [a] -> [a]` takes a predicate and a list, returning a list of matching elements.",
                    ghciTrySnippet: ":t filter"
                ),
                HaskellExercise(
                    id: "m4_l2_q2",
                    module: .higherOrder,
                    lessonId: "m4_l2",
                    kind: .multipleChoice,
                    prompt: "What does `map (\\x -> x * x) (filter (> 2) [1..5])` return?",
                    codeSnippet: "map (\\x -> x * x) (filter (> 2) [1..5])",
                    options: ["[9,16,25]", "[4,9,16,25]", "[1,4,9,16,25]", "[3,4,5]"],
                    tokens: [],
                    correctAnswer: "[9,16,25]",
                    hint: "`filter (> 2) [1..5]` keeps `[3, 4, 5]`, then the lambda squares each element.",
                    explanation: "Squaring `3`, `4`, and `5` gives `[9,16,25]`.",
                    ghciTrySnippet: "map (\\x -> x * x) (filter (> 2) [1..5])"
                ),
                HaskellExercise(
                    id: "m4_l2_q3",
                    module: .higherOrder,
                    lessonId: "m4_l2",
                    kind: .codeBuilder,
                    prompt: "Build an expression that keeps only odd numbers in `[1..7]` and adds `1` to each.",
                    codeSnippet: nil,
                    options: [],
                    tokens: ["map", "(+1)", "$", "filter", "odd", "[1..7]", "even", "(*2)"],
                    correctAnswer: "map (+1) $ filter odd [1..7]",
                    hint: "Use `map (+1) $ filter odd [1..7]` (or parenthesize the filter).",
                    explanation: "`filter odd [1..7]` gives `[1,3,5,7]`, and `map (+1)` turns it into `[2,4,6,8]`.",
                    ghciTrySnippet: "map (+1) $ filter odd [1..7]"
                ),
                HaskellExercise(
                    id: "m4_l2_q4",
                    module: .higherOrder,
                    lessonId: "m4_l2",
                    kind: .multipleChoice,
                    prompt: "What does `map length [\"hi\", \"lambda\", \"fp\"]` evaluate to?",
                    codeSnippet: "map length [\"hi\", \"lambda\", \"fp\"]",
                    options: ["[2,6,2]", "10", "[\"2\",\"6\",\"2\"]", "Type error"],
                    tokens: [],
                    correctAnswer: "[2,6,2]",
                    hint: "`map` can change the element type from `String` to `Int`!",
                    explanation: "Applying `length` to each string transforms `[String]` into `[Int]`: `[2,6,2]`.",
                    ghciTrySnippet: "map length [\"hi\", \"lambda\", \"fp\"]"
                )
            ]
        ),
        HaskellLesson(
            id: "m4_l3",
            module: .higherOrder,
            number: 12,
            title: "Folds, Composition (.) & $",
            subtitle: "Reduce lists to values and wire clean point-free pipelines",
            estimatedMinutes: 6,
            xpReward: 65,
            diagramKind: .hofPipeline,
            concepts: [
                ConceptCard(
                    id: "m4_l3_c1",
                    heading: "Collapsing Lists with foldr & foldl",
                    explanation: "Folds reduce a list into a single summary value using a combining function and a starting accumulator. `foldr f z [a,b,c]` replaces `:` with `f` and `[]` with `z`: `f a (f b (f c z))`. `foldl` folds left-to-right.",
                    codeSample: "foldr (+) 0 [1, 2, 3, 4]    -- 10\nfoldl (*) 1 [2, 3, 4]       -- 24\nfoldr (:) [] [1, 2, 3]      -- [1,2,3]",
                    ghciOutput: "foldr (+) 0 [1..4]  ==>  10",
                    keyTakeaway: "Think of `foldr f z` as swapping every `:` in a list with `f` and `[]` with `z`."
                ),
                ConceptCard(
                    id: "m4_l3_c2",
                    heading: "Function Composition (.) & Application ($)",
                    explanation: "`(f . g) x` equals `f (g x)`—it builds a pipeline flowing right-to-left. `$` has the lowest precedence and is right-associative, letting you eliminate ugly nested parentheses.",
                    codeSample: "(.) :: (b -> c) -> (a -> b) -> a -> c\n($) :: (a -> b) -> a -> b\n\nsum . map (*2) . filter even $ [1..6]  -- 24",
                    ghciOutput: "sum . map (*2) . filter even $ [1..6]  ==>  24",
                    keyTakeaway: "Chain transformations with `.` and feed the input once at the end with `$`."
                )
            ],
            exercises: [
                HaskellExercise(
                    id: "m4_l3_q1",
                    module: .higherOrder,
                    lessonId: "m4_l3",
                    kind: .multipleChoice,
                    prompt: "What does `foldr (-) 0 [10, 5, 2]` evaluate to?",
                    codeSnippet: "foldr (-) 0 [10, 5, 2]",
                    options: ["7", "-17", "3", "13"],
                    tokens: [],
                    correctAnswer: "7",
                    hint: "Expand right-associatively: `10 - (5 - (2 - 0))`.",
                    explanation: "`2 - 0 = 2`, then `5 - 2 = 3`, then `10 - 3 = 7`! Notice how `foldl (-) 0 [10,5,2]` would give `-17`.",
                    ghciTrySnippet: "foldr (-) 0 [10, 5, 2]"
                ),
                HaskellExercise(
                    id: "m4_l3_q2",
                    module: .higherOrder,
                    lessonId: "m4_l3",
                    kind: .typeMatcher,
                    prompt: "What is the type signature of function composition `(.)`?",
                    codeSnippet: "(f . g) x = f (g x)",
                    options: [
                        "(b -> c) -> (a -> b) -> a -> c",
                        "(a -> b) -> (b -> c) -> a -> c",
                        "(a -> a) -> a -> a",
                        "(a -> b) -> [a] -> [b]"
                    ],
                    tokens: [],
                    correctAnswer: "(b -> c) -> (a -> b) -> a -> c",
                    hint: "`g` runs first (`a -> b`), and its output feeds into `f` (`b -> c`).",
                    explanation: "`f` has type `b -> c` and `g` has type `a -> b`, so `f . g` produces a function `a -> c`.",
                    ghciTrySnippet: ":t (.)"
                ),
                HaskellExercise(
                    id: "m4_l3_q3",
                    module: .higherOrder,
                    lessonId: "m4_l3",
                    kind: .codeBuilder,
                    prompt: "Rewrite `sum (map (*3) [1..4])` cleanly without nested parentheses using `$`.",
                    codeSnippet: nil,
                    options: [],
                    tokens: ["sum", ".", "map", "(*3)", "$", "[1..4]", ">>="],
                    correctAnswer: "sum . map (*3) $ [1..4]",
                    hint: "Compose `sum` and `map (*3)` with `.`, then feed `[1..4]` with `$`.",
                    explanation: "`sum . map (*3) $ [1..4]` computes `3 + 6 + 9 + 12 = 30` with crisp point-free style.",
                    ghciTrySnippet: "sum . map (*3) $ [1..4]"
                ),
                HaskellExercise(
                    id: "m4_l3_q4",
                    module: .higherOrder,
                    lessonId: "m4_l3",
                    kind: .multipleChoice,
                    prompt: "What does `(reverse . take 3) [10, 20, 30, 40, 50]` return?",
                    codeSnippet: "(reverse . take 3) [10, 20, 30, 40, 50]",
                    options: ["[30,20,10]", "[50,40,30]", "[10,20,30]", "[40,50]"],
                    tokens: [],
                    correctAnswer: "[30,20,10]",
                    hint: "Composition executes right-to-left: `take 3` first, then `reverse`.",
                    explanation: "`take 3` yields `[10,20,30]`, and `reverse` turns it into `[30,20,10]`.",
                    ghciTrySnippet: "(reverse . take 3) [10, 20, 30, 40, 50]"
                )
            ]
        )
    ]

    // MARK: - Module 5: Algebraic Data Types & Typeclasses

    static let typesLessons: [HaskellLesson] = [
        HaskellLesson(
            id: "m5_l1",
            module: .types,
            number: 13,
            title: "Algebraic Data Types (data)",
            subtitle: "Model domain states precisely with Sum and Product types",
            estimatedMinutes: 5,
            xpReward: 60,
            diagramKind: .maybeBox,
            concepts: [
                ConceptCard(
                    id: "m5_l1_c1",
                    heading: "Sum Types & Product Types",
                    explanation: "The `data` keyword creates brand-new types. Separating constructors with `|` forms a **Sum type** (OR: a value is one of several choices). Attaching fields to a constructor forms a **Product type** (AND: holds all fields together). Type and constructor names MUST start with a capital letter.",
                    codeSample: "data Shape\n  = Circle Double\n  | Rect Double Double\n  deriving (Show, Eq)\n\narea :: Shape -> Double\narea (Circle r) = pi * r * r\narea (Rect w h) = w * h",
                    ghciOutput: "area (Rect 4 5)  ==>  20.0",
                    keyTakeaway: "ADTs make illegal states unrepresentable—pattern match every constructor safely."
                ),
                ConceptCard(
                    id: "m5_l1_c2",
                    heading: "Record Syntax & type vs newtype",
                    explanation: "Record syntax names fields and automatically generates accessor functions. `type` creates a lightweight alias (like `type String = [Char]`), while `newtype` wraps one field in a distinct zero-cost compile-time type.",
                    codeSample: "data User = User { userName :: String, userXP :: Int }\nnewtype UserId = UserId Int\ntype Score = Int",
                    ghciOutput: "userName (User \"Ada\" 120)  ==>  \"Ada\"",
                    keyTakeaway: "Use `type` for readability aliases, `newtype` for zero-overhead type safety, and `data` for rich models."
                )
            ],
            exercises: [
                HaskellExercise(
                    id: "m5_l1_q1",
                    module: .types,
                    lessonId: "m5_l1",
                    kind: .multipleChoice,
                    prompt: "Given `data Shape = Circle Double | Rect Double Double`, what is the type of the constructor `Circle`?",
                    codeSnippet: "data Shape = Circle Double | Rect Double Double",
                    options: [
                        "Double -> Shape",
                        "Shape -> Double",
                        "Shape",
                        "Double"
                    ],
                    tokens: [],
                    correctAnswer: "Double -> Shape",
                    hint: "Constructors with fields are ordinary functions that construct values of the data type!",
                    explanation: "`Circle` takes a `Double` radius and returns a `Shape`, so `Circle :: Double -> Shape`.",
                    ghciTrySnippet: nil
                ),
                HaskellExercise(
                    id: "m5_l1_q2",
                    module: .types,
                    lessonId: "m5_l1",
                    kind: .bugHunt,
                    prompt: "Why does GHC reject this `data` declaration?",
                    codeSnippet: "data light = red | yellow | green",
                    options: [
                        "Both the type name (`Light`) and all data constructors (`Red`, `Yellow`, `Green`) must start with uppercase letters.",
                        "Enum types cannot have more than two constructors.",
                        "Constructors must be separated by commas, not `|`.",
                        "`deriving (Show)` is mandatory for `data`."
                    ],
                    tokens: [],
                    correctAnswer: "Both the type name (`Light`) and all data constructors (`Red`, `Yellow`, `Green`) must start with uppercase letters.",
                    hint: "Lowercase identifiers are reserved for variables and type variables in Haskell.",
                    explanation: "Haskell uses capitalization syntactically: concrete types and constructors always start with an uppercase letter.",
                    ghciTrySnippet: nil
                ),
                HaskellExercise(
                    id: "m5_l1_q3",
                    module: .types,
                    lessonId: "m5_l1",
                    kind: .codeBuilder,
                    prompt: "Build a Sum type `Traffic` with constructors `Red`, `Amber`, and `Green`.",
                    codeSnippet: nil,
                    options: [],
                    tokens: ["data", "Traffic", "=", "Red", "|", "Amber", "|", "Green", "type"],
                    correctAnswer: "data Traffic = Red | Amber | Green",
                    hint: "Use `data`, an uppercase type name, `=`, and constructors separated by `|`.",
                    explanation: "`data Traffic = Red | Amber | Green` creates a closed 3-variant sum type.",
                    ghciTrySnippet: nil
                ),
                HaskellExercise(
                    id: "m5_l1_q4",
                    module: .types,
                    lessonId: "m5_l1",
                    kind: .multipleChoice,
                    prompt: "What is the key advantage of `newtype Email = Email String` over `type Email = String`?",
                    codeSnippet: "newtype Email = Email String",
                    options: [
                        "GHC treats `Email` as a distinct type (preventing accidental mix-ups with plain `String`) with zero runtime overhead.",
                        "`newtype` allows multiple constructors separated by `|`.",
                        "`newtype` makes `Email` mutable.",
                        "`type` cannot be used in function signatures."
                    ],
                    tokens: [],
                    correctAnswer: "GHC treats `Email` as a distinct type (preventing accidental mix-ups with plain `String`) with zero runtime overhead.",
                    hint: "`type` is merely a synonym; `newtype` creates a real distinct wrapper erased at runtime.",
                    explanation: "With `newtype`, passing a raw `String` where an `Email` is expected is caught at compile time, yet the wrapper costs nothing at runtime.",
                    ghciTrySnippet: nil
                )
            ]
        ),
        HaskellLesson(
            id: "m5_l2",
            module: .types,
            number: 14,
            title: "Typeclasses & Polymorphism",
            subtitle: "Ad-hoc polymorphism with Eq, Ord, Show, Num, and deriving",
            estimatedMinutes: 5,
            xpReward: 65,
            diagramKind: .maybeBox,
            concepts: [
                ConceptCard(
                    id: "m5_l2_c1",
                    heading: "Constraints with =>",
                    explanation: "A **typeclass** defines a set of behaviors (like Swift protocols or Rust traits). Everything to the left of `=>` is a class constraint restricting which types `a` can be used.",
                    codeSample: "(==) :: Eq a => a -> a -> Bool\n(<)  :: Ord a => a -> a -> Bool\nshow :: Show a => a -> String\nsum  :: Num a => [a] -> a",
                    ghciOutput: ":t (==)  ==>  Eq a => a -> a -> Bool",
                    keyTakeaway: "Read `Eq a =>` as \"for any type `a` that implements `Eq`\"."
                ),
                ConceptCard(
                    id: "m5_l2_c2",
                    heading: "Automatic deriving & Custom Instances",
                    explanation: "Adding `deriving (Eq, Ord, Show)` tells GHC to auto-generate equality, ordering, and string formatting for your custom `data` type. You can also write explicit `instance` blocks for custom behavior.",
                    codeSample: "data Priority = Low | Medium | High\n  deriving (Eq, Ord, Show)\n\n-- Low < Medium < High automatically!",
                    ghciOutput: "High > Low  ==>  True",
                    keyTakeaway: "For derived `Ord`, constructors declared earlier are smaller than those declared later."
                )
            ],
            exercises: [
                HaskellExercise(
                    id: "m5_l2_q1",
                    module: .types,
                    lessonId: "m5_l2",
                    kind: .typeMatcher,
                    prompt: "Which type signature belongs to `elem` (checking if an item is inside a list)?",
                    codeSnippet: "elem 3 [1, 2, 3, 4]  ==>  True",
                    options: [
                        "Eq a => a -> [a] -> Bool",
                        "Ord a => a -> [a] -> Bool",
                        "a -> [a] -> Bool",
                        "Show a => a -> [a] -> Bool"
                    ],
                    tokens: [],
                    correctAnswer: "Eq a => a -> [a] -> Bool",
                    hint: "Checking membership only needs equality (`==`), not ordering (`<`).",
                    explanation: "`elem` compares elements with `==`, so it requires the `Eq a` constraint—no more, no less.",
                    ghciTrySnippet: "elem 3 [1, 2, 3, 4]"
                ),
                HaskellExercise(
                    id: "m5_l2_q2",
                    module: .types,
                    lessonId: "m5_l2",
                    kind: .bugHunt,
                    prompt: "Why does `show (Circle 5)` fail to compile if `data Shape = Circle Double` has no `deriving` clause?",
                    codeSnippet: "data Shape = Circle Double\n-- in GHCi: show (Circle 5)",
                    options: [
                        "`Shape` does not have a `Show` instance yet—add `deriving (Show)`.",
                        "`5` must be written as `5.0`.",
                        "`show` only works on built-in primitive types.",
                        "`Circle` cannot be passed to `show`."
                    ],
                    tokens: [],
                    correctAnswer: "`Shape` does not have a `Show` instance yet—add `deriving (Show)`.",
                    hint: "`show` requires `Show a => a -> String`.",
                    explanation: "Custom `data` types don't implement `Show` until you write `deriving (Show)` or define a custom `instance Show Shape`.",
                    ghciTrySnippet: nil
                ),
                HaskellExercise(
                    id: "m5_l2_q3",
                    module: .types,
                    lessonId: "m5_l2",
                    kind: .codeBuilder,
                    prompt: "Build the type signature of a function `samePair` that checks if two values of type `a` are equal.",
                    codeSnippet: nil,
                    options: [],
                    tokens: ["samePair", "::", "Eq a", "=>", "a -> a -> Bool", "Ord a", "->"],
                    correctAnswer: "samePair :: Eq a => a -> a -> Bool",
                    hint: "Place the class constraint `Eq a` before the fat arrow `=>`.",
                    explanation: "`Eq a => a -> a -> Bool` restricts `a` to types supporting `(==)`.",
                    ghciTrySnippet: nil
                ),
                HaskellExercise(
                    id: "m5_l2_q4",
                    module: .types,
                    lessonId: "m5_l2",
                    kind: .multipleChoice,
                    prompt: "Given `data Tier = Bronze | Silver | Gold deriving (Eq, Ord)`, what is `Bronze < Gold`?",
                    codeSnippet: "data Tier = Bronze | Silver | Gold\n  deriving (Eq, Ord)",
                    options: ["True", "False", "Compile error", "Ambiguous"],
                    tokens: [],
                    correctAnswer: "True",
                    hint: "Derived `Ord` follows declaration order from left to right.",
                    explanation: "Because `Bronze` is declared before `Gold`, derived `Ord` defines `Bronze < Silver < Gold`, so `Bronze < Gold` is `True`.",
                    ghciTrySnippet: nil
                )
            ]
        ),
        HaskellLesson(
            id: "m5_l3",
            module: .types,
            number: 15,
            title: "Maybe, Either & Recursive Types",
            subtitle: "Handle absence and errors in the type system—no null crashes",
            estimatedMinutes: 6,
            xpReward: 70,
            diagramKind: .maybeBox,
            concepts: [
                ConceptCard(
                    id: "m5_l3_c1",
                    heading: "Maybe a: Safe Optional Values",
                    explanation: "Haskell has no `null` pointer! Instead, computations that might fail return `Maybe a`, which is either `Nothing` or `Just value`. The compiler forces you to handle both cases.",
                    codeSample: "data Maybe a = Nothing | Just a\n\nsafeDiv :: Int -> Int -> Maybe Int\nsafeDiv _ 0 = Nothing\nsafeDiv x y = Just (x `div` y)",
                    ghciOutput: "safeDiv 10 2  ==>  Just 5\nsafeDiv 10 0  ==>  Nothing",
                    keyTakeaway: "`Maybe a` turns runtime null crashes into compile-time checked branches."
                ),
                ConceptCard(
                    id: "m5_l3_c2",
                    heading: "Either e a & Recursive Trees",
                    explanation: "When you want an error message instead of `Nothing`, use `Either e a = Left e | Right a` (by convention, `Right` is \"right/correct\" and `Left` holds the error). Data types can also reference themselves recursively, like binary trees!",
                    codeSample: "data Either e a = Left e | Right a\ndata Tree a     = Empty | Node a (Tree a) (Tree a)",
                    ghciOutput: "Right 42  :: Either e Int",
                    keyTakeaway: "Remember `Either`: `Right` = success, `Left` = error payload."
                )
            ],
            exercises: [
                HaskellExercise(
                    id: "m5_l3_q1",
                    module: .types,
                    lessonId: "m5_l3",
                    kind: .multipleChoice,
                    prompt: "What does `fromMaybe 0 (Just 42)` evaluate to?",
                    codeSnippet: "fromMaybe :: a -> Maybe a -> a\nfromMaybe def Nothing  = def\nfromMaybe _   (Just x) = x",
                    options: ["42", "0", "Just 42", "Nothing"],
                    tokens: [],
                    correctAnswer: "42",
                    hint: "When given `Just x`, `fromMaybe` unwraps `x` and ignores the default.",
                    explanation: "`fromMaybe 0 (Just 42)` unwraps `42`, whereas `fromMaybe 0 Nothing` returns the fallback `0`.",
                    ghciTrySnippet: "fromMaybe 0 (Just 42)"
                ),
                HaskellExercise(
                    id: "m5_l3_q2",
                    module: .types,
                    lessonId: "m5_l3",
                    kind: .typeMatcher,
                    prompt: "What is the type of `Just \"Haskell\"`?",
                    codeSnippet: "Just \"Haskell\"",
                    options: [
                        "Maybe String",
                        "String",
                        "Either String a",
                        "[Maybe Char]"
                    ],
                    tokens: [],
                    correctAnswer: "Maybe String",
                    hint: "`Just :: a -> Maybe a` wraps its argument inside `Maybe`.",
                    explanation: "Wrapping a `String` with `Just` produces a value of type `Maybe String`.",
                    ghciTrySnippet: ":t Just \"Haskell\""
                ),
                HaskellExercise(
                    id: "m5_l3_q3",
                    module: .types,
                    lessonId: "m5_l3",
                    kind: .codeBuilder,
                    prompt: "Build the `Either` value representing a failed parse with the error message `\"Empty input\"`.",
                    codeSnippet: nil,
                    options: [],
                    tokens: ["Left", "\"Empty input\"", "Right", "Nothing", "Just"],
                    correctAnswer: "Left \"Empty input\"",
                    hint: "By universal Haskell convention, errors live in `Left` and valid results live in `Right`.",
                    explanation: "`Left \"Empty input\"` carries a descriptive failure payload in an `Either String a`.",
                    ghciTrySnippet: "Left \"Empty input\""
                ),
                HaskellExercise(
                    id: "m5_l3_q4",
                    module: .types,
                    lessonId: "m5_l3",
                    kind: .bugHunt,
                    prompt: "Why does `Just 5 + Just 3` fail to compile?",
                    codeSnippet: "total = Just 5 + Just 3",
                    options: [
                        "`(+)` requires `Num a`, and `Maybe Int` is a container, not a `Num`.",
                        "`Just` cannot hold `Int` values.",
                        "`+` must be written as `++` for `Maybe`.",
                        "You must use `Either` to add two numbers."
                    ],
                    tokens: [],
                    correctAnswer: "`(+)` requires `Num a`, and `Maybe Int` is a container, not a `Num`.",
                    hint: "The numbers are wrapped inside `Maybe` boxes—you need pattern matching or Applicative `(+)`!",
                    explanation: "You can't directly add two `Maybe Int` boxes with `+`. In Module 6 you'll see how `(+) <$> Just 5 <*> Just 3` solves this in one line!",
                    ghciTrySnippet: "(+) <$> Just 5 <*> Just 3"
                )
            ]
        )
    ]

    // MARK: - Module 6: Functors, Applicatives & Monads

    static let monadsLessons: [HaskellLesson] = [
        HaskellLesson(
            id: "m6_l1",
            module: .monads,
            number: 16,
            title: "Functor & fmap (<$>)",
            subtitle: "Apply pure functions inside any computational context",
            estimatedMinutes: 5,
            xpReward: 70,
            diagramKind: .functorMonad,
            concepts: [
                ConceptCard(
                    id: "m6_l1_c1",
                    heading: "Mapping Over Any Context",
                    explanation: "A `Functor` is any parameterized context `f` (like `[]`, `Maybe`, `Either e`, `Tree`, `IO`) that supports `fmap`—written infix as `<$>`. It reaches inside the box, applies a pure function `a -> b`, and keeps the box shape intact.",
                    codeSample: "fmap :: Functor f => (a -> b) -> f a -> f b\n\n(+10) <$> Just 5         -- Just 15\n(+10) <$> Nothing        -- Nothing\n(*2)  <$> [1, 2, 3]      -- [2, 4, 6]\n(+1)  <$> Right 9        -- Right 10\n(+1)  <$> Left \"err\"     -- Left \"err\"",
                    ghciOutput: "(+10) <$> Just 5  ==>  Just 15",
                    keyTakeaway: "`fmap` / `<$>` generalizes `map` from lists to EVERY Functor (`Maybe`, `Either`, `IO`, trees)."
                ),
                ConceptCard(
                    id: "m6_l1_c2",
                    heading: "The Functor Laws",
                    explanation: "Well-behaved Functors obey two laws: mapping `id` changes nothing (`fmap id == id`), and mapping composed functions equals composing two maps (`fmap (f . g) == fmap f . fmap g`).",
                    codeSample: "fmap id (Just 7) == Just 7\nfmap ((+1) . (*2)) (Just 4) == Just 9",
                    ghciOutput: "((+1) . (*2)) <$> Just 4  ==>  Just 9",
                    keyTakeaway: "`fmap` transforms the payload without altering the surrounding structure (e.g. `Nothing` stays `Nothing`)."
                )
            ],
            exercises: [
                HaskellExercise(
                    id: "m6_l1_q1",
                    module: .monads,
                    lessonId: "m6_l1",
                    kind: .multipleChoice,
                    prompt: "What does `(*3) <$> Nothing` evaluate to?",
                    codeSnippet: "(*3) <$> Nothing",
                    options: ["Nothing", "Just 0", "0", "Runtime crash"],
                    tokens: [],
                    correctAnswer: "Nothing",
                    hint: "There is no value inside `Nothing` to multiply, so `fmap` leaves it untouched.",
                    explanation: "Mapping over `Nothing` short-circuits cleanly and returns `Nothing`—no null check needed!",
                    ghciTrySnippet: "(*3) <$> Nothing"
                ),
                HaskellExercise(
                    id: "m6_l1_q2",
                    module: .monads,
                    lessonId: "m6_l1",
                    kind: .typeMatcher,
                    prompt: "What is the type signature of `(<$>)` (infix `fmap`)?",
                    codeSnippet: "f <$> x",
                    options: [
                        "Functor f => (a -> b) -> f a -> f b",
                        "Functor f => f (a -> b) -> f a -> f b",
                        "Monad m => m a -> (a -> m b) -> m b",
                        "(a -> b) -> [a] -> [b]"
                    ],
                    tokens: [],
                    correctAnswer: "Functor f => (a -> b) -> f a -> f b",
                    hint: "`<$>` lifts a plain function `(a -> b)` onto a wrapped value `f a`.",
                    explanation: "`(<$>)` is simply the infix operator alias for `fmap :: Functor f => (a -> b) -> f a -> f b`.",
                    ghciTrySnippet: ":t fmap"
                ),
                HaskellExercise(
                    id: "m6_l1_q3",
                    module: .monads,
                    lessonId: "m6_l1",
                    kind: .codeBuilder,
                    prompt: "Use `<$>` to compute the `length` of a string wrapped inside `Just \"Lambda\"`.",
                    codeSnippet: nil,
                    options: [],
                    tokens: ["length", "<$>", "Just", "\"Lambda\"", "<*>", ">>="],
                    correctAnswer: "length <$> Just \"Lambda\"",
                    hint: "Put the plain function `length` on the left of `<$>` and the `Maybe` value on the right.",
                    explanation: "`length <$> Just \"Lambda\"` produces `Just 6`!",
                    ghciTrySnippet: "length <$> Just \"Lambda\""
                ),
                HaskellExercise(
                    id: "m6_l1_q4",
                    module: .monads,
                    lessonId: "m6_l1",
                    kind: .multipleChoice,
                    prompt: "What does `(+5) <$> Left \"missing\"` evaluate to?",
                    codeSnippet: "(+5) <$> Left \"missing\"",
                    options: [
                        "Left \"missing\"",
                        "Right 5",
                        "Left 5",
                        "Type error"
                    ],
                    tokens: [],
                    correctAnswer: "Left \"missing\"",
                    hint: "For `Either e`, `fmap` transforms only the `Right` success value and leaves `Left` errors untouched.",
                    explanation: "`Either e` is a Functor over its second parameter (`Right`), so `Left \"missing\"` passes right through.",
                    ghciTrySnippet: "(+5) <$> Left \"missing\""
                )
            ]
        ),
        HaskellLesson(
            id: "m6_l2",
            module: .monads,
            number: 17,
            title: "Applicative (pure & <*>)",
            subtitle: "Combine multi-argument functions across multiple wrapped values",
            estimatedMinutes: 6,
            xpReward: 75,
            diagramKind: .functorMonad,
            concepts: [
                ConceptCard(
                    id: "m6_l2_c1",
                    heading: "Applying Wrapped Functions with <*>",
                    explanation: "`fmap` handles 1-argument functions nicely, but what if you map `(+)` over `Just 3`? You get `Just (+3)`—a function trapped inside `Maybe`! `Applicative`'s `<*>` (\"ap\") applies a wrapped function `f (a -> b)` to a wrapped value `f a`.",
                    codeSample: "pure  :: Applicative f => a -> f a\n(<*>) :: Applicative f => f (a -> b) -> f a -> f b\n\n(+) <$> Just 3 <*> Just 4    -- Just 7\n(+) <$> Just 3 <*> Nothing   -- Nothing",
                    ghciOutput: "(+) <$> Just 3 <*> Just 4  ==>  Just 7",
                    keyTakeaway: "Use `fn <$> arg1 <*> arg2` to apply an ordinary multi-arg function to wrapped values."
                ),
                ConceptCard(
                    id: "m6_l2_c2",
                    heading: "Lists as Non-Deterministic Applicatives",
                    explanation: "For lists, `<*>` applies every function in the left list to every value in the right list—producing all combinations concisely!",
                    codeSample: "[(+1), (*10)] <*> [2, 3]     -- [3, 4, 20, 30]\n(*) <$> [2, 3] <*> [10, 100] -- [20, 200, 30, 300]",
                    ghciOutput: "[(+1), (*10)] <*> [2, 3]  ==>  [3,4,20,30]",
                    keyTakeaway: "`pure x` wraps any plain value in a minimal default context (e.g. `Just x` or `[x]`)."
                )
            ],
            exercises: [
                HaskellExercise(
                    id: "m6_l2_q1",
                    module: .monads,
                    lessonId: "m6_l2",
                    kind: .multipleChoice,
                    prompt: "What does `(*) <$> Just 6 <*> Just 7` evaluate to?",
                    codeSnippet: "(*) <$> Just 6 <*> Just 7",
                    options: ["Just 42", "42", "Nothing", "Just (*)"],
                    tokens: [],
                    correctAnswer: "Just 42",
                    hint: "`(*) <$> Just 6` yields `Just (*6)`, and `<*> Just 7` applies it inside `Maybe`.",
                    explanation: "Both values are `Just`, so Applicative unwraps them, multiplies `6 * 7`, and re-wraps as `Just 42`.",
                    ghciTrySnippet: "(*) <$> Just 6 <*> Just 7"
                ),
                HaskellExercise(
                    id: "m6_l2_q2",
                    module: .monads,
                    lessonId: "m6_l2",
                    kind: .multipleChoice,
                    prompt: "What does `[(+1), (*2)] <*> [10, 20]` evaluate to?",
                    codeSnippet: "[(+1), (*2)] <*> [10, 20]",
                    options: [
                        "[11,21,20,40]",
                        "[11,40]",
                        "[20,40,11,21]",
                        "Type error"
                    ],
                    tokens: [],
                    correctAnswer: "[11,21,20,40]",
                    hint: "Apply `(+1)` to `[10, 20]` first, then apply `(*2)` to `[10, 20]`.",
                    explanation: "`(+1)` gives `[11, 21]` and `(*2)` gives `[20, 40]`, concatenated into `[11,21,20,40]`.",
                    ghciTrySnippet: "[(+1), (*2)] <*> [10, 20]"
                ),
                HaskellExercise(
                    id: "m6_l2_q3",
                    module: .monads,
                    lessonId: "m6_l2",
                    kind: .codeBuilder,
                    prompt: "Combine `Just 12` and `Just 8` using `(+)` in Applicative style.",
                    codeSnippet: nil,
                    options: [],
                    tokens: ["(+)", "<$>", "Just 12", "<*>", "Just 8", ">>="],
                    correctAnswer: "(+) <$> Just 12 <*> Just 8",
                    hint: "Lift `(+)` with `<$>` onto the first `Just`, then apply the second `Just` with `<*>`.",
                    explanation: "`(+) <$> Just 12 <*> Just 8` cleanly evaluates to `Just 20`.",
                    ghciTrySnippet: "(+) <$> Just 12 <*> Just 8"
                ),
                HaskellExercise(
                    id: "m6_l2_q4",
                    module: .monads,
                    lessonId: "m6_l2",
                    kind: .typeMatcher,
                    prompt: "What is the type signature of `(<*>)`?",
                    codeSnippet: "ff <*> fx",
                    options: [
                        "Applicative f => f (a -> b) -> f a -> f b",
                        "Functor f => (a -> b) -> f a -> f b",
                        "Monad m => m a -> (a -> m b) -> m b",
                        "Applicative f => a -> f a"
                    ],
                    tokens: [],
                    correctAnswer: "Applicative f => f (a -> b) -> f a -> f b",
                    hint: "Notice the function itself is already inside `f`: `f (a -> b)`.",
                    explanation: "`(<*>)` applies a function wrapped inside `f` to an argument wrapped inside `f`.",
                    ghciTrySnippet: nil
                )
            ]
        ),
        HaskellLesson(
            id: "m6_l3",
            module: .monads,
            number: 18,
            title: "Monad (>>=), do-Notation & IO",
            subtitle: "Chain dependent computations cleanly—including pure real-world IO",
            estimatedMinutes: 6,
            xpReward: 85,
            diagramKind: .functorMonad,
            concepts: [
                ConceptCard(
                    id: "m6_l3_c1",
                    heading: "Bind (>>=): Dependent Chaining",
                    explanation: "What if step 2 depends on the unwrapped result of step 1 AND can itself fail (returning `Maybe b`)? Using `fmap` would create nested `Maybe (Maybe b)`. Monad's bind `(>>=)` feeds the unwrapped value into `a -> m b` and flattens the result automatically!",
                    codeSample: "(>>=) :: Monad m => m a -> (a -> m b) -> m b\n\nJust 10 >>= (\\x -> if x > 0 then Just (x * 2) else Nothing)\n-- Just 20\nNothing >>= (\\x -> Just (x * 2))\n-- Nothing",
                    ghciOutput: "Just 10 >>= (\\x -> Just (x * 2))  ==>  Just 20",
                    keyTakeaway: "Functor maps `a -> b`; Monad chains `a -> m b` without nested boxes."
                ),
                ConceptCard(
                    id: "m6_l3_c2",
                    heading: "do-Notation & Pure IO",
                    explanation: "`do`-notation is clean syntactic sugar for `>>=`. Each `x <- action` line binds the unwrapped result. In Haskell, `IO a` is a Monad describing side-effecting recipes—keeping your core logic 100% pure while `main :: IO ()` runs effects at the boundary.",
                    codeSample: "main :: IO ()\nmain = do\n  putStrLn \"What is your name?\"\n  name <- getLine\n  putStrLn (\"Welcome to Haskell, \" ++ name ++ \"!\")",
                    ghciOutput: "main :: IO ()",
                    keyTakeaway: "`do` blocks work for ANY Monad (`Maybe`, `Either`, `[]`, `IO`)—they desugar directly to `>>=`."
                )
            ],
            exercises: [
                HaskellExercise(
                    id: "m6_l3_q1",
                    module: .monads,
                    lessonId: "m6_l3",
                    kind: .typeMatcher,
                    prompt: "What is the type signature of monadic bind `(>>=)`?",
                    codeSnippet: "ma >>= f",
                    options: [
                        "Monad m => m a -> (a -> m b) -> m b",
                        "Functor f => (a -> b) -> f a -> f b",
                        "Applicative f => f (a -> b) -> f a -> f b",
                        "Monad m => m a -> m b -> m a"
                    ],
                    tokens: [],
                    correctAnswer: "Monad m => m a -> (a -> m b) -> m b",
                    hint: "It takes a monadic value `m a` and a continuation `a -> m b`.",
                    explanation: "`(>>=) :: Monad m => m a -> (a -> m b) -> m b` chains context-producing steps sequentially.",
                    ghciTrySnippet: ":t (>>=)"
                ),
                HaskellExercise(
                    id: "m6_l3_q2",
                    module: .monads,
                    lessonId: "m6_l3",
                    kind: .multipleChoice,
                    prompt: "What does this `Maybe` chain evaluate to?",
                    codeSnippet: "Just 8 >>= (\\x -> Just (x + 2)) >>= (\\y -> Just (y * 3))",
                    options: ["Just 30", "Just 26", "Nothing", "Just (Just 30)"],
                    tokens: [],
                    correctAnswer: "Just 30",
                    hint: "`8 + 2 = 10`, then `10 * 3 = 30`, flattened cleanly into a single `Just`.",
                    explanation: "Bind passes `8` to get `Just 10`, then passes `10` to get `Just 30`—never `Just (Just 30)`.",
                    ghciTrySnippet: "Just 8 >>= (\\x -> Just (x + 2)) >>= (\\y -> Just (y * 3))"
                ),
                HaskellExercise(
                    id: "m6_l3_q3",
                    module: .monads,
                    lessonId: "m6_l3",
                    kind: .codeBuilder,
                    prompt: "Build a monadic chain that maps each `x` in `[1, 2, 3]` to `[x, x * 10]` using `>>=`.",
                    codeSnippet: nil,
                    options: [],
                    tokens: ["[1, 2, 3]", ">>=", "(\\x -> [x, x * 10])", "<$>", "<*>"],
                    correctAnswer: "[1, 2, 3] >>= (\\x -> [x, x * 10])",
                    hint: "For lists, `>>=` is `concatMap`!",
                    explanation: "List bind flattens `[[1,10],[2,20],[3,30]]` into `[1,10,2,20,3,30]`.",
                    ghciTrySnippet: "[1, 2, 3] >>= (\\x -> [x, x * 10])"
                ),
                HaskellExercise(
                    id: "m6_l3_q4",
                    module: .monads,
                    lessonId: "m6_l3",
                    kind: .bugHunt,
                    prompt: "Inside `do` for `IO ()`, why does `let name = getLine` NOT give you a `String`?",
                    codeSnippet: "main = do\n  let name = getLine\n  putStrLn (\"Hi \" ++ name)",
                    options: [
                        "`let` binds the `IO String` action itself; use `name <- getLine` to execute and extract the `String`.",
                        "`getLine` returns an `Int`, not a `String`.",
                        "`let` is forbidden inside `do` blocks.",
                        "`putStrLn` only accepts `Char`."
                    ],
                    tokens: [],
                    correctAnswer: "`let` binds the `IO String` action itself; use `name <- getLine` to execute and extract the `String`.",
                    hint: "Remember the difference between `<-` (monadic bind) and `let =` (pure binding).",
                    explanation: "Inside `do`, `<-` unwraps the `IO String` into a `String` via `>>=`. Use `let` only for pure non-monadic bindings!",
                    ghciTrySnippet: nil
                )
            ]
        )
    ]

    // MARK: - Searchable Haskell Reference Cheat Sheet

    static let cheatSheetItems: [CheatSheetItem] = [
        CheatSheetItem(id: "cs_1", category: .basics, title: "Function Definition & Application", signature: "f :: a -> b", summary: "Apply functions with spaces, not parentheses. Parentheses group sub-expressions.", exampleCode: "add x y = x + y\nadd 3 (2 * 4)", exampleOutput: "11", tryInGhci: "let add x y = x + y in add 3 (2 * 4)"),
        CheatSheetItem(id: "cs_2", category: .basics, title: "Infix Backticks & Prefix Operators", signature: "div :: Integral a => a -> a -> a", summary: "Wrap any 2-arg function in backticks to use infix; wrap an operator in () to use prefix.", exampleCode: "17 `div` 5\n(+) 3 4", exampleOutput: "3, 7", tryInGhci: "17 `div` 5"),
        CheatSheetItem(id: "cs_3", category: .basics, title: "Guards & otherwise", signature: "| cond = result", summary: "Clean multi-branch equations checked top to bottom; `otherwise` is simply `True`.", exampleCode: "absVal x\n  | x < 0     = -x\n  | otherwise = x", exampleOutput: "absVal (-5) ==> 5", tryInGhci: "abs (-5)"),
        CheatSheetItem(id: "cs_4", category: .basics, title: "let ... in Expressions", signature: "let x = e1 in e2", summary: "Local immutable bindings scoped to the expression after `in`.", exampleCode: "let r = 3 in r * r * 3.14", exampleOutput: "28.26", tryInGhci: "let r = 3 in r * r * 3.14"),

        CheatSheetItem(id: "cs_5", category: .types, title: "Primitive Types", signature: "Int, Integer, Double, Bool, Char, String", summary: "`Int` is machine word; `Integer` is unbounded; `String` is `[Char]`.", exampleCode: "'λ' :: Char\n\"FP\" :: String\nTrue :: Bool", exampleOutput: "Static compile-time types", tryInGhci: ":t \"FP\""),
        CheatSheetItem(id: "cs_6", category: .types, title: "Typeclass Constraints (=>)", signature: "Eq a => a -> a -> Bool", summary: "Restrict polymorphic type variables to types implementing a class (`Eq`, `Ord`, `Show`, `Num`).", exampleCode: "elem :: Eq a => a -> [a] -> Bool\nmax  :: Ord a => a -> a -> a", exampleOutput: "max 7 12 ==> 12", tryInGhci: "max 7 12"),
        CheatSheetItem(id: "cs_7", category: .types, title: "show Conversion", signature: "show :: Show a => a -> String", summary: "Converts any `Show`-able value into a human-readable `String`.", exampleCode: "\"Answer: \" ++ show 42", exampleOutput: "\"Answer: 42\"", tryInGhci: "\"Answer: \" ++ show 42"),

        CheatSheetItem(id: "cs_8", category: .lists, title: "Cons (:) & Append (++)", signature: "(:) :: a -> [a] -> [a]", summary: "`:` prepends one item in O(1); `++` joins two lists in O(n) of the left list.", exampleCode: "0 : [1, 2] ++ [3, 4]", exampleOutput: "[0,1,2,3,4]", tryInGhci: "0 : [1, 2] ++ [3, 4]"),
        CheatSheetItem(id: "cs_9", category: .lists, title: "Ranges & Infinite Streams", signature: "[start, next .. end]", summary: "Arithmetic sequences support optional steps and lazy unbounded streams.", exampleCode: "take 6 [2,4..]", exampleOutput: "[2,4,6,8,10,12]", tryInGhci: "take 6 [2,4..]"),
        CheatSheetItem(id: "cs_10", category: .lists, title: "List Comprehensions", signature: "[expr | x <- xs, pred x]", summary: "Declaratively transform and filter lists (and build Cartesian products).", exampleCode: "[x * x | x <- [1..6], even x]", exampleOutput: "[4,16,36]", tryInGhci: "[x * x | x <- [1..6], even x]"),
        CheatSheetItem(id: "cs_11", category: .lists, title: "zip & zipWith", signature: "zipWith :: (a -> b -> c) -> [a] -> [b] -> [c]", summary: "Pair elements from two lists or combine them pairwise with a function.", exampleCode: "zipWith (*) [1,2,3] [10,20,30]", exampleOutput: "[10,40,90]", tryInGhci: "zipWith (*) [1,2,3] [10,20,30]"),

        CheatSheetItem(id: "cs_12", category: .patterns, title: "List Deconstruction (x:xs)", signature: "f [] = ... ; f (x:xs) = ...", summary: "Safely match empty vs non-empty lists without partial functions like `head`.", exampleCode: "mySum []     = 0\nmySum (x:xs) = x + mySum xs", exampleOutput: "mySum [1,2,3] ==> 6", tryInGhci: "sum [1,2,3]"),
        CheatSheetItem(id: "cs_13", category: .patterns, title: "case ... of Expressions", signature: "case expr of pat -> res", summary: "Inline pattern matching usable anywhere an expression is expected.", exampleCode: "case xs of\n  []    -> \"empty\"\n  (x:_) -> \"non-empty\"", exampleOutput: "Matches top-to-bottom", tryInGhci: nil),
        CheatSheetItem(id: "cs_14", category: .patterns, title: "As-Patterns (@)", signature: "all@(x:xs)", summary: "Bind both the whole matched value and its deconstructed components.", exampleCode: "dupHead xs@(x:_) = x : xs", exampleOutput: "dupHead [1,2] ==> [1,1,2]", tryInGhci: nil),

        CheatSheetItem(id: "cs_15", category: .hof, title: "Lambdas & Sections", signature: "\\x -> expr  |  (+10)", summary: "Anonymous functions (`\\`) and partially applied operators (`(*2)`, `(10 -)`).", exampleCode: "map (\\x -> x * x) [1..4]", exampleOutput: "[1,4,9,16]", tryInGhci: "map (\\x -> x * x) [1..4]"),
        CheatSheetItem(id: "cs_16", category: .hof, title: "map & filter", signature: "map :: (a -> b) -> [a] -> [b]", summary: "`map` transforms each item; `filter` keeps elements matching a `Bool` predicate.", exampleCode: "map (*2) $ filter even [1..6]", exampleOutput: "[4,8,12]", tryInGhci: "map (*2) $ filter even [1..6]"),
        CheatSheetItem(id: "cs_17", category: .hof, title: "foldr & foldl", signature: "foldr :: (a -> b -> b) -> b -> [a] -> b", summary: "Collapse a list into a single summary value from the right or left.", exampleCode: "foldr (+) 0 [1..10]", exampleOutput: "55", tryInGhci: "foldr (+) 0 [1..10]"),
        CheatSheetItem(id: "cs_18", category: .hof, title: "Composition (.) & Application ($)", signature: "(.) :: (b -> c) -> (a -> b) -> a -> c", summary: "Chain functions right-to-left with `.` and drop parentheses with `$`.", exampleCode: "sum . map (*2) . take 4 $ [1..]", exampleOutput: "20", tryInGhci: "sum . map (*2) . take 4 $ [1..]"),

        CheatSheetItem(id: "cs_19", category: .adts, title: "Sum & Product Types (data)", signature: "data T = C1 A | C2 B C", summary: "Define custom domain types with compile-time exhaustiveness checking.", exampleCode: "data Shape = Circle Double | Rect Double Double\n  deriving (Show, Eq)", exampleOutput: "Circle :: Double -> Shape", tryInGhci: nil),
        CheatSheetItem(id: "cs_20", category: .adts, title: "Maybe a", signature: "data Maybe a = Nothing | Just a", summary: "Type-safe optional values eliminating null-pointer exceptions.", exampleCode: "fromMaybe 0 (Just 99)\nfromMaybe 0 Nothing", exampleOutput: "99, 0", tryInGhci: "fromMaybe 0 (Just 99)"),
        CheatSheetItem(id: "cs_21", category: .adts, title: "Either e a", signature: "data Either e a = Left e | Right a", summary: "Represent computations returning either a typed error (`Left`) or result (`Right`).", exampleCode: "either length (*2) (Right 21)", exampleOutput: "42", tryInGhci: "either length (*2) (Right 21)"),

        CheatSheetItem(id: "cs_22", category: .monads, title: "Functor (<$>)", signature: "fmap :: Functor f => (a -> b) -> f a -> f b", summary: "Transform the value inside any Functor (`Maybe`, `Either`, `[]`, `IO`).", exampleCode: "(+10) <$> Just 32", exampleOutput: "Just 42", tryInGhci: "(+10) <$> Just 32"),
        CheatSheetItem(id: "cs_23", category: .monads, title: "Applicative (pure & <*>)", signature: "(<*>) :: Applicative f => f (a -> b) -> f a -> f b", summary: "Combine multi-argument functions across independent wrapped contexts.", exampleCode: "(+) <$> Just 10 <*> Just 32", exampleOutput: "Just 42", tryInGhci: "(+) <$> Just 10 <*> Just 32"),
        CheatSheetItem(id: "cs_24", category: .monads, title: "Monad Bind (>>=)", signature: "(>>=) :: Monad m => m a -> (a -> m b) -> m b", summary: "Chain dependent computations where each step returns a wrapped result.", exampleCode: "Just 6 >>= (\\x -> Just (x * 7))", exampleOutput: "Just 42", tryInGhci: "Just 6 >>= (\\x -> Just (x * 7))"),

        CheatSheetItem(id: "cs_25", category: .operators, title: "Operator Precedence Quick Guide", signature: ". (9) > ^ (8) > * (7) > + (6) > : ++ (5) > == (4) > && (3) > || (2) > >>= (1) > $ (0)", summary: "Function application binds tightest (10); `$` binds loosest (0).", exampleCode: "reverse . words $ \"pure functional joy\"", exampleOutput: "[\"joy\",\"functional\",\"pure\"]", tryInGhci: "reverse . words $ \"pure functional joy\"")
    ]

    // MARK: - Guided Mini-GHCi Coding Challenges

    static let playgroundChallenges: [PlaygroundChallenge] = [
        PlaygroundChallenge(
            id: "ch_1",
            title: "Arithmetic & Remainder",
            module: .foundations,
            difficulty: "Easy",
            prompt: "Compute the integer quotient of 47 divided by 5, multiplied by 10, plus the remainder of 47 divided by 5.",
            starterCode: "(47 `div` 5) * 10 + ",
            expectedOutput: "92",
            hint: "Use `47 `mod` 5` for the remainder (2), added to `9 * 10 = 90`.",
            solution: "(47 `div` 5) * 10 + (47 `mod` 5)"
        ),
        PlaygroundChallenge(
            id: "ch_2",
            title: "Even Squares Comprehension",
            module: .lists,
            difficulty: "Easy",
            prompt: "Write a list comprehension returning the squares of all even numbers from 1 to 10.",
            starterCode: "[x * x | x <- [1..10], ]",
            expectedOutput: "[4,16,36,64,100]",
            hint: "Add the predicate `even x` after the comma.",
            solution: "[x * x | x <- [1..10], even x]"
        ),
        PlaygroundChallenge(
            id: "ch_3",
            title: "Infinite Stream Slicing",
            module: .lists,
            difficulty: "Easy",
            prompt: "Use `take` on an infinite arithmetic sequence to produce the first 5 multiples of 7 (`[7,14,21,28,35]`).",
            starterCode: "take 5 ",
            expectedOutput: "[7,14,21,28,35]",
            hint: "An infinite sequence stepping by 7 is written `[7,14..]`.",
            solution: "take 5 [7,14..]"
        ),
        PlaygroundChallenge(
            id: "ch_4",
            title: "Pairwise Dot Product",
            module: .lists,
            difficulty: "Medium",
            prompt: "Use `sum` and `zipWith (*)` to compute the dot product of `[1, 2, 3]` and `[4, 5, 6]`.",
            starterCode: "sum (zipWith (*) [1,2,3] )",
            expectedOutput: "32",
            hint: "Multiply element-by-element (`1*4 + 2*5 + 3*6 = 4 + 10 + 18 = 32`).",
            solution: "sum (zipWith (*) [1,2,3] [4,5,6])"
        ),
        PlaygroundChallenge(
            id: "ch_5",
            title: "Map & Filter Pipeline",
            module: .higherOrder,
            difficulty: "Medium",
            prompt: "Keep numbers greater than 3 from `[1..8]`, triple each one, and return the resulting list.",
            starterCode: "map (*3) $ filter ",
            expectedOutput: "[12,15,18,21,24]",
            hint: "Use the operator section `(> 3)` with `filter` on `[1..8]`.",
            solution: "map (*3) $ filter (> 3) [1..8]"
        ),
        PlaygroundChallenge(
            id: "ch_6",
            title: "Factorial via foldl",
            module: .higherOrder,
            difficulty: "Medium",
            prompt: "Compute 6 factorial (`720`) in one line using `foldl` and `[1..6]`.",
            starterCode: "foldl (*) 1 ",
            expectedOutput: "720",
            hint: "Pass `[1..6]` as the list to fold with `(*)` starting from `1`.",
            solution: "foldl (*) 1 [1..6]"
        ),
        PlaygroundChallenge(
            id: "ch_7",
            title: "Point-Free Word Reversal",
            module: .higherOrder,
            difficulty: "Medium",
            prompt: "Use function composition `(.)` with `unwords`, `reverse`, and `words` to flip `\"haskell is pure joy\"` into `\"joy pure is haskell\"`.",
            starterCode: "(unwords . reverse . words) ",
            expectedOutput: "\"joy pure is haskell\"",
            hint: "Apply `(unwords . reverse . words)` to `\"haskell is pure joy\"`.",
            solution: "(unwords . reverse . words) \"haskell is pure joy\""
        ),
        PlaygroundChallenge(
            id: "ch_8",
            title: "Functor Mapping over Maybe",
            module: .monads,
            difficulty: "Easy",
            prompt: "Use `<$>` to double the value inside `Just 21` without pattern matching.",
            starterCode: "(*2) <$> ",
            expectedOutput: "Just 42",
            hint: "Pass `Just 21` on the right side of `<$>`.",
            solution: "(*2) <$> Just 21"
        ),
        PlaygroundChallenge(
            id: "ch_9",
            title: "Applicative Addition",
            module: .monads,
            difficulty: "Medium",
            prompt: "Add `Just 19` and `Just 23` together using `(+)` with `<$>` and `<*>`.",
            starterCode: "(+) <$> Just 19 <*> ",
            expectedOutput: "Just 42",
            hint: "Supply `Just 23` after `<*>`.",
            solution: "(+) <$> Just 19 <*> Just 23"
        ),
        PlaygroundChallenge(
            id: "ch_10",
            title: "Monadic Bind Chain",
            module: .monads,
            difficulty: "Hard",
            prompt: "Start with `Just 5`, bind `>>=` to add 4 (`Just 9`), then bind `>>=` to multiply by 5 (`Just 45`).",
            starterCode: "Just 5 >>= (\\x -> Just (x + 4)) >>= ",
            expectedOutput: "Just 45",
            hint: "Finish with `(\\y -> Just (y * 5))`.",
            solution: "Just 5 >>= (\\x -> Just (x + 4)) >>= (\\y -> Just (y * 5))"
        )
    ]

    static let ghciExamples: [GhciExample] = [
        GhciExample(title: "Double Evens", expr: "map (*2) $ filter even [1..10]"),
        GhciExample(title: "Comprehension", expr: "[x * x | x <- [1..8], odd x]"),
        GhciExample(title: "Infinite Take", expr: "take 8 [10,20..]"),
        GhciExample(title: "Recursive Fact", expr: "let fact n = if n == 0 then 1 else n * fact (n - 1) in fact 6"),
        GhciExample(title: "Fold Sum", expr: "foldr (+) 0 [1..100]"),
        GhciExample(title: "Composition", expr: "(unwords . reverse . words) \"learn haskell today\""),
        GhciExample(title: "Zip Pairs", expr: "zip [1..] [\"Mon\",\"Tue\",\"Wed\"]"),
        GhciExample(title: "Functor <$>", expr: "(+10) <$> Just 32"),
        GhciExample(title: "Applicative <*>", expr: "(+) <$> Just 19 <*> Just 23"),
        GhciExample(title: "Monad >>=", expr: "Just 6 >>= (\\x -> Just (x * 7))"),
        GhciExample(title: "List Monad", expr: "[1,2,3] >>= (\\x -> [x, x * 10])"),
        GhciExample(title: "Check Type :t", expr: ":t map")
    ]
}
