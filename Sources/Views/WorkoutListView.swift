import SwiftUI

struct WorkoutListView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @State private var workoutVM = WorkoutViewModel()
    @State private var profileVM = ProfileViewModel()
    @State private var showingAddPlan = false
    @State private var isGenerating = false

    var body: some View {
        NavigationStack {
            List {
                if workoutVM.workoutPlans.isEmpty {
                    ContentUnavailableView(
                        "No Workout Plans",
                        systemImage: "dumbbell",
                        description: Text("Tap + to generate your first AI workout plan")
                    )
                    .listRowBackground(Color.clear)
                } else {
                    ForEach(workoutVM.workoutPlans) { plan in
                        NavigationLink(destination: WorkoutDetailView(plan: plan, workoutVM: workoutVM)) {
                            WorkoutPlanRow(plan: plan)
                        }
                    }
                    .onDelete(perform: deletePlans)
                }
            }
            .navigationTitle("Workouts")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        Task {
                            await generateAIPlan()
                        }
                    } label: {
                        if isGenerating {
                            ProgressView()
                        } else {
                            Label("AI Plan", systemImage: "sparkles")
                        }
                    }
                    .disabled(isGenerating)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink(destination: ExerciseLibraryView()) {
                        Label("Library", systemImage: "books.vertical")
                    }
                }
            }
            .onAppear {
                workoutVM = WorkoutViewModel(context: viewContext)
                profileVM = ProfileViewModel(context: viewContext)
            }
        }
    }

    private func deletePlans(at offsets: IndexSet) {
        offsets.forEach { workoutVM.deleteWorkoutPlan(workoutVM.workoutPlans[$0]) }
    }

    private func generateAIPlan() async {
        guard let profile = profileVM.profile else { return }
        isGenerating = true
        await workoutVM.generateAIPlan(for: profile)
        isGenerating = false
    }
}

struct WorkoutPlanRow: View {
    let plan: WorkoutPlan

    var difficultyColor: Color {
        switch plan.difficulty {
        case "beginner": return .green
        case "intermediate": return .orange
        case "advanced": return .red
        default: return .gray
        }
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(plan.name ?? "Workout")
                        .font(.headline)
                    if plan.isAIGenerated {
                        Image(systemName: "sparkles")
                            .foregroundStyle(.orange)
                            .font(.caption)
                    }
                }
                HStack(spacing: 8) {
                    Text(plan.difficulty?.capitalized ?? "")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(difficultyColor.opacity(0.15))
                        .foregroundStyle(difficultyColor)
                        .clipShape(Capsule())
                    Text("\(plan.durationMinutes) min")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}
