import CoreData
import Foundation

@objc(BodyMetric)
public class BodyMetric: NSManagedObject {}

extension BodyMetric {
    @NSManaged public var id: UUID?
    @NSManaged public var date: Date?
    @NSManaged public var weightKg: Double
    @NSManaged public var notes: String?

    @nonobjc public class func fetchRequest() -> NSFetchRequest<BodyMetric> {
        return NSFetchRequest<BodyMetric>(entityName: "BodyMetric")
    }
}

extension BodyMetric: Identifiable {}
extension BodyMetric: @unchecked Sendable {}
