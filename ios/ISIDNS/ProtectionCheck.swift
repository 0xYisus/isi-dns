import Foundation

enum CheckRowID: String, CaseIterable, Identifiable {
    case profileInstalled
    case profileEnabled
    case resolverReachable
    case testDomainBlocked
    case safeDomainResolves

    var id: String { rawValue }

    var titleKey: String {
        switch self {
        case .profileInstalled: return "check_row_installed"
        case .profileEnabled: return "check_row_enabled"
        case .resolverReachable: return "check_row_resolver"
        case .testDomainBlocked: return "check_row_blocked"
        case .safeDomainResolves: return "check_row_safe"
        }
    }
}

enum CheckRowState: Equatable {
    case pending
    case running
    case passed
    case failed
    case notApplicable
}

struct CheckRow: Equatable, Identifiable {
    var id: CheckRowID
    var state: CheckRowState
}

enum CheckFix: Equatable {
    case install
    case openSettings
    case retry
    case turnOn
}

struct CheckSummary: Equatable {
    var rows: [CheckRow]
    var finished: Bool

    var allPassed: Bool {
        finished && rows.allSatisfy { $0.state == .passed || $0.state == .notApplicable }
    }

    var firstFailure: CheckRowID? {
        rows.first { $0.state == .failed }?.id
    }

    var fix: CheckFix? {
        guard finished, let firstFailure else { return nil }
        switch firstFailure {
        case .profileInstalled:
            return .install
        case .profileEnabled, .testDomainBlocked:
            return .openSettings
        case .resolverReachable, .safeDomainResolves:
            return .retry
        }
    }

    var fixMessageKey: String? {
        guard finished, let firstFailure else { return nil }
        switch firstFailure {
        case .profileInstalled:
            return "check_fix_install"
        case .profileEnabled:
            return "check_fix_enable"
        case .resolverReachable:
            return "check_fix_resolver"
        case .testDomainBlocked:
            return "check_fix_blocked"
        case .safeDomainResolves:
            return "check_fix_safe"
        }
    }

    static func pending() -> CheckSummary {
        CheckSummary(
            rows: CheckRowID.allCases.map { CheckRow(id: $0, state: .pending) },
            finished: false
        )
    }

    static func paused() -> CheckSummary {
        CheckSummary(
            rows: CheckRowID.allCases.map { id in
                CheckRow(id: id, state: id == .profileEnabled ? .failed : .notApplicable)
            },
            finished: true
        )
    }
}

enum ProtectionCheck {
    static func systemBlocks(lookup: SystemLookup) -> Bool? {
        switch lookup {
        case .timedOut:
            return nil
        case .missing:
            return true
        case .addresses(let addresses):
            if addresses.isEmpty { return true }
            return addresses.allSatisfy { DNSMessage.isSinkhole($0) }
        }
    }
}
