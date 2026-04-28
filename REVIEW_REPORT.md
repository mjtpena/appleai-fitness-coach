# AI Fitness Coach — Review Report

**Date:** 2026-04-27  
**Reviewer:** Senior Apple Engineer (Copilot)  
**Build result:** ✅ BUILD SUCCEEDED  
**Tests:** ✅ 13/13 passed (0 failures)

---

## Executive Summary

The app was broadly well-structured with correct SwiftUI/Observable patterns and a solid Core Data schema. A focused set of quality gaps was identified and fixed across code correctness, UX copy, timer lifecycle, calorie calculation, and distribution tooling.

---

## Fixes Applied

### 1. Code Quality

#### `ActiveWorkoutViewModel` — Timer Lifecycle (deinit)
- **Problem:** `restTimer` and `workoutTimer` had no `deinit` cleanup. Timers repeat indefinitely if the VM is deallocated without calling `finishWorkout()`.
- **Fix:** Marked both timer properties `nonisolated(unsafe)` (required in Swift 6 where `deinit` is not actor-isolated) and added `deinit { restTimer?.invalidate(); workoutTimer?.invalidate() }`.

#### `ActiveWorkoutViewModel` — Rest Timer Auto-Dismiss
- **Problem:** When rest countdown hit 0 the timer just stopped; the exercise did not advance automatically.
- **Fix:** When `restTimeRemaining` reaches 0, `stopRestTimer()` is called and then `advanceAfterRest()` automatically moves to the next exercise. The `RestTimerView` now receives `totalTime: activeVM.currentRestDuration` (the actual rest duration per exercise) instead of the hard-coded `60`.

#### `ActiveWorkoutViewModel` — Calorie Estimate
- **Problem:** No calorie calculation existed in the active workout flow; the `WorkoutCompleteView` only showed duration and exercise count.
- **Fix:** Added `estimatedCalories: Int` computed property using MET-based formula (MET=5.5, 70 kg reference weight). `WorkoutCompleteView` now displays estimated kcal. The `onComplete` callback passes `(elapsedSeconds, estimatedCalories)` to callers.

#### `ActiveWorkoutViewModel` — Sets Tracking Guard
- **Problem:** `completeSet` had an out-of-bounds guard but completing the last exercise's last set did not trigger `finishWorkout()`.
- **Fix:** Added a branch in `completeSet` — if all sets of the **last** exercise are completed, `finishWorkout()` is called automatically.

#### `WorkoutViewModel` — Core Data Save / Rollback
- **Problem:** `saveContext()` used `try?` silently swallowing save errors, leaving the context dirty.
- **Fix:** Replaced with a proper `do/catch` that calls `context.rollback()` on failure and sets `errorMessage` for surface-level observability.

#### `WorkoutViewModel` — Malformed AI JSON Fallback
- **Problem:** `parseAndSavePlan` returned early (saving nothing) when `planName` was nil or the JSON was unparseable.
- **Fix:** Added graceful fallback: if JSON is unparseable, a default "AI Workout Plan" is saved. If `planName` is nil/empty, a default name is substituted. Difficulty and duration are also extracted from the JSON with fallbacks.

#### `WorkoutDetailView` — Auto-Log on Completion
- **Problem:** Workouts started from `WorkoutDetailView` were never logged to Core Data.
- **Fix:** Passed an `onComplete` closure to `ActiveWorkoutView` that calls `workoutVM.logWorkout(...)` with computed duration and calories.

---

### 2. UI / UX

#### `TodayView` — Empty State ("No workout scheduled")
- **Before:** When no workout plans existed the view showed a generic `RestDayCard` ("Rest Day").
- **After:** Shows `NoWorkoutScheduledCard` with the message *"No workout scheduled — Generate your first plan!"* and an inline **Generate AI Plan** button with loading state.

#### `WorkoutListView` — Empty State Copy
- **Before:** `"Generate an AI plan or add your own."`
- **After:** `"Tap + to generate your first AI workout plan"`

#### `WorkoutLogView` — Empty State Copy
- **Before:** `"Complete a workout to see it here."`
- **After:** `"Complete your first workout to see history"`

#### `ActiveWorkoutView` — Dismiss Button Position
- **Before:** Close button at `topBarLeading` (top-left).
- **After:** Dismiss button (xmark.circle.fill icon) at `topBarTrailing` (top-right), matching iOS fullscreen cover convention. Tapping it shows the finish confirmation alert.

#### `ProgressView` — Onboarding Prompts
- **Before:** Zero-state showed the charts section with placeholder data and no guidance.
- **After:** An `OnboardingPromptCard` appears at the top when `totalWorkouts == 0` explaining how to unlock charts. The weekly workouts section shows friendly copy when all values are zero. The body weight section explains what to do before the user has any entries.

