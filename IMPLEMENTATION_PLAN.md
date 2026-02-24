# AMS Evaluation App - Implementation Plan

## Overview

An iOS app for monitoring Acute Mountain Sickness (AMS) using the Lake Louise Score system. The app enables field evaluation of patients with offline-first data storage, iCloud sync, and PDF report generation.

## Technical Stack

| Component | Technology |
|-----------|------------|
| Platform | iOS 17+ |
| UI Framework | SwiftUI |
| Persistence | SwiftData |
| Cloud Sync | CloudKit (via SwiftData) |
| Location | Core Location |
| Altitude | Core Motion (CMAltimeter) + GPS |
| PDF | UIGraphicsPDFRenderer |
| Sharing | UIActivityViewController |

## Architecture

### Data Models

```
Person (1) ──────< (many) Evaluation
                          │
                          ├── LakeLouiseScore (embedded)
                          ├── Vitals (embedded)
                          └── LocationData (embedded)
```

### App Structure

```
AMSEval/
├── App/
│   ├── AMSEvalApp.swift
│   └── ContentView.swift
├── Models/
│   ├── Person.swift
│   ├── Evaluation.swift
│   ├── LakeLouiseScore.swift
│   ├── Vitals.swift
│   └── LocationData.swift
├── Views/
│   ├── People/
│   ├── Evaluation/
│   ├── Reference/
│   ├── Settings/
│   └── Components/
├── Services/
│   ├── LocationService.swift
│   ├── AltitudeService.swift
│   ├── PDFGenerator.swift
│   └── CloudSyncManager.swift
├── Utilities/
│   └── Extensions/
└── Resources/
    ├── ReferenceContent/
    └── Assets.xcassets
```

---

## Phase 1: Foundation

**Goal:** Set up project structure, data models, and basic navigation.

### Tasks

1. **Create Xcode Project**
   - New iOS App with SwiftUI
   - Bundle ID: com.yourname.amsevalapp
   - Minimum deployment: iOS 17.0
   - Enable CloudKit capability

2. **Configure CloudKit**
   - Add iCloud capability
   - Create CloudKit container
   - Configure SwiftData for CloudKit sync

3. **Implement Data Models**
   - Person model with SwiftData @Model macro
   - Evaluation model with relationship to Person
   - LakeLouiseScore as Codable struct
   - Vitals as Codable struct
   - LocationData as Codable struct

4. **Set Up Navigation**
   - TabView with 4 tabs (People, Quick Eval, Reference, Settings)
   - Basic placeholder views for each tab

5. **Create Model Container**
   - Configure SwiftData ModelContainer
   - Set up CloudKit sync configuration

---

## Phase 2: Core Features

**Goal:** Implement people management and evaluation recording.

### Tasks

1. **People List View**
   - List of all people with search
   - Add new person button
   - Swipe to delete
   - Navigation to person detail

2. **Add/Edit Person**
   - Name field (required)
   - Notes field (optional)
   - Save/Cancel actions

3. **Person Detail View**
   - Person info card
   - Evaluation history list (sorted by date)
   - Add new evaluation button
   - Export PDF button

4. **Lake Louise Assessment Flow**
   - Step-by-step wizard UI
   - Headache question (0-3 scale with descriptions)
   - GI symptoms question (0-3)
   - Fatigue question (0-3)
   - Dizziness question (0-3)

5. **Vitals Entry**
   - SpO2 input (numeric, 0-100%)
   - Heart rate input (numeric, bpm)
   - Validation

6. **Evaluation Results View**
   - Total score display
   - AMS severity badge
   - Individual symptom breakdown
   - Recommendations based on severity
   - Save button

7. **Evaluation Detail View**
   - Full evaluation details
   - Edit capability
   - Delete with confirmation

8. **Quick Eval Tab**
   - Person picker
   - Direct to new evaluation flow

---

## Phase 3: Location & Altitude

**Goal:** Implement GPS and barometric altitude detection.

### Tasks

1. **Location Service**
   - Core Location manager wrapper
   - Permission handling
   - GPS coordinate capture
   - GPS altitude reading

2. **Altitude Service**
   - CMAltimeter integration
   - Barometric pressure reading
   - Altitude calculation from pressure
   - Hybrid altitude (GPS + barometric)

