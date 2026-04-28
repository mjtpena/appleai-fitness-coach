import Foundation
import CoreData
import SwiftUI

@MainActor
@Observable
class WorkoutViewModel {
    private let context: NSManagedObjectContext
    var workoutPlans: [WorkoutPlan] = []
    var workoutLogs: [WorkoutLog] = []
    var isGenerating = false
    var errorMessage: String?

    init(context: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.context = context
        fetchPlans()
        fetchLogs()
    }

    func fetchPlans() {
        let request = WorkoutPlan.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \WorkoutPlan.createdAt, ascending: false)]
        workoutPlans = (try? context.fetch(request)) ?? []
    }

    func fetchLogs() {
        let request = WorkoutLog.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \WorkoutLog.date, ascending: false)]
        workoutLogs = (try? context.fetch(request)) ?? []
    }

    func addWorkoutPlan(name: String, difficulty: String, durationMinutes: Int16, description: String = "") {
        let plan = WorkoutPlan(context: context)
        plan.id = UUID()
        plan.name = name
        plan.description_ = description
        plan.difficulty = difficulty
        plan.durationMinutes = durationMinutes
        plan.createdAt = Date()
        plan.isAIGenerated = false
        saveContext()
        fetchPlans()
    }

    func deleteWorkoutPlan(_ plan: WorkoutPlan) {
        context.delete(plan)
        saveContext()
        fetchPlans()
    }

    func logWorkout(planId: UUID?, duration: Int16, calories: Int16, rating: Int16, notes: String = "") {
        let log = WorkoutLog(context: context)
        log.id = UUID()
        log.workoutPlanId = planId
        log.date = Date()
        log.durationMinutes = duration
        log.caloriesBurned = calories
        log.rating = rating
        log.notes = notes
        saveContext()
        fetchLogs()
    }

    func generateAIPlan(for profile: UserProfile) async {
        isGenerating = true
        errorMessage = nil
        let service = OpenAIService()
        // Extract primitive values to avoid sendability issues with NSManagedObject
        let goal = profile.fitnessGoal ?? "build_muscle"
        let level = profile.fitnessLevel ?? "intermediate"
        let days = profile.workoutsPerWeek
        let duration = profile.sessionDurationMinutes
        let equipment = profile.availableEquipment ?? "[\"bodyweight\"]"
        do {
            let json = try await service.generateWorkoutPlan(goal: goal, level: level, days: days, duration: duration, equipment: equipment)
            parseAndSavePlan(json: json)
        } catch {
            errorMessage = error.localizedDescription
        }
        isGenerating = false
    }

    private func parseAndSavePlan(json: String) {
        var jsonString = json
        // Strip any markdown fences or leading text; keep only the JSON object
        if let range = json.range(of: "\\{[\\s\\S]*\\}", options: .regularExpression) {
            jsonString = String(json[range])
        }

        // Graceful fallback: tolerate nil planName by substituting a default
        guard let data = jsonString.data(using: .utf8),
              let parsed = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            errorMessage = "Could not parse AI response — saved default plan."
            saveDefaultFallbackPlan()
            return
        }

        let planName = (parsed["planName"] as? String)?.isEmpty == false
            ? parsed["planName"] as! String
            : "AI Workout Plan"

        let plan = WorkoutPlan(context: context)
        plan.id = UUID()
        plan.name = planName
        plan.isAIGenerated = true
        plan.createdAt = Date()
        plan.difficulty = parsed["difficulty"] as? String ?? "intermediate"
        plan.durationMinutes = Int16(parsed["durationMinutes"] as? Int ?? 45)

        if let schedule = parsed["weeklySchedule"] as? [[String: Any]] {
            plan.exercises = (try? JSONSerialization.data(withJSONObject: schedule))
                .flatMap { String(data: $0, encoding: .utf8) } ?? "[]"
            let muscles = schedule.compactMap { $0["focus"] as? String }.joined(separator: ", ")
            plan.targetMuscles = muscles
        }
        saveContext()
        fetchPlans()
    }

    private func saveDefaultFallbackPlan() {
        let plan = WorkoutPlan(context: context)
        plan.id = UUID()
        plan.name = "AI Workout Plan"
        plan.isAIGenerated = true
        plan.createdAt = Date()
        plan.difficulty = "intermediate"
        plan.durationMinutes = 45
        saveContext()
        fetchPlans()
    }

    private func saveContext() {
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            context.rollback()
            errorMessage = "Failed to save: \(error.localizedDescription)"
        }
    }
}
