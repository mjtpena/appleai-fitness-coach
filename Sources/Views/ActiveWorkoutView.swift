import SwiftUI

struct ActiveWorkoutView: View {
    let plan: WorkoutPlan
    /// Called when the workout finishes; passes (elapsedSeconds, estimatedCalories).
    var onComplete: ((Int, Int) -> Void)? = nil

    @State private var activeVM = ActiveWorkoutViewModel()
    @State private var showingFinishAlert = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if activeVM.isWorkoutComplete {
                    WorkoutCompleteView(
                        elapsedSeconds: activeVM.elapsedSeconds,
                        exerciseCount: activeVM.exercises.count,
                        estimatedCalories: activeVM.estimatedCalories
                    ) {
                        onComplete?(activeVM.elapsedSeconds, activeVM.estimatedCalories)
                        dismiss()
                    }
                } else {
                    VStack(spacing: 8) {
                        if !activeVM.exercises.isEmpty {
                            ProgressView(value: activeVM.progress)
                                .tint(.orange)
                                .padding(.horizontal)
                            Text("Exercise \(activeVM.currentExerciseIndex + 1) of \(activeVM.exercises.count)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.top)

                    Spacer()

                    if let exercise = activeVM.currentExercise {
                        VStack(spacing: 24) {
                            Text(exercise.name)
                                .font(.largeTitle.bold())
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)

                            Text(exercise.reps)
                                .font(.title2)
                                .foregroundStyle(.secondary)

                            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: min(exercise.sets, 4)), spacing: 16) {
                                ForEach(0..<exercise.sets, id: \.self) { setIndex in
                                    Button {
                                        activeVM.completeSet(exerciseIndex: activeVM.currentExerciseIndex, setIndex: setIndex)
                                    } label: {
                                        VStack {
                                            Text("Set \(setIndex + 1)")
                                                .font(.caption)
                                            Image(systemName: activeVM.exercises[activeVM.currentExerciseIndex].completedSets[setIndex] ? "checkmark.circle.fill" : "circle")
                                                .font(.title)
                                                .foregroundStyle(activeVM.exercises[activeVM.currentExerciseIndex].completedSets[setIndex] ? .orange : .gray)
                                        }
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .background(Color(.systemGray6))
                                        .clipShape(RoundedRectangle(cornerRadius: 12))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal)

                            if activeVM.isResting {
                                RestTimerView(
                                    timeRemaining: activeVM.restTimeRemaining,
                                    totalTime: activeVM.currentRestDuration
                                ) {
                                    activeVM.stopRestTimer()
                                }
                            }
                        }
                    }

                    Spacer()

                    HStack(spacing: 16) {
                        Button {
                            showingFinishAlert = true
                        } label: {
                            Text("Finish Early")
                                .font(.subheadline)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(.systemGray5))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }

                        Button {
                            activeVM.nextExercise()
                        } label: {
                            Text(activeVM.currentExerciseIndex < activeVM.exercises.count - 1 ? "Next Exercise" : "Finish Workout")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(.orange)
                                .foregroundStyle(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle(plan.name ?? "Workout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // Dismiss button at top-right
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingFinishAlert = true
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                            .font(.title3)
                    }
                }
            }
            .alert("Finish Workout?", isPresented: $showingFinishAlert) {
                Button("Continue", role: .cancel) {}
                Button("Finish", role: .destructive) { activeVM.finishWorkout() }
            }
            .onAppear {
                activeVM.loadExercises(from: plan)
            }
        }
    }
}

struct WorkoutCompleteView: View {
    let elapsedSeconds: Int
    let exerciseCount: Int
    let estimatedCalories: Int
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "trophy.fill")
                .font(.system(size: 80))
                .foregroundStyle(.orange)

            Text("Workout Complete!")
                .font(.largeTitle.bold())

            VStack(spacing: 8) {
                HStack(spacing: 40) {
                    VStack {
                        Text("\(elapsedSeconds / 60)")
                            .font(.title.bold())
                        Text("minutes")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    VStack {
                        Text("\(exerciseCount)")
                            .font(.title.bold())
                        Text("exercises")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    VStack {
                        Text("\(estimatedCalories)")
                            .font(.title.bold())
                        Text("kcal")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 16))

            Button(action: onDismiss) {
                Text("Done")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.orange)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(.horizontal)
        }
        .padding()
    }
}
