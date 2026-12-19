# LambdaPath — Learn Haskell on iOS

A native **SwiftUI** iOS & iPadOS learning app for mastering **Haskell** in English—zero third-party dependencies, built-in offline **Mini-GHCi** evaluator, interactive visual mental-model diagrams, and full **Xcode Cloud / TestFlight** archive configuration.

- **Display Name**: `LambdaPath`
- **Bundle Identifier**: `com.cindy.LambdaPath`
- **Target Platforms**: iPhone & iPad (`iOS 16.0+`)
- **Xcode Project**: `LambdaPath.xcodeproj` (Shared Scheme: `LambdaPath`)

## Highlights

- **Zero-to-Monad Curriculum (6 Modules · 18 Lessons · 72 Interactive Exercises)**:
  1. **Pure Foundations**: Pure expressions, immutability, prefix/infix (`div`, `mod`, `/=`), static types & signatures, guards, `let ... in`, and `where`.
  2. **Lists & Laziness**: Cons cells (`:`), append (`++`), arithmetic ranges, list comprehensions, tuples, `zip`, and infinite lazy streams (`take 5 [1..]`).
  3. **Pattern Matching**: Equation ordering, wildcards (`_`), list deconstruction `(x:xs)`, structural recursion, accumulators, `case ... of`, and as-patterns (`xs@(x:_)`).
  4. **Higher-Order FP**: Currying, partial application, operator sections (`(*2)`, `(10 -)`), lambdas (`\x -> ...`), `map`, `filter`, `foldr`/`foldl`, composition (`.`), and `$`.
  5. **Types & Classes**: Sum & Product ADTs (`data`), record syntax, `type` vs `newtype`, typeclasses (`Eq`, `Ord`, `Show`, `Num`, `deriving`), `Maybe a`, `Either e a`, and recursive trees.
  6. **Functors & Monads**: `Functor` (`fmap` / `<$>`), `Applicative` (`pure`, `<*>`), `Monad` bind (`>>=`), `do`-notation, and pure `IO ()`.
- **4 Interactive Exercise Formats**:
  - **Evaluate / Concept Checks** with syntax-highlighted Haskell code blocks
  - **Tap-to-Assemble Code Builder** for ergonomic mobile expression construction
  - **Polymorphic Type Signature Matchers**
  - **Debug GHC** exercises explaining real compile-time type & pattern errors
- **Built-in Pure-Swift Mini-GHCi Playground**:
  - Offline Haskell expression evaluator with recursive `let` bindings, currying, operator sections, list comprehensions, lazy infinite ranges, `Maybe`/`Either`, `<$>`, `<*>`, `>>=`, and `:t` type inspection.
  - **10 Guided Coding Challenges** automatically verified against live Mini-GHCi output.
  - One-tap Haskell symbol keyboard strip (`->`, `<-`, `::`, `\`, `++`, `:`, `$`, `.`, `<$>`, `<*>`, `>>=`).
- **Practice & Retention Modes**:
  - **60-Second Type & Eval Sprint** with personal best tracking and combo streaks.
  - **Mistake Clinic** automatically queuing missed exercises for spaced review.
  - **Searchable Haskell Cheat Sheet** (25 cards across 8 categories) with one-tap "Try in GHCi".
- **App Store & Xcode Cloud Ready**:
  - Synthesized `AVAudioEngine` sound effects & UIKit haptics (zero external audio files).
  - Includes `PrivacyInfo.xcprivacy` (`UserDefaults` `CA92.1`), `ITSAppUsesNonExemptEncryption = false`, and an opaque 1024×1024 `AppIcon`.

## Interactive Web Preview

Open [`WebPreview/index.html`](WebPreview/index.html) in any browser to test the full 6-module curriculum, visual diagrams, interactive quizzes, Code Builder, Cheat Sheet, and live Mini-GHCi sandbox.

## Ship to TestFlight via Xcode Cloud (No Mac Needed)

1. Register App ID `com.cindy.LambdaPath` in [Apple Developer Identifiers](https://developer.apple.com/account/resources/identifiers/list).
2. Create a new iOS App in [App Store Connect](https://appstoreconnect.apple.com) using Bundle ID `com.cindy.LambdaPath`.
3. Open the app's **Xcode Cloud** tab → **Get Started** → connect GitHub repository `cindywu798/LambdaPath`.
4. Confirm workflow settings:
   - **Scheme**: `LambdaPath`
   - **Action**: `Archive - iOS` (Deployment Preparation: **TestFlight and App Store**)
   - **Post-Actions**: **TestFlight Internal Testing**
5. Click **Start Build** and install directly via TestFlight on iPhone or iPad.

## Run Locally on Mac

1. Clone this repository and open `LambdaPath.xcodeproj` in Xcode 15+.
2. Confirm your Apple Developer Team under **Signing & Capabilities**.
3. Run on any iOS 16+ Simulator or select **Any iOS Device (arm64)** and click **Product → Archive**.
