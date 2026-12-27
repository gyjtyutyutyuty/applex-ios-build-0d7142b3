import XCTest
@testable import AppleX

/// The worker and the Telegram bot mint `APPLEX-XXXX-XXXX-XXXX`. A validator
/// that expected groups of six rejected every real key on the activation
/// screen, so the shape is pinned here.
final class KeyFormatTests: XCTestCase {
    private let service = LicenseService.shared

    func testCurrentFormatIsAccepted() {
        XCTAssertTrue(service.isWellFormed("APPLEX-AB12-CD34-EF56"))
        XCTAssertTrue(service.isWellFormed("APPLEX-DEMO-2026-0001"))
        XCTAssertTrue(service.isWellFormed("APPLEX-9YAV-TBZ9-H3VR"))
    }

    func testPlaceholdersAreRefused() {
        XCTAssertFalse(service.isWellFormed("APPLEX-XXXX-XXXX-XXXX"))
        XCTAssertFalse(service.isWellFormed("APPLEX-0000-0000-0000"))
        XCTAssertFalse(service.isWellFormed("APPLEX-ABCD-ABCD-ABCD"))
    }

    func testOtherGroupSizesAreAccepted() {
        XCTAssertTrue(service.isWellFormed("APPLEX-AB12CD-34EF56-789012"))
        XCTAssertTrue(service.isWellFormed("APPLEX-AB123-CD456-EF789"))
    }

    func testShortOrForeignKeysAreRefused() {
        XCTAssertFalse(service.isWellFormed("APPLEX-AB12-CD34"))
        XCTAssertFalse(service.isWellFormed("MTX-AB12-CD34-EF56"))
        XCTAssertFalse(service.isWellFormed("APPLEX-AB12-CD34-EF56-78"))
        XCTAssertFalse(service.isWellFormed("APPLEX-ABC-CD34-EF56"))
        XCTAssertFalse(service.isWellFormed("NEXM-AB12-CD34-EF56"))
        XCTAssertFalse(service.isWellFormed("NEXM-AB12CD-34EF56-789012"))
        XCTAssertFalse(service.isWellFormed(""))
    }

    func testNormalizeStripsAndUppercases() {
        XCTAssertEqual(service.normalize(" applex-ab12-cd34-ef56\n"), "APPLEX-AB12-CD34-EF56")
        XCTAssertEqual(service.normalize("APPLEX-AB12-CD34-EF56 ok"), "APPLEX-AB12-CD34-EF56")
        XCTAssertEqual(service.normalize("Key: APPLEX-AB12CD-34EF56-789012"), "APPLEX-AB12CD-34EF56-789012")
    }

    func testNormalizeFindsTheKeyInsideBotText() {
        XCTAssertEqual(service.normalize("Key: APPLEX-AB12-CD34-EF56"), "APPLEX-AB12-CD34-EF56")
        XCTAssertEqual(
            service.normalize("APPLEX IOS\nTu key: applex-ab12-cd34-ef56\nVence: 14-01-2027"),
            "APPLEX-AB12-CD34-EF56"
        )
    }

    func testNormalizeIgnoresTheHelpPlaceholder() {
        // Pasting the whole /start reply used to send APPLEX-XXXX-XXXX-XXXX and
        // the server answered "Key inexistente", which read like a bad key.
        let pasted = """
        APPLEX · generador de keys
        /key [días] [plan] [cantidad]
        /info APPLEX-XXXX-XXXX-XXXX     — estado de una key
        KEY APPLEX
        APPLEX-AB12-CD34-EF56
        Plan: EXTERNAL
        """
        XCTAssertEqual(service.normalize(pasted), "APPLEX-AB12-CD34-EF56")
    }
}
