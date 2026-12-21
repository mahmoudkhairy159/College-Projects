import XCTest

final class RunnerTests: XCTestCase {
  func testForegroundPermissionsAreConfigured() {
    let info = Bundle.main.infoDictionary
    for key in ["NSLocationWhenInUseUsageDescription", "NSPhotoLibraryUsageDescription"] {
      XCTAssertFalse((info?[key] as? String ?? "").isEmpty)
    }
  }
}
