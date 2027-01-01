import Foundation
import Darwin

struct DNSAnswer: Equatable {
    var ok: Bool
    var rcode: Int
    var answers: Int
    var addresses: [String]
}

enum DNSKind: Equatable {
    case allow
    case sinkhole
    case nxdomain
    case error
}

enum DNSMessage {
    static let sinkholes: Set<String> = [
        "0.0.0.0",
        "127.0.0.1",
        "::",
        "::1",
        "146.112.61.104",
        "146.112.61.105",
        "146.112.61.106",
        "146.112.61.107",
        "146.112.61.108",
        "146.112.61.109",
        "146.112.61.110",
        "146.112.61.111",
        "94.140.14.33",
        "94.140.14.34",
        "94.140.14.35",
        "94.140.14.36",
        "94.140.15.33",
        "94.140.15.34",
        "94.140.15.35",
        "94.140.15.36",
        "51.15.69.11",
        // DNS4EU protective block page, IPv6, observed January 2027.
        "2001:bc8:1640:3ffd:dc00:ff:fe4a:3ec9",
        "75.2.110.227",
        "99.83.178.7",
        // CIRA Canadian Shield block landing addresses observed December 2026.
        "75.2.78.236",
        "99.83.179.4",
    ]

    static func buildQuery(hostname: String, id: UInt16 = 0x1a1d) throws -> Data {
        var data = Data()
        data.append(UInt8((id >> 8) & 0xff))
        data.append(UInt8(id & 0xff))
        data.append(contentsOf: [0x01, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00])

        let labels = hostname.trimmingCharacters(in: CharacterSet(charactersIn: ".")).split(separator: ".")
        for label in labels {
            let bytes = Array(label.utf8)
            if bytes.isEmpty || bytes.count > 63 {
                throw DNSError.invalidHostname
            }
            data.append(UInt8(bytes.count))
            data.append(contentsOf: bytes)
        }
        data.append(0)
        data.append(contentsOf: [0x00, 0x01, 0x00, 0x01])
        return data
    }

    static func parseResponse(_ data: Data) -> DNSAnswer {
        let bytes = [UInt8](data)
        guard bytes.count >= 12 else {
            return DNSAnswer(ok: false, rcode: -1, answers: 0, addresses: [])
        }

        let flags = (Int(bytes[2]) << 8) | Int(bytes[3])
        let rcode = flags & 0x0f
        let qdcount = (Int(bytes[4]) << 8) | Int(bytes[5])
        let ancount = (Int(bytes[6]) << 8) | Int(bytes[7])
        var offset = 12

        for _ in 0..<qdcount {
            guard skipName(bytes, offset: &offset) else {
                return DNSAnswer(ok: false, rcode: rcode, answers: ancount, addresses: [])
            }
            offset += 4
            if offset > bytes.count {
                return DNSAnswer(ok: false, rcode: rcode, answers: ancount, addresses: [])
            }
        }

        var addresses: [String] = []
        for _ in 0..<ancount {
            guard skipName(bytes, offset: &offset), offset + 10 <= bytes.count else { break }
            let type = (Int(bytes[offset]) << 8) | Int(bytes[offset + 1])
            let rdlength = (Int(bytes[offset + 8]) << 8) | Int(bytes[offset + 9])
            offset += 10
            if type == 1 && rdlength == 4 && offset + 4 <= bytes.count {
                addresses.append("\(bytes[offset]).\(bytes[offset + 1]).\(bytes[offset + 2]).\(bytes[offset + 3])")
            } else if type == 28 && rdlength == 16 && offset + 16 <= bytes.count {
                addresses.append(formatIPv6(Array(bytes[offset..<(offset + 16)])))
            }
            offset += rdlength
        }

        return DNSAnswer(ok: true, rcode: rcode, answers: ancount, addresses: addresses)
    }

    static func classify(_ parsed: DNSAnswer) -> DNSKind {
        guard parsed.ok else { return .error }
        if !parsed.addresses.isEmpty && parsed.addresses.allSatisfy({ isSinkhole($0) }) {
            return .sinkhole
        }
        if parsed.rcode == 3 || parsed.addresses.isEmpty {
            return .nxdomain
        }
        return .allow
    }

    static func isSinkhole(_ ip: String) -> Bool {
        let normalized = normalize(ip)
        if sinkholes.contains(normalized) {
            return true
        }
        if normalized.hasPrefix("::ffff:") {
            return isSinkhole(String(normalized.dropFirst(7)))
        }
        return false
    }

    static func normalize(_ ip: String) -> String {
        var addr4 = in_addr()
        if ip.withCString({ inet_pton(AF_INET, $0, &addr4) }) == 1 {
            var buffer = [CChar](repeating: 0, count: Int(INET_ADDRSTRLEN))
            inet_ntop(AF_INET, &addr4, &buffer, socklen_t(INET_ADDRSTRLEN))
            return String(cString: buffer)
        }
        var addr6 = in6_addr()
        if ip.withCString({ inet_pton(AF_INET6, $0, &addr6) }) == 1 {
            var buffer = [CChar](repeating: 0, count: Int(INET6_ADDRSTRLEN))
            inet_ntop(AF_INET6, &addr6, &buffer, socklen_t(INET6_ADDRSTRLEN))
            return String(cString: buffer)
        }
        return ip.lowercased()
    }

    private static func formatIPv6(_ bytes: [UInt8]) -> String {
        var addr = in6_addr()
        withUnsafeMutableBytes(of: &addr) { dest in
            for (index, byte) in bytes.enumerated() {
                dest[index] = byte
            }
        }
        var buffer = [CChar](repeating: 0, count: Int(INET6_ADDRSTRLEN))
        inet_ntop(AF_INET6, &addr, &buffer, socklen_t(INET6_ADDRSTRLEN))
        return String(cString: buffer)
    }

    private static func skipName(_ bytes: [UInt8], offset: inout Int) -> Bool {
        while offset < bytes.count && bytes[offset] != 0 {
            if (bytes[offset] & 0xc0) == 0xc0 {
                offset += 2
                return offset <= bytes.count
            }
            offset += 1 + Int(bytes[offset])
        }
        if offset < bytes.count && bytes[offset] == 0 {
            offset += 1
            return true
        }
        return false
    }
}

enum DNSError: Error {
    case invalidHostname
}
