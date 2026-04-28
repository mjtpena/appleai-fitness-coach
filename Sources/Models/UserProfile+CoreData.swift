import CoreData
import Foundation

@objc(UserProfile)
public class UserProfile: NSManagedObject {}

extension UserProfile {
    @NSManaged public var id: UUID?
    @NSManaged public var fitnessGoal: String?
    @NSManaged public var fitnessLevel: String?
    @NSManaged public var availableEquipment: String?
    @NSManaged public var workoutsPerWeek: Int16
    @NSManaged public var sessionDurationMinutes: Int16

    @nonobjc public class func fetchRequest() -> NSFetchRequest<UserProfile> {
        return NSFetchRequest<UserProfile>(entityName: "UserProfile")
    }
}

extension UserProfile: Identifiable {}
extension UserProfile: @unchecked Sendable {}
