import XCTest
@testable import AIStatusBar

final class AppLinksTests: XCTestCase {
    func testRepositoryLinkTargetsThePublicProject() {
        XCTAssertEqual(AppLinks.repository.scheme, "https")
        XCTAssertEqual(AppLinks.repository.host, "github.com")
        XCTAssertEqual(
            AppLinks.repository.path,
            "/equalignorecase/ai-status-bar"
        )
    }
}
