import XCTest

/// Uses the demo as a person does, and keeps pictures of its pages.
@MainActor
final class PageTests: XCTestCase {
  private var app: XCUIApplication { XCUIApplication() }

  override func setUp() async throws {
    continueAfterFailure = false
    app.launch()
  }

  func test_soak() {
    _take_shot("bath")
    app.buttons["Start soak"].tap()
    XCTAssert(app.staticTexts["Filling"].waitForExistence(timeout: 5))
    XCTAssert(app.staticTexts["Full"].waitForExistence(timeout: 30))
    _take_shot("full")
    app.buttons["Drain the tub"].tap()
    XCTAssert(app.staticTexts["Empty"].waitForExistence(timeout: 5))
  }

  func test_scenes() {
    app.buttons["Deep"].tap()
    XCTAssert(app.staticTexts["Water heat 35.5 °C"].waitForExistence(timeout: 5))
    app.buttons["Clear"].tap()
    XCTAssert(app.staticTexts["Water heat 36.5 °C"].waitForExistence(timeout: 5))
    _take_shot("clear")
  }

  func test_night() {
    app.buttons["Night"].tap()
    XCTAssert(app.buttons["Day"].waitForExistence(timeout: 5))
    _take_shot("bath_night")
    app.buttons["Parts"].tap()
    XCTAssert(app.staticTexts["Film"].waitForExistence(timeout: 5))
    _take_shot("parts_night")
    _go_to_end()
    _take_shot("colors_night")
  }

  func test_parts() {
    app.buttons["Parts"].tap()
    XCTAssert(app.staticTexts["Film"].waitForExistence(timeout: 5))
    _take_shot("parts")
    app.swipeUp()
    app.buttons["Change"].tap()
    XCTAssert(app.staticTexts["Nothing changed. This is a demo."].waitForExistence(timeout: 5))
    _take_shot("parts_low")
    _go_to_end()
    _take_shot("colors")
  }

  /// The colors are at the end of the page Parts.
  private func _go_to_end() {
    for _ in 1...3 { app.swipeUp() }
  }

  /// The light and the film need some time to come to rest.
  private func _take_shot(_ name: String) {
    Thread.sleep(forTimeInterval: 3)
    let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
    shot.name = name
    shot.lifetime = .keepAlways
    add(shot)
  }
}
