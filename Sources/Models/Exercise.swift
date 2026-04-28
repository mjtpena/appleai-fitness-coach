import Foundation

struct Exercise: Identifiable, Codable, Sendable {
    let id: String
    let name: String
    let muscleGroups: [String]
    let defaultSets: Int
    let defaultReps: String
    let instructions: [String]
    let category: String
    let equipment: String
}
