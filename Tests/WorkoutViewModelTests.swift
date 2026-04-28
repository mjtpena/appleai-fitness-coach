import XCTest
import CoreData
@testable import AIFitnessCoach

@MainActor
final class WorkoutViewModelTests: XCTestCase {
    var controller: PersistenceController!
    var viewModel: WorkoutViewModel!

    override func setUpWithError() throws {
        controller = PersistenceController(inMemory: true)
        viewModel = WorkoutViewModel(context: controller.container.viewContext)
    }

    override func tearDownWithError() throws {
        controller = nil
        viewModel = nil
    }

    func testAddWorkoutPlan() throws {
        viewModel.addWorkoutPlan(name: "Test Plan", difficulty: "beginner", durationMinutes: 30)
        XCTAssertEqual(viewModel.workoutPlans.count, 1)
        XCTAssertEqual(viewModel.workoutPlans.first?.name, "Test Plan")
    }

    func testDeleteWorkoutPlan() throws {
        viewModel.addWorkoutPlan(name: "Delete Me", difficulty: "intermediate", durationMinutes: 45)
        XCTAssertEqual(viewModel.workoutPlans.count, 1)
        viewModel.deleteWorkoutPlan(viewModel.workoutPlans[0])
        XCTAssertEqual(viewModel.workoutPlans.count, 0)
    }

    func testLogWorkout() throws {
        viewModel.logWorkout(planId: nil, duration: 45, calories: 300, rating: 4)
        XCTAssertEqual(viewModel.workoutLogs.count, 1)
        XCTAssertEqual(viewModel.workoutLogs.first?.durationMinutes, 45)
        XCTAssertEqual(viewModel.workoutLogs.first?.rating, 4)
    }

    func testMultiplePlans() throws {
        viewModel.addWorkoutPlan(name: "Plan A", difficulty: "beginner", durationMinutes: 30)
        viewModel.addWorkoutPlan(name: "Plan B", difficulty: "advanced", durationMinutes: 60)
        XCTAssertEqual(viewModel.workoutPlans.count, 2)
    }
}
