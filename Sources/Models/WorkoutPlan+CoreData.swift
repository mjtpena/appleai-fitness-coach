import CoreData
import Foundation

@objc(WorkoutPlan)
public class WorkoutPlan: NSManagedObject {}

extension WorkoutPlan {
    @NSManaged public var id: UUID?
    @NSManaged public var name: String?
    @NSManaged public var description_: String?
    @NSManaged public var exercises: String?
    @NSManaged public var difficulty: String?
    @NSManaged public var durationMinutes: Int16
    @NSManaged public var targetMuscles: String?
    @NSManaged public var equipment: String?
    @NSManaged public var isAIGenerated: Bool
    @NSManaged public var createdAt: Date?

    @nonobjc public class func fetchRequest() -> NSFetchRequest<WorkoutPlan> {
        return NSFetchRequest<WorkoutPlan>(entityName: "WorkoutPlan")
    }
}

extension WorkoutPlan: Identifiable {}
extension WorkoutPlan: @unchecked Sendable {}
