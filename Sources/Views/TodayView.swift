import SwiftUI
import CoreData

struct TodayView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @State private var workoutVM = WorkoutViewModel()
    @State private var progressVM = ProgressViewModel()
    @State private var profileVM = ProfileViewModel()
    @State private var showingActiveWorkout = false
    @State private var selectedPlan: WorkoutPlan?
    @State private var isGenerating = false

    private let quotes = [
        "The only bad workout is the one that didn't happen.",
        "Push harder than yesterday if you want a different tomorrow.",
        "Your body can stand almost anything. It's your mind you have to convince.",
        "Don't count the days, make the days count.",
        "Sweat is just fat crying."
    ]

    private var todayQuote: String {
        let cal = Calendar.current
        let doy = cal.ordinality(of: .day, in: .year, for: Date()) ?? 1
        return quotes[doy % quotes.count]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    HStack {
                        StreakBadge(streak: progressVM.currentStreak)
                        Spacer()
                        VStack(alignment: .trailing) {
                            Text("Total Workouts")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text("\(progressVM.totalWorkouts)")
                                .font(.title2.bold())
                        }
                    }
                    .padding(.horizontal)

                    if let plan = workoutVM.workoutPlans.first {
                        NextWorkoutCard(plan: plan) {
                            selectedPlan = plan
                            showingActiveWorkout = true
                        }
                    } else {
                        NoWorkoutScheduledCard(isGenerating: isGenerating) {
                            Task { await generateFirstPlan() }
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Daily Motivation")
                            .font(.headline)
                        Text(todayQuote)
                            .font(.body)
                            .italic()
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal)

                    if let lastLog = workoutVM.workoutLogs.first {
                        LastWorkoutCard(log: lastLog, plans: workoutVM.workoutPlans)
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Today")
            .onAppear {
                workoutVM = WorkoutViewModel(context: viewContext)
                progressVM = ProgressViewModel(context: viewContext)
                profileVM = ProfileViewModel(context: viewContext)
            }
            .fullScreenCover(isPresented: $showingActiveWorkout) {
                if let plan = selectedPlan {
                    ActiveWorkoutView(plan: plan, onComplete: { duration, calories in
                        workoutVM.logWorkout(
                            planId: plan.id,
                            duration: Int16(duration / 60),
                            calories: Int16(calories),
                            rating: 4
                        )
                        progressVM.refresh()
                    })
                }
            }
        }
    }

    private func generateFirstPlan() async {
        guard let profile = profileVM.profile else { return }
        isGenerating = true
        await workoutVM.generateAIPlan(for: profile)
        isGenerating = false
    }
}

struct NoWorkoutScheduledCard: View {
    let isGenerating: Bool
    let onGenerate: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "dumbbell.fill")
                .font(.system(size: 50))
                .foregroundStyle(.orange)
            Text("No workout scheduled")
                .font(.title2.bold())
            Text("Generate your first plan!")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button(action: onGenerate) {
                if isGenerating {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding()
                } else {
                    Label("Generate AI Plan", systemImage: "sparkles")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.orange)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
            .disabled(isGenerating)
        }
        .padding(30)
        .frame(maxWidth: .infinity)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }
}

struct NextWorkoutCard: View {
    let plan: WorkoutPlan
    let onStart: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading) {
                    Text("Next Workout")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(plan.name ?? "Workout")
                        .font(.title2.bold())
                }
                Spacer()
                Image(systemName: "dumbbell.fill")
                    .font(.title)
                    .foregroundStyle(.orange)
            }
            HStack(spacing: 16) {
                Label("\(plan.durationMinutes) min", systemImage: "clock")
                Label(plan.difficulty?.capitalized ?? "Beginner", systemImage: "speedometer")
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)

            Button(action: onStart) {
                Text("Start Workout")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.orange)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }
}

struct LastWorkoutCard: View {
    let log: WorkoutLog
    let plans: [WorkoutPlan]

    private var planName: String {
        guard let planId = log.workoutPlanId else { return "Workout" }
        return plans.first { $0.id == planId }?.name ?? "Workout"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Last Workout")
                .font(.headline)
            HStack {
                VStack(alignment: .leading) {
                    Text(planName)
                        .font(.subheadline.bold())
                    if let date = log.date {
                        Text(date, style: .relative)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text("\(log.durationMinutes) min")
                        .font(.subheadline)
                    HStack(spacing: 2) {
                        ForEach(1...5, id: \.self) { star in
                            Image(systemName: star <= log.rating ? "star.fill" : "star")
                                .foregroundStyle(.orange)
                                .font(.caption)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal)
    }
}
