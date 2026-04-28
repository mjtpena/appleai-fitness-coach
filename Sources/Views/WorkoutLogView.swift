import SwiftUI

struct WorkoutLogView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @State private var workoutVM = WorkoutViewModel()
    @State private var showingAddLog = false

    private var groupedLogs: [(String, [WorkoutLog])] {
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d, yyyy"

        let grouped = Dictionary(grouping: workoutVM.workoutLogs) { log -> String in
            guard let date = log.date else { return "Unknown" }
            let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)) ?? date
            return "Week of \(formatter.string(from: weekStart))"
        }
        return grouped.sorted { $0.key > $1.key }
    }

    var body: some View {
        NavigationStack {
            Group {
                if workoutVM.workoutLogs.isEmpty {
                    ContentUnavailableView(
                        "No Workout History",
                        systemImage: "list.clipboard",
                        description: Text("Complete your first workout to see history")
                    )
                } else {
                    List {
                        ForEach(groupedLogs, id: \.0) { week, logs in
                            Section(header: Text(week)) {
                                ForEach(logs) { log in
                                    WorkoutLogRow(log: log, plans: workoutVM.workoutPlans)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Workout Log")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddLog = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddLog) {
                AddWorkoutLogView(workoutVM: workoutVM)
            }
            .onAppear {
                workoutVM = WorkoutViewModel(context: viewContext)
            }
        }
    }
}

struct WorkoutLogRow: View {
    let log: WorkoutLog
    let plans: [WorkoutPlan]

    private var planName: String {
        guard let planId = log.workoutPlanId else { return "Workout" }
        return plans.first { $0.id == planId }?.name ?? "Workout"
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(planName)
                    .font(.headline)
                if let date = log.date {
                    Text(date, style: .date)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                HStack(spacing: 2) {
                    ForEach(1...5, id: \.self) { star in
                        Image(systemName: star <= log.rating ? "star.fill" : "star")
                            .foregroundStyle(.orange)
                            .font(.caption2)
                    }
                }
            }
            Spacer()
            VStack(alignment: .trailing) {
                Text("\(log.durationMinutes) min")
                    .font(.subheadline.bold())
                Text("\(log.caloriesBurned) kcal")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

struct AddWorkoutLogView: View {
    let workoutVM: WorkoutViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var selectedPlan: WorkoutPlan?
    @State private var duration: Int = 30
    @State private var calories: Int = 200
    @State private var rating: Int = 3
    @State private var notes: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Workout") {
                    Picker("Plan", selection: $selectedPlan) {
                        Text("None").tag(Optional<WorkoutPlan>.none)
                        ForEach(workoutVM.workoutPlans) { plan in
                            Text(plan.name ?? "").tag(Optional(plan))
                        }
                    }
                }
                Section("Stats") {
                    Stepper("Duration: \(duration) min", value: $duration, in: 5...180, step: 5)
                    Stepper("Calories: \(calories)", value: $calories, in: 0...2000, step: 50)
                }
                Section("Rating") {
                    HStack {
                        ForEach(1...5, id: \.self) { star in
                            Image(systemName: star <= rating ? "star.fill" : "star")
                                .foregroundStyle(.orange)
                                .font(.title2)
                                .onTapGesture { rating = star }
                        }
                    }
                }
                Section("Notes") {
                    TextField("Optional notes", text: $notes, axis: .vertical)
                }
            }
            .navigationTitle("Log Workout")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        workoutVM.logWorkout(
                            planId: selectedPlan?.id,
                            duration: Int16(duration),
                            calories: Int16(calories),
                            rating: Int16(rating),
                            notes: notes
                        )
                        dismiss()
                    }
                }
            }
        }
    }
}
