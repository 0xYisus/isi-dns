import XCTest
@testable import ISIDNS

final class DomainParserTests: XCTestCase {
    func testHTTPSURL() {
        XCTAssertEqual(DomainParser.hostname(from: "https://login.example.com/path?q=1"), "login.example.com")
    }

    func testUppercaseAndTrailingDot() {
        XCTAssertEqual(DomainParser.hostname(from: "HTTP://Example.COM./"), "example.com")
    }

    func testBareDomain() {
        XCTAssertEqual(DomainParser.hostname(from: "phish.test"), "phish.test")
    }

    func testKeepsSubdomain() {
        XCTAssertEqual(DomainParser.hostname(from: "https://malware.wicar.org/"), "malware.wicar.org")
        XCTAssertEqual(DomainParser.hostname(from: "malware.wicar.org"), "malware.wicar.org")
    }

    func testURLInsideSentence() {
        XCTAssertEqual(
            DomainParser.hostname(from: "See https://secure.example.org/a for details"),
            "secure.example.org"
        )
    }

    func testRejectsEmptyAndIPLiteral() {
        XCTAssertNil(DomainParser.hostname(from: "   "))
        XCTAssertNil(DomainParser.hostname(from: "https://127.0.0.1/"))
        XCTAssertNil(DomainParser.hostname(from: "not a host"))
    }
}
