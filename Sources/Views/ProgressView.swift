import SwiftUI
import Charts

struct ProgressViewTab: View {
    @Environment(\.managedObjectContext) private var viewContext
    @State private var progressVM = ProgressViewModel()
    @State private var newWeight: String = ""
    @State private var showingAddWeight = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if progressVM.totalWorkouts == 0 {
                        OnboardingPromptCard()
                    }

                    HStack(spacing: 0) {
                        StatCard(value: "\(progressVM.totalWorkouts)", label: "Workouts", icon: "dumbbell.fill")
                        Divider().frame(height: 60)
                        StatCard(value: "\(progressVM.currentStreak)", label: "Day Streak", icon: "flame.fill")
                    }
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Weekly Workouts")
                            .font(.headline)
                            .padding(.horizontal)

                        if progressVM.weeklyVolume.allSatisfy({ $0.count == 0 }) {
                            Text("Complete workouts to see your weekly volume chart here.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .padding(.horizontal)
                                .padding(.bottom, 8)
                        } else {
                            Chart(progressVM.weeklyVolume) { item in
                                BarMark(
                                    x: .value("Week", item.week),
                                    y: .value("Count", item.count)
                                )
                                .foregroundStyle(.orange)
                            }
                            .frame(height: 180)
                            .padding(.horizontal)
                        }
                    }
                    .padding(.vertical)
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal)

                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Body Weight")
                                .font(.headline)
                            Spacer()
                            Button {
                                showingAddWeight = true
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .foregroundStyle(.orange)
                            }
                        }
                        .padding(.horizontal)

                        if progressVM.bodyMetrics.isEmpty {
                            Text("Tap + to log your weight and track your progress over time.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .padding(.horizontal)
                                .padding(.bottom, 8)
                        } else {
                            WeightChart(metrics: progressVM.bodyMetrics)
                                .frame(height: 180)
                                .padding(.horizontal)
                        }
                    }
                    .padding(.vertical)
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle("Progress")
            .onAppear {
                progressVM = ProgressViewModel(context: viewContext)
            }
            .sheet(isPresented: $showingAddWeight) {
                NavigationStack {
                    Form {
                        TextField("Weight (kg)", text: $newWeight)
                            .keyboardType(.decimalPad)
                    }
                    .navigationTitle("Log Weight")
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            Button("Cancel") { showingAddWeight = false }
                        }
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Save") {
                                if let weight = Double(newWeight) {
                                    progressVM.addBodyMetric(weightKg: weight)
                                }
                                showingAddWeight = false
                                newWeight = ""
                            }
                        }
                    }
                }
                .presentationDetents([.medium])
            }
        }
    }
}

struct OnboardingPromptCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Get started", systemImage: "star.fill")
                .font(.headline)
                .foregroundStyle(.orange)
            Text("Complete your first workout to unlock progress charts, streaks, and personal records.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.orange.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal)
    }
}

struct StatCard: View {
    let value: String
    let label: String
    let icon: String

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundStyle(.orange)
            Text(value)
                .font(.title2.bold())
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
    }
}
