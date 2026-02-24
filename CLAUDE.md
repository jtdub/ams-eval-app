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
```

## Code Conventions

- Use SwiftUI for all views
- Use SwiftData @Model macro for persistence
- Services are ObservableObject classes injected via environment
- Views should be small and focused; extract subviews early
- Use async/await for all asynchronous operations
- Follow Apple's Human Interface Guidelines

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
2. Use `@Query` for fetching SwiftData models
3. Use `@Environment(\.modelContext)` for mutations

### Adding reference content
1. Add content to `Resources/ReferenceContent/` or embed in view
2. Create view in `Views/Reference/`
3. Add navigation link in `ReferenceView.swift`
