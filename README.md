# AMS Evaluation App

An iOS application for monitoring Acute Mountain Sickness (AMS) using the Lake Louise Score system. Designed for field use in remote, high-altitude locations without internet connectivity.

## Features

- **Lake Louise Score Assessment** - Standardized 2018 consensus scoring for AMS diagnosis
- **Person Management** - Track multiple individuals during expeditions
- **Evaluation History** - Complete history with severity trends over time
- **Hybrid Altitude Detection** - Combines GPS and barometric pressure for accurate readings
- **Offline-First** - All data stored locally, works without internet
- **CloudKit Sync** - Automatic sync across devices when connected

## Lake Louise Score

The app implements the 2018 Lake Louise Consensus scoring system:

| Symptom | Score Range | Required |
|---------|-------------|----------|
| Headache | 0-3 | Yes (for AMS diagnosis) |
| GI Symptoms | 0-3 | No |
| Fatigue/Weakness | 0-3 | No |
| Dizziness | 0-3 | No |

**AMS Diagnosis:** Headache present (score ≥ 1) AND total score ≥ 3

**Severity Classification:**
- None: No AMS criteria met
- Mild: Score 3-5
- Moderate: Score 6-9
- Severe: Score 10-12

## Requirements

- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+

## Building

```bash
cd AMSEval

# Build
xcodebuild -scheme AMSEval \
  -destination 'platform=iOS Simulator,name=iPhone 15 Pro'

# Run tests
xcodebuild test -scheme AMSEval \
  -destination 'platform=iOS Simulator,name=iPhone 15 Pro'

# Lint
swiftlint lint
```

## Project Structure

```
AMSEval/
├── App/                    # App entry point
├── Models/                 # SwiftData models
│   ├── Person.swift
│   ├── Evaluation.swift
│   ├── LakeLouiseScore.swift
│   ├── Vitals.swift
│   └── LocationData.swift
├── Views/
│   ├── People/             # Person management
│   ├── Evaluation/         # Assessment flow
│   ├── Reference/          # Educational content
│   ├── Settings/           # App settings
│   └── Components/         # Reusable UI
├── Services/
│   ├── LocationService.swift   # GPS wrapper
│   ├── AltitudeService.swift   # Barometric altitude
│   └── AltitudeManager.swift   # Hybrid detection
└── Utilities/
```

## Permissions

The app requires the following permissions:

- **Location (When In Use)** - For GPS altitude and coordinates
- **Motion & Fitness** - For barometric pressure readings

## Tech Stack

- **UI:** SwiftUI
- **Persistence:** SwiftData with CloudKit sync
- **Location:** CoreLocation (GPS)
- **Altitude:** CoreMotion (barometric pressure)

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Ensure tests pass and linting is clean
5. Submit a pull request

## License

This project is for educational and field safety purposes.

## Disclaimer

This app is intended as a monitoring tool and does not replace professional medical advice. In cases of severe AMS, immediate descent and medical attention are required.
