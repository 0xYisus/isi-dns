import Foundation

struct DoHResult: Equatable {
    var blocked: Bool
    var kind: DNSKind
    var error: String?
    var addresses: [String]
}

enum LinkVerdict: Equatable {
    case blocked
    case notBlocked
    case nonexistent
    case failed
}

final class DoHClient {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func resolve(dohURL: URL, hostname: String, timeout: TimeInterval = 8) async -> DoHResult {
        do {
            let query = try DNSMessage.buildQuery(hostname: hostname)
            var response = try await post(dohURL: dohURL, query: query, timeout: timeout)
            if !(200...299).contains(response.status) {
                response = try await get(dohURL: dohURL, query: query, timeout: timeout)
            }
            guard (200...299).contains(response.status) else {
                return DoHResult(blocked: false, kind: .error, error: "HTTP \(response.status)", addresses: [])
            }
            let parsed = DNSMessage.parseResponse(response.data)
            let kind = DNSMessage.classify(parsed)
            return DoHResult(
                blocked: kind == .sinkhole,
                kind: kind,
                error: parsed.ok ? nil : "parse",
                addresses: parsed.addresses
            )
        } catch {
            return DoHResult(blocked: false, kind: .error, error: error.localizedDescription, addresses: [])
        }
    }

    /// NXDOMAIN alone is not treated as a block. Confirm against an unfiltered resolver.
    func resolveWithConfirmation(dohURL: URL, hostname: String, timeout: TimeInterval = 8) async -> DoHResult {
        let primary = await resolve(dohURL: dohURL, hostname: hostname, timeout: timeout)
        if primary.error != nil { return primary }
        if primary.kind == .sinkhole {
            return DoHResult(blocked: true, kind: .sinkhole, error: nil, addresses: primary.addresses)
        }
        if primary.kind == .allow {
            return primary
        }
        if primary.kind != .nxdomain {
            return primary
        }

        guard let reference = await firstWorkingReference(hostname: hostname, timeout: timeout) else {
            return DoHResult(blocked: false, kind: .error, error: "reference", addresses: [])
        }
        if reference.kind != .allow {
            return DoHResult(blocked: false, kind: .nxdomain, error: nil, addresses: [])
        }
        return DoHResult(blocked: true, kind: .nxdomain, error: nil, addresses: primary.addresses)
    }

    private func firstWorkingReference(hostname: String, timeout: TimeInterval) async -> DoHResult? {
        for url in ResolverCatalog.referenceDoHs {
            let reference = await resolve(dohURL: url, hostname: hostname, timeout: timeout)
            if reference.error == nil && reference.kind != .error {
                return reference
            }
        }
        return nil
    }

    func checkLink(hostname: String, resolver: DNSResolver) async -> LinkVerdict {
        let result = await resolveWithConfirmation(dohURL: resolver.dohURL, hostname: hostname)
        if result.error != nil { return .failed }
        if result.blocked { return .blocked }
        if result.kind == .nxdomain { return .nonexistent }
        if result.kind == .allow { return .notBlocked }
        return .failed
    }

    private struct HTTPReply {
        var status: Int
        var data: Data
    }

    private func post(dohURL: URL, query: Data, timeout: TimeInterval) async throws -> HTTPReply {
        var request = URLRequest(url: dohURL, timeoutInterval: timeout)
        request.httpMethod = "POST"
        request.setValue("application/dns-message", forHTTPHeaderField: "Content-Type")
        request.setValue("application/dns-message", forHTTPHeaderField: "Accept")
        request.httpBody = query
        let (data, response) = try await session.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        return HTTPReply(status: status, data: data)
    }

    private func get(dohURL: URL, query: Data, timeout: TimeInterval) async throws -> HTTPReply {
        var components = URLComponents(url: dohURL, resolvingAgainstBaseURL: false)!
        var items = components.queryItems ?? []
        items.append(URLQueryItem(name: "dns", value: base64URL(query)))
        components.queryItems = items
        var request = URLRequest(url: components.url!, timeoutInterval: timeout)
        request.httpMethod = "GET"
        request.setValue("application/dns-message", forHTTPHeaderField: "Accept")
        let (data, response) = try await session.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        return HTTPReply(status: status, data: data)
    }

    private func base64URL(_ data: Data) -> String {
        data.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }
}
