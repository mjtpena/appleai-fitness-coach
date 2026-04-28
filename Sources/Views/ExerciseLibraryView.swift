import SwiftUI

struct ExerciseLibraryView: View {
    @State private var searchText = ""
    @State private var selectedMuscle = ""
    @State private var selectedExercise: Exercise?

    private let muscles = ["", "chest", "back", "shoulders", "biceps", "triceps", "quads", "hamstrings", "glutes", "core", "cardio"]
    private let muscleLabels = ["All", "Chest", "Back", "Shoulders", "Biceps", "Triceps", "Quads", "Hamstrings", "Glutes", "Core", "Cardio"]

    private var filteredExercises: [Exercise] {
        let byMuscle = ExerciseLibraryService.exercises(forMuscleGroup: selectedMuscle)
        if searchText.isEmpty { return byMuscle }
        return byMuscle.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(muscles.enumerated()), id: \.offset) { index, muscle in
                        Button {
                            selectedMuscle = muscle
                        } label: {
                            Text(muscleLabels[index])
                                .font(.caption.bold())
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(selectedMuscle == muscle ? Color.orange : Color(.systemGray5))
                                .foregroundStyle(selectedMuscle == muscle ? .white : .primary)
                                .clipShape(Capsule())
                        }
                    }
                }
                .padding(.horizontal)
            }
            .padding(.vertical, 8)

            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(filteredExercises) { exercise in
                        ExerciseGridCard(exercise: exercise)
                            .onTapGesture {
                                selectedExercise = exercise
                            }
                    }
                }
                .padding()
            }
        }
        .searchable(text: $searchText, prompt: "Search exercises")
        .navigationTitle("Exercise Library")
        .sheet(item: $selectedExercise) { exercise in
            ExerciseDetailView(exercise: exercise)
        }
    }
}

struct ExerciseGridCard: View {
    let exercise: Exercise

    private var categoryIcon: String {
        switch exercise.category {
        case "cardio": return "heart.fill"
        case "flexibility": return "figure.flexibility"
        default: return "dumbbell.fill"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: categoryIcon)
                .font(.title2)
                .foregroundStyle(.orange)
            Text(exercise.name)
                .font(.subheadline.bold())
            Text(exercise.muscleGroups.prefix(2).joined(separator: ", "))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct ExerciseDetailView: View {
    let exercise: Exercise
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(exercise.muscleGroups.joined(separator: " • "))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Text(exercise.equipment.capitalized)
                                .font(.caption)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Color.orange.opacity(0.15))
                                .foregroundStyle(.orange)
                                .clipShape(Capsule())
                        }
                        Spacer()
                        VStack(alignment: .trailing) {
                            Text("\(exercise.defaultSets) sets")
                                .font(.headline)
                            Text(exercise.defaultReps)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.horizontal)

                    Divider()

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Instructions")
                            .font(.headline)
                            .padding(.horizontal)
                        ForEach(Array(exercise.instructions.enumerated()), id: \.offset) { index, instruction in
                            HStack(alignment: .top, spacing: 12) {
                                Text("\(index + 1)")
                                    .font(.headline)
                                    .frame(width: 28, height: 28)
                                    .background(Color.orange)
                                    .foregroundStyle(.white)
                                    .clipShape(Circle())
                                Text(instruction)
                                    .font(.body)
                            }
                            .padding(.horizontal)
                        }
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle(exercise.name)
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
