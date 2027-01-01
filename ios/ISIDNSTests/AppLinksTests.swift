import XCTest
@testable import ISIDNS

final class AppLinksTests: XCTestCase {
    func testPublicLinksUseHTTPS() {
        XCTAssertEqual(AppLinks.site.absoluteString, "https://isidns.p3n4.com")
        XCTAssertEqual(AppLinks.creator.absoluteString, "https://jesus.p3n4.com")
        XCTAssertEqual(AppLinks.privacy.absoluteString, "https://isidns.p3n4.com/privacy/")
        XCTAssertEqual(AppLinks.site.scheme, "https")
        XCTAssertEqual(AppLinks.creator.scheme, "https")
        XCTAssertEqual(AppLinks.privacy.scheme, "https")
    }

    func testContactUsesMailto() {
        XCTAssertEqual(AppLinks.contact.scheme, "mailto")
        XCTAssertEqual(AppLinks.contact.absoluteString, "mailto:jesus@p3n4.com")
        XCTAssertEqual(AppLinks.creatorName, "Jesús Peña García")
    }
}
