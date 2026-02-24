# AMS Evaluation App

## Project Overview

iOS application for monitoring Acute Mountain Sickness (AMS) using the Lake Louise Score system. Designed for field use in remote locations without internet connectivity.

## Tech Stack

- **Platform:** iOS 17+
- **UI:** SwiftUI
- **Persistence:** SwiftData with CloudKit sync
- **Location:** CoreLocation (GPS) + CoreMotion (barometric altitude)
- **Export:** UIGraphicsPDFRenderer for PDF generation

## Project Structure

```
AMSEval/
├── App/                    # App entry point and main views
├── Models/                 # SwiftData models
│   ├── Person.swift        # Patient being monitored
│   ├── Evaluation.swift    # Single AMS evaluation record
│   ├── LakeLouiseScore.swift
│   ├── Vitals.swift        # SpO2, heart rate
│   └── LocationData.swift  # GPS coords, altitude, pressure
├── Views/
│   ├── People/             # Person list and detail views
│   ├── Evaluation/         # Assessment flow views
│   ├── Reference/          # Educational content
│   ├── Settings/           # App settings
│   └── Components/         # Reusable UI components
├── Services/
│   ├── LocationService.swift   # CoreLocation wrapper
│   ├── AltitudeService.swift   # Barometric + GPS altitude
│   ├── PDFGenerator.swift      # Report generation
│   └── CloudSyncManager.swift  # iCloud sync status
└── Utilities/              # Helpers and extensions
```

## Key Concepts

### Lake Louise Score (2018 Consensus)

Four symptoms scored 0-3:
- Headache (required for AMS diagnosis)
- Gastrointestinal symptoms
- Fatigue/weakness
- Dizziness/lightheadedness

**AMS Diagnosis:** Headache ≥ 1 AND Total ≥ 3
**Severity:** Mild (3-5), Moderate (6-9), Severe (10-12)

### Altitude Detection

Hybrid approach combining:
1. GPS altitude (absolute, ±10-50m accuracy)
2. Barometric pressure (relative, very precise)
3. Manual calibration for known locations

Formula: `h = 44330 × (1 - (P/P₀)^0.1903)` where P₀ = 1013.25 hPa

## Build Commands

```bash
# Build the project
xcodebuild -scheme AMSEval -destination 'platform=iOS Simulator,name=iPhone 15 Pro'

# Run tests
xcodebuild test -scheme AMSEval -destination 'platform=iOS Simulator,name=iPhone 15 Pro'

# Run linter
swiftlint lint
```

## Pre-Commit Requirements

**All checks must pass before committing changes or creating pull requests.**

### Required Checks

1. **Tests:** All tests must pass
   ```bash
   xcodebuild test -scheme AMSEval -destination 'platform=iOS Simulator,name=iPhone 15 Pro'
   ```

2. **Linting:** SwiftLint must report zero violations
   ```bash
   swiftlint lint
   ```
   - Warnings are treated as failures
   - All violations must be resolved before committing
   - Run from the `AMSEval/` directory (where `.swiftlint.yml` is located)

### Pre-Commit Checklist

- [ ] `xcodebuild build` succeeds with no errors
- [ ] `xcodebuild test` passes all tests
- [ ] `swiftlint lint` reports 0 violations
- [ ] No new compiler warnings introduced

## Code Conventions

- Use SwiftUI for all views
- Use SwiftData @Model macro for persistence
- Services are ObservableObject classes injected via environment
- Views should be small and focused; extract subviews early
- Use async/await for all asynchronous operations
- Follow Apple's Human Interface Guidelines

### Swift Concurrency (CI Compatibility)

CI uses Xcode 15.2 (Swift 5.9) which has stricter concurrency checking than newer Xcode versions. Follow these patterns to ensure builds pass in both environments:

**@MainActor Views:** Always mark SwiftUI views with `@MainActor` and use `@ViewBuilder` on computed view properties:

```swift
@MainActor
struct MyView: View {
    var body: some View { ... }

    // REQUIRED: @ViewBuilder ensures @MainActor isolation inheritance in Swift 5.9
    @ViewBuilder
    private var someSubview: some View {
        NavigationStack { ... }
    }
}
```

**Why this matters:** In Swift 5.9, computed properties returning `some View` don't automatically inherit `@MainActor` isolation from the enclosing type. Without `@ViewBuilder`, calls to `@MainActor`-isolated SwiftUI initializers (like `NavigationStack`, `NavigationLink`) will fail with: `error: call to main actor-isolated initializer in a synchronous nonisolated context`

**Task closures in @MainActor contexts:** When using `Task { }` inside `@MainActor` views, the closure captures may trigger Sendable warnings. Prefer `Task { @MainActor in ... }` for explicit isolation.

## Important Implementation Notes

- **Offline-first:** All data stored locally, sync happens opportunistically
- **CloudKit sync:** Handled automatically by SwiftData when configured
- **No external dependencies:** Use only Apple frameworks
- **Medical disclaimer:** All reference content needs appropriate disclaimers
- **Privacy:** Request location/motion permissions with clear usage descriptions

## Permissions Required

Add to Info.plist:
- `NSLocationWhenInUseUsageDescription` - For GPS altitude
- `NSMotionUsageDescription` - For barometric pressure

## Common Tasks

### Adding a new SwiftData model
1. Create model in `Models/` with `@Model` macro
2. Add to ModelContainer in `AMSEvalApp.swift`
3. Ensure CloudKit compatibility (no optionals without defaults, supported types only)

### Creating a new view
1. Create SwiftUI view in appropriate `Views/` subdirectory
2. Mark the view struct with `@MainActor`
3. Add `@ViewBuilder` to all computed properties that return `some View`
4. Use `@Query` for fetching SwiftData models
5. Use `@Environment(\.modelContext)` for mutations

### Adding reference content
1. Add content to `Resources/ReferenceContent/` or embed in view
2. Create view in `Views/Reference/`
3. Add navigation link in `ReferenceView.swift`
