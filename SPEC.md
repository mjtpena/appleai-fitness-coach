# AI Fitness Coach — SPEC.md

## App Overview
**Name:** AI Fitness Coach  
**Bundle ID:** com.appleai.fitnesscoach  
**Category:** Health & Fitness  
**Monetization:** Freemium — $7.99/week, $19.99/month, $69.99/year via RevenueCat  
**Target:** iOS 17.0+, iPhone only  
**Revenue Estimate:** $4–8M/year (Fitness apps: $4B global market)

## Core Value Proposition
A personal AI fitness coach that creates customized workout plans, tracks progress, and provides real-time motivation. Users input their goals, fitness level, and available equipment, and the AI generates progressive workout programs with detailed exercise instructions.

## App Structure

### Tabs
1. **Today** — Today's workout, motivational quote, quick stats
2. **Workouts** — Browse/generate workout plans, exercise library
3. **Log** — Log completed workouts, sets, reps, weights
4. **Progress** — Charts, PRs, body weight tracker, streak
5. **Settings** — Profile (goals, level, equipment), OpenAI key, subscription

### Data Models (Core Data)
```swift
WorkoutPlan:
  - id: UUID
  - name: String
  - description: String
  - exercises: String   // JSON array of Exercise
  - difficulty: String  // "beginner"|"intermediate"|"advanced"
  - durationMinutes: Int16
  - targetMuscles: String
  - equipment: String
  - isAIGenerated: Bool
  - createdAt: Date

WorkoutLog:
  - id: UUID
  - workoutPlanId: UUID
  - date: Date
  - durationMinutes: Int16
  - caloriesBurned: Int16
  - exercises: String   // JSON with actual sets/reps performed
  - notes: String
  - rating: Int16       // 1-5 effort rating

BodyMetric:
  - id: UUID
  - date: Date
  - weightKg: Double
  - bodyFatPercent: Double
  - notes: String

UserProfile:
  - id: UUID
  - fitnessGoal: String     // "lose_weight"|"build_muscle"|"endurance"|"flexibility"
  - fitnessLevel: String    // "beginner"|"intermediate"|"advanced"
  - availableEquipment: String  // JSON array
  - workoutsPerWeek: Int16
  - sessionDurationMinutes: Int16
```

### Exercise Library (built-in, no API needed)
20 bodyweight + 20 gym exercises with:
- Name, muscle groups, sets/reps defaults, instructions (3 steps), SF Symbol icon

### Key Features
1. **AI Plan Generator** — OpenAI creates full weekly workout plan based on profile
2. **Exercise Library** — 40+ exercises with clear instructions
3. **Active Workout Mode** — Timer, rest countdown, set tracker, progress through exercises
4. **Workout Logger** — Log actual vs. planned with weight/rep tracking
5. **Progress Charts** — Volume over time, PRs per exercise, body weight trend
6. **Streak Tracker** — Motivate with consecutive workout days
7. **Motivational AI** — Post-workout AI message based on performance
8. **Body Metrics** — Optional weight/body fat logging

### AI Plan Generation Prompt
```
Create a [DURATION]-week workout plan for a [LEVEL] [GENDER] whose goal is [GOAL].
Available equipment: [EQUIPMENT]
Workout frequency: [DAYS] days/week, [DURATION] minutes/session

Respond with JSON:
{
  "planName": "...",
  "weeklySchedule": [
    {
      "day": "Monday",
      "focus": "Upper Body",
      "exercises": [
        {"name": "Push-ups", "sets": 3, "reps": "10-12", "rest": 60, "notes": "..."}
      ]
    }
  ]
}
```

### Screens
- `TodayView` — Next workout card, streak badge, weekly progress ring, motivational quote
- `WorkoutListView` — List of saved plans + "Generate AI Plan" button
- `WorkoutDetailView` — Exercise list with sets/reps, start workout button
- `ActiveWorkoutView` — Full-screen workout mode: exercise name, sets checklist, rest timer
- `WorkoutLogView` — Completed workout history with duration, rating
- `ExerciseLibraryView` — Searchable exercise grid with muscle filter
- `ProgressView` — Weight chart, PR tracker, calendar heatmap
- `ProfileView` — Fitness goal, level, equipment selector
- `SettingsView` — Profile, API key (Keychain), subscription CTA

