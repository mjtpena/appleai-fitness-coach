import XCTest

final class AIFitnessCoachUITests: XCTestCase {
    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["--uitesting"]
        app.launch()
    }

    override func tearDownWithError() throws {
        app = nil
    }

    func testTabsExist() throws {
        XCTAssertTrue(app.tabBars.firstMatch.exists)
        XCTAssertTrue(app.tabBars.buttons["Today"].exists)
        XCTAssertTrue(app.tabBars.buttons["Workouts"].exists)
        XCTAssertTrue(app.tabBars.buttons["Log"].exists)
        XCTAssertTrue(app.tabBars.buttons["Progress"].exists)
        XCTAssertTrue(app.tabBars.buttons["Settings"].exists)
    }

    func testWorkoutsTab() throws {
        app.tabBars.buttons["Workouts"].tap()
        XCTAssertTrue(app.navigationBars["Workouts"].exists)
    }

    func testLogTab() throws {
        app.tabBars.buttons["Log"].tap()
        XCTAssertTrue(app.navigationBars["Workout Log"].exists)
    }

    func testSettingsTab() throws {
        app.tabBars.buttons["Settings"].tap()
        XCTAssertTrue(app.navigationBars["Settings"].exists)
    }

    func testProgressTab() throws {
        app.tabBars.buttons["Progress"].tap()
        XCTAssertTrue(app.navigationBars["Progress"].exists)
    }
}
