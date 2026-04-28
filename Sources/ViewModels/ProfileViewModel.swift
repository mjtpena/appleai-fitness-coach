import Foundation
import CoreData
import SwiftUI

@MainActor
@Observable
class ProfileViewModel {
    private let context: NSManagedObjectContext
    var profile: UserProfile?
    var fitnessGoal: String = "build_muscle"
    var fitnessLevel: String = "beginner"
    var selectedEquipment: Set<String> = ["bodyweight"]
    var workoutsPerWeek: Int = 3
    var sessionDurationMinutes: Int = 45

    let fitnessGoals = ["lose_weight", "build_muscle", "endurance", "flexibility"]
    let fitnessLevels = ["beginner", "intermediate", "advanced"]
    let equipmentOptions = ["bodyweight", "dumbbell", "barbell", "pull-up bar", "resistance bands", "kettlebell", "cable machine"]

    init(context: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.context = context
        fetchOrCreateProfile()
    }

    func fetchOrCreateProfile() {
        let request = UserProfile.fetchRequest()
        if let existing = try? context.fetch(request), let first = existing.first {
            profile = first
            fitnessGoal = first.fitnessGoal ?? "build_muscle"
            fitnessLevel = first.fitnessLevel ?? "beginner"
            workoutsPerWeek = Int(first.workoutsPerWeek)
            sessionDurationMinutes = Int(first.sessionDurationMinutes)
            if let equipJson = first.availableEquipment,
               let data = equipJson.data(using: .utf8),
               let array = try? JSONDecoder().decode([String].self, from: data) {
                selectedEquipment = Set(array)
            }
        } else {
            createDefaultProfile()
        }
    }

    func saveProfile() {
        if profile == nil { createDefaultProfile() }
        profile?.fitnessGoal = fitnessGoal
        profile?.fitnessLevel = fitnessLevel
        profile?.workoutsPerWeek = Int16(workoutsPerWeek)
        profile?.sessionDurationMinutes = Int16(sessionDurationMinutes)
        let equipArray = Array(selectedEquipment)
        if let data = try? JSONEncoder().encode(equipArray) {
            profile?.availableEquipment = String(data: data, encoding: .utf8)
        }
        if context.hasChanges { try? context.save() }
    }

    private func createDefaultProfile() {
        let newProfile = UserProfile(context: context)
        newProfile.id = UUID()
        newProfile.fitnessGoal = "build_muscle"
        newProfile.fitnessLevel = "beginner"
        newProfile.workoutsPerWeek = 3
        newProfile.sessionDurationMinutes = 45
        newProfile.availableEquipment = "[\"bodyweight\"]"
        try? context.save()
        profile = newProfile
    }
}
