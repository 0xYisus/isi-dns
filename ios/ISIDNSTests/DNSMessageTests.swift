import XCTest
@testable import ISIDNS

final class DNSMessageTests: XCTestCase {
    func testBuildQueryHasHeaderAndQuestion() throws {
        let query = try DNSMessage.buildQuery(hostname: "example.com", id: 0x1a1d)
        XCTAssertEqual(query[0], 0x1a)
        XCTAssertEqual(query[1], 0x1d)
        XCTAssertEqual(query[2], 0x01)
        XCTAssertGreaterThan(query.count, 12)
    }

    func testClassifySinkholeAndAllow() {
        let sink = DNSAnswer(ok: true, rcode: 0, answers: 1, addresses: ["0.0.0.0"])
        XCTAssertEqual(DNSMessage.classify(sink), .sinkhole)

        let allow = DNSAnswer(ok: true, rcode: 0, answers: 1, addresses: ["1.2.3.4"])
        XCTAssertEqual(DNSMessage.classify(allow), .allow)

        let missing = DNSAnswer(ok: true, rcode: 3, answers: 0, addresses: [])
        XCTAssertEqual(DNSMessage.classify(missing), .nxdomain)
    }

    func testParseARecord() throws {
        var response = Data()
        response.append(contentsOf: [0x1a, 0x1d, 0x81, 0x80, 0x00, 0x01, 0x00, 0x01, 0x00, 0x00, 0x00, 0x00])
        response.append(contentsOf: [7])
        response.append(contentsOf: Array("example".utf8))
        response.append(contentsOf: [3])
        response.append(contentsOf: Array("com".utf8))
        response.append(0)
        response.append(contentsOf: [0x00, 0x01, 0x00, 0x01])
        response.append(contentsOf: [0xc0, 0x0c])
        response.append(contentsOf: [0x00, 0x01, 0x00, 0x01, 0x00, 0x00, 0x00, 0x3c, 0x00, 0x04])
        response.append(contentsOf: [1, 2, 3, 4])

        let parsed = DNSMessage.parseResponse(response)
        XCTAssertTrue(parsed.ok)
        XCTAssertEqual(parsed.rcode, 0)
        XCTAssertEqual(parsed.addresses, ["1.2.3.4"])
        XCTAssertEqual(DNSMessage.classify(parsed), .allow)
    }
}
