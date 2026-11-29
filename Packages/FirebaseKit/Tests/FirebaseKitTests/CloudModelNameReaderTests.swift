import XCTest
@testable import FirebaseKit

final class CloudModelNameReaderTests: XCTestCase {
    func test_modelName_returnsTheNameStoredInRemoteConfig() async throws {
        let reader = CloudModelNameReader { "gemini-4-neon" }

        let name = try await reader.modelName()

        XCTAssertEqual(name, "gemini-4-neon")
    }

    func test_modelName_trimsSpacesAroundTheName() async throws {
        let reader = CloudModelNameReader { "  gemini-4-neon \n" }

        let name = try await reader.modelName()

        XCTAssertEqual(name, "gemini-4-neon")
    }

    func test_modelName_throwsNameMissing_whenRemoteConfigHasNoName() async {
        let reader = CloudModelNameReader { "" }

        do {
            _ = try await reader.modelName()
            XCTFail("Expected nameMissingInRemoteConfig")
        } catch {
            XCTAssertEqual(error as? CloudModelError, .nameMissingInRemoteConfig)
        }
    }
}
