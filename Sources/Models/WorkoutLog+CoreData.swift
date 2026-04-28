import CoreData
import Foundation

@objc(WorkoutLog)
public class WorkoutLog: NSManagedObject {}

extension WorkoutLog {
    @NSManaged public var id: UUID?
    @NSManaged public var workoutPlanId: UUID?
    @NSManaged public var date: Date?
    @NSManaged public var durationMinutes: Int16
    @NSManaged public var caloriesBurned: Int16
    @NSManaged public var exercises: String?
    @NSManaged public var notes: String?
    @NSManaged public var rating: Int16

    @nonobjc public class func fetchRequest() -> NSFetchRequest<WorkoutLog> {
        return NSFetchRequest<WorkoutLog>(entityName: "WorkoutLog")
    }
}

extension WorkoutLog: Identifiable {}
extension WorkoutLog: @unchecked Sendable {}
