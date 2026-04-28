import Foundation
import SwiftUI

struct WorkoutExercise: Identifiable, Sendable {
    let id = UUID()
    var name: String
    var sets: Int
    var reps: String
    var completedSets: [Bool]
    var restSeconds: Int

    init(name: String, sets: Int, reps: String, restSeconds: Int = 60) {
        self.name = name
        self.sets = sets
        self.reps = reps
        self.completedSets = Array(repeating: false, count: sets)
        self.restSeconds = restSeconds
    }
}

@MainActor
@Observable
class ActiveWorkoutViewModel {
    var exercises: [WorkoutExercise] = []
    var currentExerciseIndex: Int = 0
    var isResting = false
    var restTimeRemaining: Int = 60
    /// Total duration of the current rest period (for progress ring display).
    var currentRestDuration: Int = 60
    var isWorkoutComplete = false
    var elapsedSeconds: Int = 0

    // nonisolated(unsafe) allows access from nonisolated deinit while the
    // timers are always created/invalidated on the main thread in practice.
    nonisolated(unsafe) private var restTimer: Timer?
    nonisolated(unsafe) private var workoutTimer: Timer?

    deinit {
        restTimer?.invalidate()
        workoutTimer?.invalidate()
    }

    var currentExercise: WorkoutExercise? {
        guard currentExerciseIndex < exercises.count else { return nil }
        return exercises[currentExerciseIndex]
    }

    var progress: Double {
        guard !exercises.isEmpty else { return 0 }
        return Double(currentExerciseIndex) / Double(exercises.count)
    }

    /// MET-based calorie estimate (moderate strength/cardio, 70 kg reference weight).
    var estimatedCalories: Int {
        let met = 5.5
        let weightKg = 70.0
        let hours = Double(elapsedSeconds) / 3600.0
        return max(1, Int(met * weightKg * hours))
    }

    func loadExercises(from plan: WorkoutPlan) {
        guard let jsonString = plan.exercises,
              let data = jsonString.data(using: .utf8),
              let schedule = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else {
            exercises = defaultExercises()
            startWorkoutTimer()
            return
        }
        var result: [WorkoutExercise] = []
        for day in schedule {
            if let dayExercises = day["exercises"] as? [[String: Any]] {
                for ex in dayExercises {
                    let name = ex["name"] as? String ?? "Exercise"
                    let sets = ex["sets"] as? Int ?? 3
                    let reps = ex["reps"] as? String ?? "10"
                    let rest = ex["rest"] as? Int ?? 60
                    result.append(WorkoutExercise(name: name, sets: sets, reps: reps, restSeconds: rest))
                }
            }
        }
        exercises = result.isEmpty ? defaultExercises() : result
        startWorkoutTimer()
    }

    func completeSet(exerciseIndex: Int, setIndex: Int) {
        // Guard: cannot complete more sets than planned
        guard exerciseIndex < exercises.count,
              setIndex < exercises[exerciseIndex].completedSets.count else { return }
        exercises[exerciseIndex].completedSets[setIndex] = true

        let allCompleted = exercises[exerciseIndex].completedSets.allSatisfy { $0 }
        if allCompleted && exerciseIndex < exercises.count - 1 {
            startRestTimer(duration: exercises[exerciseIndex].restSeconds)
        } else if allCompleted && exerciseIndex == exercises.count - 1 {
            // Last exercise completed — finish the workout
            finishWorkout()
        }
    }

    func nextExercise() {
        stopRestTimer()
        if currentExerciseIndex < exercises.count - 1 {
            currentExerciseIndex += 1
        } else {
            finishWorkout()
        }
    }

    func finishWorkout() {
        stopRestTimer()
        stopWorkoutTimer()
        isWorkoutComplete = true
    }

    func startRestTimer(duration: Int = 60) {
        restTimeRemaining = duration
        currentRestDuration = duration
        isResting = true
        restTimer?.invalidate()
        restTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                if self.restTimeRemaining > 0 {
                    self.restTimeRemaining -= 1
                } else {
                    // Auto-dismiss rest and advance to next exercise
                    self.stopRestTimer()
                    self.advanceAfterRest()
                }
            }
        }
    }

    func stopRestTimer() {
        restTimer?.invalidate()
        restTimer = nil
        isResting = false
    }

    private func advanceAfterRest() {
        if currentExerciseIndex < exercises.count - 1 {
            currentExerciseIndex += 1
        }
    }

    private func startWorkoutTimer() {
        workoutTimer?.invalidate()
        workoutTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.elapsedSeconds += 1
            }
        }
    }

    private func stopWorkoutTimer() {
        workoutTimer?.invalidate()
        workoutTimer = nil
    }

    private func defaultExercises() -> [WorkoutExercise] {
        [
            WorkoutExercise(name: "Push-ups", sets: 3, reps: "10-12"),
            WorkoutExercise(name: "Squats", sets: 3, reps: "15"),
            WorkoutExercise(name: "Plank", sets: 3, reps: "30 sec"),
        ]
    }
}
