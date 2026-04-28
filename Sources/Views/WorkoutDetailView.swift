import SwiftUI

struct WorkoutDetailView: View {
    let plan: WorkoutPlan
    let workoutVM: WorkoutViewModel
    @State private var showingActiveWorkout = false

    private var parsedExercises: [[String: Any]] {
        guard let json = plan.exercises,
              let data = json.data(using: .utf8),
              let schedule = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else { return [] }
        var result: [[String: Any]] = []
        for day in schedule {
            if let exercises = day["exercises"] as? [[String: Any]] {
                result.append(contentsOf: exercises)
            }
        }
        return result
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(plan.difficulty?.capitalized ?? "Beginner")
                            .font(.caption.bold())
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Color.orange.opacity(0.15))
                            .foregroundStyle(.orange)
                            .clipShape(Capsule())
                        Spacer()
                        Label("\(plan.durationMinutes) min", systemImage: "clock")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    if let description = plan.description_, !description.isEmpty {
                        Text(description)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    if let muscles = plan.targetMuscles, !muscles.isEmpty {
                        Label(muscles, systemImage: "figure.strengthtraining.traditional")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal)

                if !parsedExercises.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Exercises")
                            .font(.headline)
                            .padding(.horizontal)

                        ForEach(Array(parsedExercises.enumerated()), id: \.offset) { index, exercise in
                            ExerciseCard(
                                name: exercise["name"] as? String ?? "Exercise",
                                sets: exercise["sets"] as? Int ?? 3,
                                reps: exercise["reps"] as? String ?? "10",
                                muscleGroup: "",
                                index: index + 1
                            )
                            .padding(.horizontal)
                        }
                    }
                } else {
                    ContentUnavailableView("No Exercises", systemImage: "dumbbell")
                }

                Button {
                    showingActiveWorkout = true
                } label: {
                    Text("Start Workout")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.orange)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
        }
        .navigationTitle(plan.name ?? "Workout")
        .fullScreenCover(isPresented: $showingActiveWorkout) {
            ActiveWorkoutView(plan: plan, onComplete: { duration, calories in
                workoutVM.logWorkout(
                    planId: plan.id,
                    duration: Int16(duration / 60),
                    calories: Int16(calories),
                    rating: 4
                )
            })
        }
    }
}
