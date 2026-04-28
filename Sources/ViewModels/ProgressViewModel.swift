import Foundation
import CoreData
import SwiftUI

struct WeeklyVolume: Identifiable, Sendable {
    let id = UUID()
    let week: String
    let count: Int
}

struct PersonalRecord: Identifiable, Sendable {
    let id = UUID()
    let exerciseName: String
    let bestReps: String
    let date: Date
}

@MainActor
@Observable
class ProgressViewModel {
    private let context: NSManagedObjectContext
    var weeklyVolume: [WeeklyVolume] = []
    var personalRecords: [PersonalRecord] = []
    var bodyMetrics: [BodyMetric] = []
    var currentStreak: Int = 0
    var totalWorkouts: Int = 0

    init(context: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.context = context
        refresh()
    }

    func refresh() {
        fetchBodyMetrics()
        calculateWeeklyVolume()
        calculateStreak()
    }

    func addBodyMetric(weightKg: Double, notes: String = "") {
        let metric = BodyMetric(context: context)
        metric.id = UUID()
        metric.date = Date()
        metric.weightKg = weightKg
        metric.notes = notes
        if context.hasChanges { try? context.save() }
        fetchBodyMetrics()
    }

    private func fetchBodyMetrics() {
        let request = BodyMetric.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \BodyMetric.date, ascending: true)]
        bodyMetrics = (try? context.fetch(request)) ?? []
    }

    private func calculateWeeklyVolume() {
        let logRequest = WorkoutLog.fetchRequest()
        let logs = (try? context.fetch(logRequest)) ?? []
        totalWorkouts = logs.count

        let calendar = Calendar.current
        var weeklyCounts: [Int: Int] = [:]
        for log in logs {
            guard let date = log.date else { continue }
            let week = calendar.component(.weekOfYear, from: date)
            weeklyCounts[week, default: 0] += 1
        }

        let sortedWeeks = weeklyCounts.keys.sorted().suffix(4)
        weeklyVolume = sortedWeeks.map { week in
            WeeklyVolume(week: "W\(week)", count: weeklyCounts[week] ?? 0)
        }

        if weeklyVolume.isEmpty {
            weeklyVolume = [
                WeeklyVolume(week: "W1", count: 0),
                WeeklyVolume(week: "W2", count: 0),
                WeeklyVolume(week: "W3", count: 0),
                WeeklyVolume(week: "W4", count: 0)
            ]
        }
    }

    func calculateStreak() {
        let logRequest = WorkoutLog.fetchRequest()
        logRequest.sortDescriptors = [NSSortDescriptor(keyPath: \WorkoutLog.date, ascending: false)]
        let logs = (try? context.fetch(logRequest)) ?? []

        let calendar = Calendar.current
        var streak = 0
        var checkDate = calendar.startOfDay(for: Date())

        let workoutDays = Set(logs.compactMap { log -> Date? in
            guard let date = log.date else { return nil }
            return calendar.startOfDay(for: date)
        })

        while workoutDays.contains(checkDate) {
            streak += 1
            checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate) ?? checkDate
        }
        currentStreak = streak
    }
}
