import Foundation

enum DomainParser {
    /// Extract a hostname from a shared URL or a string that contains a URL or bare domain.
    static func hostname(from raw: String) -> String? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        if let host = hostnameFromURLString(trimmed) {
            return host
        }

        if let detected = firstURL(in: trimmed), let host = hostnameFromURLString(detected) {
            return host
        }

        return hostnameFromBareDomain(trimmed)
    }

    static func hostnameFromURLString(_ raw: String) -> String? {
        let candidate: String
        if raw.contains("://") {
            candidate = raw
        } else if raw.contains(".") && !raw.contains(" ") {
            candidate = "https://\(raw)"
        } else {
            return nil
        }

        guard let url = URL(string: candidate), let host = url.host, !host.isEmpty else {
            return nil
        }
        return normalize(host)
    }

    static func hostnameFromBareDomain(_ raw: String) -> String? {
        let value = raw.trimmingCharacters(in: CharacterSet(charactersIn: "."))
        guard value.contains("."), !value.contains(" "), !value.contains("/") else {
            return nil
        }
        return normalize(value)
    }

    static func normalize(_ host: String) -> String? {
        var value = host.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if value.hasSuffix(".") {
            value.removeLast()
        }
        if value.hasPrefix("[") || value.contains(":") {
            return nil
        }
        let labels = value.split(separator: ".", omittingEmptySubsequences: false)
        guard labels.count >= 2 else { return nil }
        if labels.allSatisfy({ $0.allSatisfy(\.isNumber) }) {
            return nil
        }
        for label in labels {
            if label.isEmpty || label.count > 63 { return nil }
            if label.hasPrefix("-") || label.hasSuffix("-") { return nil }
            let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-"))
            if label.unicodeScalars.contains(where: { !allowed.contains($0) }) {
                return nil
            }
        }
        return value
    }

    private static func firstURL(in text: String) -> String? {
        let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue)
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        guard let match = detector?.firstMatch(in: text, options: [], range: range),
              let url = match.url
        else {
            return nil
        }
        return url.absoluteString
    }
}
