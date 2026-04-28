import XCTest
import CoreData
@testable import AIFitnessCoach

@MainActor
final class ProgressCalculationTests: XCTestCase {
    var controller: PersistenceController!
    var viewModel: ProgressViewModel!
    var workoutVM: WorkoutViewModel!

    override func setUpWithError() throws {
        controller = PersistenceController(inMemory: true)
        viewModel = ProgressViewModel(context: controller.container.viewContext)
        workoutVM = WorkoutViewModel(context: controller.container.viewContext)
    }

    override func tearDownWithError() throws {
        controller = nil
        viewModel = nil
        workoutVM = nil
    }

    func testZeroStreak() {
        viewModel.calculateStreak()
        XCTAssertEqual(viewModel.currentStreak, 0)
    }

    func testStreakWithTodayWorkout() {
        workoutVM.logWorkout(planId: nil, duration: 30, calories: 200, rating: 4)
        viewModel.calculateStreak()
        XCTAssertEqual(viewModel.currentStreak, 1)
    }

    func testAddBodyMetric() {
        viewModel.addBodyMetric(weightKg: 75.5)
        XCTAssertEqual(viewModel.bodyMetrics.count, 1)
        XCTAssertEqual(viewModel.bodyMetrics.first?.weightKg, 75.5)
    }

    func testMultipleBodyMetrics() {
        viewModel.addBodyMetric(weightKg: 80.0)
        viewModel.addBodyMetric(weightKg: 79.5)
        viewModel.addBodyMetric(weightKg: 79.0)
        XCTAssertEqual(viewModel.bodyMetrics.count, 3)
    }
}
