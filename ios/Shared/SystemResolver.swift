import Foundation
import Darwin

enum SystemLookup: Equatable {
    case addresses([String])
    case missing
    case timedOut
}

enum SystemResolver {
    static let controlHost = "example.com"

    static func lookup(_ hostname: String) -> (status: Int32, addresses: [String]) {
        var hints = addrinfo(
            ai_flags: AI_ADDRCONFIG,
            ai_family: AF_UNSPEC,
            ai_socktype: SOCK_STREAM,
            ai_protocol: IPPROTO_TCP,
            ai_addrlen: 0,
            ai_canonname: nil,
            ai_addr: nil,
            ai_next: nil
        )
        var result: UnsafeMutablePointer<addrinfo>?
        let status = hostname.withCString { getaddrinfo($0, nil, &hints, &result) }
        defer {
            if let result {
                freeaddrinfo(result)
            }
        }
        guard status == 0, let first = result else {
            return (status, [])
        }

        var addresses: [String] = []
        var pointer: UnsafeMutablePointer<addrinfo>? = first
        while let current = pointer {
            if let addr = current.pointee.ai_addr {
                if current.pointee.ai_family == AF_INET {
                    var sockaddr = addr.withMemoryRebound(to: sockaddr_in.self, capacity: 1) { $0.pointee }
                    var buffer = [CChar](repeating: 0, count: Int(INET_ADDRSTRLEN))
                    inet_ntop(AF_INET, &sockaddr.sin_addr, &buffer, socklen_t(INET_ADDRSTRLEN))
                    addresses.append(String(cString: buffer))
                } else if current.pointee.ai_family == AF_INET6 {
                    var sockaddr = addr.withMemoryRebound(to: sockaddr_in6.self, capacity: 1) { $0.pointee }
                    var buffer = [CChar](repeating: 0, count: Int(INET6_ADDRSTRLEN))
                    inet_ntop(AF_INET6, &sockaddr.sin6_addr, &buffer, socklen_t(INET6_ADDRSTRLEN))
                    addresses.append(String(cString: buffer))
                }
            }
            pointer = current.pointee.ai_next
        }
        return (status, addresses)
    }

    static func lookup(_ hostname: String, timeout: TimeInterval = 4) async -> SystemLookup {
        await withCheckedContinuation { continuation in
            let lock = NSLock()
            var finished = false
            DispatchQueue.global(qos: .userInitiated).async {
                let result = lookup(hostname)
                lock.lock()
                defer { lock.unlock() }
                guard !finished else { return }
                finished = true
                if result.status == 0, !result.addresses.isEmpty {
                    continuation.resume(returning: .addresses(result.addresses))
                } else {
                    continuation.resume(returning: .missing)
                }
            }
            DispatchQueue.global().asyncAfter(deadline: .now() + timeout) {
                lock.lock()
                defer { lock.unlock() }
                guard !finished else { return }
                finished = true
                continuation.resume(returning: .timedOut)
            }
        }
    }

    static func addresses(for hostname: String) -> [String]? {
        let result = lookup(hostname)
        guard result.status == 0, !result.addresses.isEmpty else { return nil }
        return result.addresses
    }

    static func isBlockedOnSystem(hostname: String) -> Bool? {
        guard let control = addresses(for: controlHost), !control.isEmpty else {
            return nil
        }
        guard let answers = addresses(for: hostname) else {
            return true
        }
        if answers.isEmpty {
            return true
        }
        return answers.allSatisfy { DNSMessage.isSinkhole($0) }
    }
}
