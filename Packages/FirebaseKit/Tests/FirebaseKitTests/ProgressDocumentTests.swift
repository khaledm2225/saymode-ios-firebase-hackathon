import XCTest
import Domain
@testable import FirebaseKit

final class ProgressDocumentTests: XCTestCase {
    private let date = Date(timeIntervalSince1970: 1_796_000_000)

    func test_fields_holdTheOwnerTheTextAndTheSource() {
        let summary = ProgressSummary(text: "You talked about the gym.", addedAt: date, source: .onDevice)

        let fields = ProgressDocument.fields(for: summary, userID: "user-1")

        XCTAssertEqual(fields["uid"] as? String, "user-1")
        XCTAssertEqual(fields["summary"] as? String, "You talked about the gym.")
        XCTAssertEqual(fields["source"] as? String, "onDevice")
    }

    func test_summary_readsBackWhatWasSaved() {
        let summary = ProgressSummary(text: "You talked about the gym.", addedAt: date, source: .cloud)

        let fields = ProgressDocument.fields(for: summary, userID: "user-1")

        XCTAssertEqual(ProgressDocument.summary(from: fields, addedAt: date), summary)
    }

    func test_summary_isNil_whenAFieldIsMissingOrUnknown() {
        XCTAssertNil(ProgressDocument.summary(from: [:], addedAt: date))
        XCTAssertNil(ProgressDocument.summary(from: ["summary": "Text", "source": "satellite"], addedAt: date))
        XCTAssertNil(ProgressDocument.summary(from: ["summary": "Text", "source": "cloud"], addedAt: nil))
    }
}