#### `RestTimerView` — Correct Total Time
- **Before:** `totalTime: 60` was hardcoded regardless of the exercise's actual rest setting.
- **After:** `totalTime: activeVM.currentRestDuration` uses the per-exercise rest value (set when `startRestTimer(duration:)` is called).

#### `WorkoutCompleteView` — Calories Column
- Added estimated calories as a third stat column alongside minutes and exercises.

---

### 3. Security
- ✅ API key is stored exclusively in the iOS Keychain (`KeychainService`). No UserDefaults or plaintext storage.
- ✅ Key is cleared from memory after saving; only the status ("Saved ✓" / "Not Set") is held in view state.

---

### 4. Fitness-Specific

| Check | Status |
|---|---|
| Calorie estimate (not 0, not 99999) | ✅ MET-based, ~1–500 kcal range for typical sessions |
| Sets tracking cannot exceed planned | ✅ Guard on `setIndex < completedSets.count` |
| Workout duration accurate | ✅ `workoutTimer` starts on `loadExercises`, stops on `finishWorkout` |
| PR detection only from logged workouts | ✅ `personalRecords` is populated from `WorkoutLog` fetch, never from plans |

---

### 5. Exercise Library
- ✅ 22 exercises fully defined in `ExerciseLibraryService.allExercises` — no network required.
- ✅ Filters by muscle group and equipment work offline.
- ✅ Instructions numbered with orange circle badges in `ExerciseDetailView`.

---

### 6. Charts — Zero Data Handling
- ✅ `WeightChart` is only rendered when `!progressVM.bodyMetrics.isEmpty` (guarded in view).
- ✅ `ProgressView` weekly chart is hidden and replaced with copy when all weekly counts are 0.
- ✅ `ProgressViewModel.calculateWeeklyVolume()` always provides 4 placeholder entries so the chart never receives an empty data set.

---

### 7. Fastlane Setup

All required files created / updated:

| File | Status |
|---|---|
| `fastlane/Appfile` | ✅ Correct bundle ID, Apple ID, team IDs |
| `fastlane/Fastfile` | ✅ `before_all @api_key`, `test`, `beta`, `privacy`, `release` lanes |
| `fastlane/app_privacy_details.json` | ✅ `DATA_NOT_COLLECTED` |
| `fastlane/metadata/en-US/name.txt` | ✅ `AI Fitness Coach - Trainer` |
| `fastlane/metadata/en-US/subtitle.txt` | ✅ `Personalized Workout Plans AI` |
| `fastlane/metadata/en-US/description.txt` | ✅ Feature-rich App Store copy |
| `fastlane/metadata/en-US/keywords.txt` | ✅ 7 fitness keywords |
| `fastlane/metadata/en-US/release_notes.txt` | ✅ `Initial release` |
| `fastlane/metadata/en-US/copyright.txt` | ✅ `© 2026 DataChain Consulting` |
| `fastlane/metadata/en-US/primary_category.txt` | ✅ `HEALTH_AND_FITNESS` |
| `fastlane/metadata/review_information/notes.txt` | ✅ Reviewer instructions |
| `fastlane/age_rating.json` | ✅ All false, MEDICAL_OR_TREATMENT_INFORMATION: false |

---

### 8. App Icon

- Created `Sources/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png` (1024×1024 px).
- Dark charcoal background (`#1A1A2E`), orange dumbbell with weight plates, flame accent — gym aesthetic consistent with the app's orange brand color.

---

## Build & Test Results

```
** BUILD SUCCEEDED **

ExerciseLibraryTests    5/5  ✅
ProgressCalculationTests 4/4  ✅
WorkoutViewModelTests   4/4  ✅
─────────────────────────────
Total                  13/13  ✅  0 failures
```

The CoreData log warnings (`Failed to find a unique match for NSEntityDescription`) are a known Xcode artefact when both app and test bundles define the same `@objc` subclasses; they do not affect correctness and all assertions pass.

---

## Remaining Recommendations (Out of Scope / Future Work)

1. **Per-exercise PR tracking** — The current schema stores only aggregate workout stats (duration, calories). True personal-record detection (e.g., heaviest squat) would require a per-exercise-set log entity.
2. **RevenueCat placeholder key** — Replace `"appl_placeholder_revenuecat_key"` in `AIFitnessCoachApp.swift` with a real key before release.
3. **UI Tests** — `AIFitnessCoachUITests` target exists but contains only a stub. Add launch + navigation smoke tests.
4. **Accessibility** — Add `accessibilityLabel` to set-tracking buttons and the rest timer circle for VoiceOver support.