### ViewModels
- `WorkoutViewModel` — Plan CRUD, AI generation, exercise library
- `ActiveWorkoutViewModel` — Exercise progression, rest timer, set tracking
- `ProgressViewModel` — Chart data, PR calculation, streak management
- `ProfileViewModel` — User preferences persistence

### Subscription Features
- **Free:** 3 AI plans/month, basic exercise library, 7-day history
- **Premium:** Unlimited AI plans, full library, unlimited history, custom exercises

## Technical Requirements

### project.yml (xcodegen)
```yaml
name: AIFitnessCoach
options:
  bundleIdPrefix: com.appleai
  deploymentTarget:
    iOS: "17.0"
  xcodeVersion: "16.0"

settings:
  base:
    DEVELOPMENT_TEAM: 6564A59YJ2
    SWIFT_VERSION: "6.0"
    MARKETING_VERSION: "1.0"
    CURRENT_PROJECT_VERSION: "1"
    CODE_SIGN_STYLE: Automatic

targets:
  AIFitnessCoach:
    type: application
    platform: iOS
    sources: [Sources]
    resources: [Sources/Resources]
    settings:
      base:
        PRODUCT_BUNDLE_IDENTIFIER: com.appleai.fitnesscoach
        INFOPLIST_FILE: Sources/App/Info.plist
    dependencies:
      - package: RevenueCat
    entitlements:
      com.apple.developer.team-identifier: 6564A59YJ2

  AIFitnessCoachTests:
    type: bundle.unit-test
    platform: iOS
    sources: [Tests]
    dependencies:
      - target: AIFitnessCoach

  AIFitnessCoachUITests:
    type: bundle.ui-testing
    platform: iOS
    sources: [UITests]
    dependencies:
      - target: AIFitnessCoach

packages:
  RevenueCat:
    url: https://github.com/RevenueCat/purchases-ios
    from: "5.0.0"
```

### File Structure
```
Sources/
  App/
    AIFitnessCoachApp.swift
    Info.plist
    PrivacyInfo.xcprivacy
  Models/
    WorkoutPlan+CoreData.swift
    WorkoutLog+CoreData.swift
    BodyMetric+CoreData.swift
    UserProfile+CoreData.swift
    Exercise.swift
    Persistence.swift
  ViewModels/
    WorkoutViewModel.swift
    ActiveWorkoutViewModel.swift
    ProgressViewModel.swift
    ProfileViewModel.swift
  Views/
    ContentView.swift
    TodayView.swift
    WorkoutListView.swift
    WorkoutDetailView.swift
    ActiveWorkoutView.swift
    WorkoutLogView.swift
    ExerciseLibraryView.swift
    ProgressView.swift
    ProfileView.swift
    SettingsView.swift
    Components/
      ExerciseCard.swift
      RestTimerView.swift
      WeightChart.swift
      StreakBadge.swift
  Services/
    OpenAIService.swift
    KeychainService.swift
    ExerciseLibraryService.swift
  Resources/
    Assets.xcassets/
    AIFitnessCoach.xcdatamodeld/
Tests/
  WorkoutViewModelTests.swift
  ExerciseLibraryTests.swift
  ProgressCalculationTests.swift
UITests/
  AIFitnessCoachUITests.swift
```

### Design
- **Color scheme:** Electric orange (#FF6B35), dark charcoal (#1A1A2E), white
- **Icons:** Dumbbell, flame, heart, trophy using SF Symbols
- **Typography:** Bold workout names, clear set/rep numbers
- **Mood:** High energy, motivational, clean

## App Store Metadata
- **Name:** AI Fitness Coach - Trainer
- **Subtitle:** Personalized Workout Plans AI
- **Keywords:** fitness coach,workout planner,personal trainer,exercise,gym,AI fitness
- **Description:** Your personal AI fitness coach in your pocket. Get custom workout plans, track every rep, and crush your goals with AI-powered training that adapts to you.
