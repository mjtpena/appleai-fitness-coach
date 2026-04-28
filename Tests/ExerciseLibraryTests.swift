import XCTest
@testable import AIFitnessCoach

final class ExerciseLibraryTests: XCTestCase {
    func testAllExercisesLoaded() {
        XCTAssertGreaterThanOrEqual(ExerciseLibraryService.allExercises.count, 20)
    }

    func testFilterByMuscleGroup() {
        let chest = ExerciseLibraryService.exercises(forMuscleGroup: "chest")
        XCTAssertFalse(chest.isEmpty)
        XCTAssertTrue(chest.allSatisfy { $0.muscleGroups.contains("chest") })
    }

    func testFilterByEquipment() {
        let bodyweight = ExerciseLibraryService.exercises(forEquipment: "bodyweight")
        XCTAssertFalse(bodyweight.isEmpty)
        XCTAssertTrue(bodyweight.allSatisfy { $0.equipment == "bodyweight" })
    }

    func testEmptyMuscleGroupReturnsAll() {
        let all = ExerciseLibraryService.exercises(forMuscleGroup: "")
        XCTAssertEqual(all.count, ExerciseLibraryService.allExercises.count)
    }

    func testEmptyEquipmentReturnsAll() {
        let all = ExerciseLibraryService.exercises(forEquipment: "")
        XCTAssertEqual(all.count, ExerciseLibraryService.allExercises.count)
    }
}