3. **Altitude Calculator Utility**
   - Barometric formula implementation
   - Standard atmosphere calculations
   - Calibration offset support

4. **Location Step in Evaluation**
   - Auto-detect altitude on entry
   - Display altitude source (GPS/Barometric/Hybrid)
   - Manual override option
   - Location name entry (optional)

5. **Altitude Calibration (Settings)**
   - Set known altitude for calibration
   - Store calibration offset
   - Reset to default

6. **Permission Handling**
   - Location permission request flow
   - Motion permission request flow
   - Graceful degradation if denied

---

## Phase 4: Export & Sharing

**Goal:** Generate PDF reports and enable sharing.

### Tasks

1. **PDF Generator Service**
   - UIGraphicsPDFRenderer setup
   - Report header with patient info
   - Summary section
   - Evaluation log entries
   - Disclaimer footer

2. **PDF Styling**
   - Professional medical report appearance
   - Clear typography
   - Tables for scores and vitals
   - Page breaks handling

3. **Export Options**
   - Date range picker (optional filter)
   - Preview before sharing
   - Share sheet integration

4. **Share Sheet**
   - UIActivityViewController wrapper
   - Support Messages, Mail, AirDrop, Files
   - PDF as attachment

---

## Phase 5: Reference Content

**Goal:** Add educational content about AMS.

### Tasks

1. **Reference Tab Structure**
   - List of reference topics
   - Navigation to detail views

2. **What is AMS Content**
   - Definition and causes
   - Risk factors
   - Timeline of symptom onset

3. **Lake Louise Score Guide**
   - Detailed scoring criteria
   - How to assess each symptom
   - Score interpretation

4. **SpO2 at Altitude Guide**
   - Expected ranges by altitude
   - When to be concerned
   - Measurement tips

5. **Treatment Guidelines**
   - Mild/Moderate/Severe recommendations
   - Descent decision framework
   - HACE/HAPE warning signs

6. **Medications Reference**
   - Acetazolamide (Diamox)
   - Dexamethasone
   - Nifedipine
   - Dosing with medical disclaimer

---

## Phase 6: Polish & Release

**Goal:** Final refinements and App Store submission.

### Tasks

1. **UI Polish**
   - Consistent styling throughout
   - Dark mode support
   - Dynamic type support
   - Accessibility labels

2. **Error Handling**
   - Network error states
   - Sync conflict handling
   - Empty states

3. **Settings Enhancements**
   - iCloud sync status indicator
   - Last sync timestamp
   - Manual sync button
   - App version info

4. **App Icons & Assets**
   - App icon design
   - Launch screen
   - Tab bar icons

5. **Testing**
   - Unit tests for models
   - Unit tests for altitude calculations
   - UI tests for critical flows

6. **App Store Preparation**
   - Screenshots
   - App description
   - Privacy policy
   - Medical disclaimer

---

## Lake Louise Score Reference

### Symptom Scoring

| Score | Headache | GI Symptoms | Fatigue | Dizziness |
|-------|----------|-------------|---------|-----------|
| 0 | None | None | None | None |
| 1 | Mild | Poor appetite or nausea | Mild | Mild |
| 2 | Moderate | Moderate nausea or vomiting | Moderate | Moderate |
| 3 | Severe, incapacitating | Severe vomiting | Severe | Severe |

### AMS Diagnosis

- **Requires:** Headache ≥ 1 AND Total Score ≥ 3
- **Mild AMS:** Score 3-5
- **Moderate AMS:** Score 6-9
- **Severe AMS:** Score 10-12

### Expected SpO2 by Altitude

| Altitude (m) | Expected SpO2 |
|--------------|---------------|
| Sea level | 95-100% |
| 2,500 | 92-96% |
| 3,500 | 88-92% |
| 4,500 | 80-88% |
| 5,500+ | 75-85% |

---

## Dependencies

No external dependencies required. All functionality uses Apple frameworks:
- SwiftUI
- SwiftData
- CloudKit
- CoreLocation
- CoreMotion
- PDFKit / UIGraphicsPDFRenderer

---

## Timeline Considerations

This plan is organized by logical phases. Each phase builds on the previous and can be developed incrementally. Phase 1-2 provide a functional MVP, with later phases adding enhanced features.
