import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    @MainActor static var preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext
        let plan = WorkoutPlan(context: viewContext)
        plan.id = UUID()
        plan.name = "Full Body Starter"
        plan.difficulty = "beginner"
        plan.durationMinutes = 30
        plan.createdAt = Date()
        plan.isAIGenerated = false
        try? viewContext.save()
        return result
    }()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "AIFitnessCoach")
        if inMemory || CommandLine.arguments.contains("--uitesting") {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
}
