import XCTest
import Domain
@testable import AIKit

@MainActor
final class HybridSentenceFixerTests: XCTestCase {
    private let onDeviceEngine = EngineSpy()
    private let cloudEngine = EngineSpy()
    private let request = FixRequest(sentence: "voy a el gimnasio", learningLanguage: .spanish, ownLanguage: .english)

    func test_fix_answersOnDevice_whenTheModelSupportsBothLanguages() async throws {
        let fix = try await makeRouter().fix(request)

        XCTAssertEqual(fix.source, .onDevice)
        XCTAssertEqual(onDeviceEngine.requests, [request])
        XCTAssertTrue(cloudEngine.requests.isEmpty)
    }

    func test_fix_returnsTheModelsAnswer() async throws {
        let fix = try await makeRouter().fix(request)

        XCTAssertEqual(fix.correctedSentence, FixDraft.sample.correctedSentence)
        XCTAssertEqual(fix.mistake, FixDraft.sample.mistake)
        XCTAssertEqual(fix.reason, FixDraft.sample.reason)
    }

    func test_fix_answersInCloud_whenTheModelDoesNotSupportOneLanguage() async throws {
        let fix = try await makeRouter(onDeviceLanguages: [.spanish]).fix(request)

        XCTAssertEqual(fix.source, .cloud)
        XCTAssertTrue(onDeviceEngine.requests.isEmpty)
        XCTAssertEqual(cloudEngine.requests, [request])
    }

    func test_fix_answersInCloud_whenTheOnDeviceModelIsNotAvailable() async throws {
        let fix = try await makeRouter(onDeviceLanguages: []).fix(request)

        XCTAssertEqual(fix.source, .cloud)
        XCTAssertTrue(onDeviceEngine.requests.isEmpty)
    }

    func test_fix_throwsCloudPermissionNeeded_whenOnlyTheCloudCanAnswerAndItIsNotAllowed() async {
        await assertFix(makeRouter(onDeviceLanguages: [], cloudAllowed: false), throws: .cloudPermissionNeeded)

        XCTAssertTrue(cloudEngine.requests.isEmpty)
    }

    func test_fix_retriesInCloud_whenTheOnDeviceModelFails() async throws {
        onDeviceEngine.result = .failure(SampleError())

        let fix = try await makeRouter().fix(request)

        XCTAssertEqual(fix.source, .cloud)
        XCTAssertEqual(cloudEngine.requests, [request])
    }

    func test_fix_retriesInCloud_whenTheOnDeviceAnswerIsEmpty() async throws {
        onDeviceEngine.result = .success(.blank)

        let fix = try await makeRouter().fix(request)

        XCTAssertEqual(fix.source, .cloud)
    }

    func test_fix_throwsCloudPermissionNeeded_whenOnDeviceFailsAndTheCloudIsNotAllowed() async {
        onDeviceEngine.result = .failure(SampleError())

        await assertFix(makeRouter(cloudAllowed: false), throws: .cloudPermissionNeeded)
    }

    func test_fix_doesNotRetryInCloud_whenTheTaskIsCancelled() async {
        onDeviceEngine.result = .failure(CancellationError())

        do {
            _ = try await makeRouter().fix(request)
            XCTFail("Expected a cancellation")
        } catch {
            XCTAssertTrue(error is CancellationError)
        }
        XCTAssertTrue(cloudEngine.requests.isEmpty)
    }

    func test_fix_throwsEmptyAnswer_whenTheCloudAnswerIsEmpty() async {
        cloudEngine.result = .success(.blank)

        await assertFix(makeRouter(onDeviceLanguages: []), throws: .emptyAnswer)
    }

    func test_fix_passesOnTheCloudError() async {
        cloudEngine.result = .failure(SampleError())

        do {
            _ = try await makeRouter(onDeviceLanguages: []).fix(request)
            XCTFail("Expected the cloud's error")
        } catch {
            XCTAssertTrue(error is SampleError)
        }
    }

    private func makeRouter(
        onDeviceLanguages: Set<Language> = Set(Language.allCases),
        cloudAllowed: Bool = true
    ) -> HybridSentenceFixer {
        HybridSentenceFixer(
            onDeviceEngine: onDeviceEngine,
            cloudEngine: cloudEngine,
            availability: AvailabilityStub(languages: onDeviceLanguages),
            consent: ConsentStub(isCloudAllowed: cloudAllowed)
        )
    }

    private func assertFix(
        _ router: HybridSentenceFixer,
        throws expected: AnswerError,
        file: StaticString = #filePath,
        line: UInt = #line
    ) async {
        do {
            _ = try await router.fix(request)
            XCTFail("Expected \(expected)", file: file, line: line)
        } catch {
            XCTAssertEqual(error as? AnswerError, expected, file: file, line: line)
        }
    }
}
