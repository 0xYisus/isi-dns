import Foundation
import NetworkExtension

enum PrivateRelaySettings {
    static let key = "allowPrivateRelay"
    static let matchDomains = ["mask.icloud.com", "mask-h2.icloud.com"]

    static func isAllowed() -> Bool {
        AppGroup.defaults.bool(forKey: key)
    }

    static func setAllowed(_ allowed: Bool) {
        AppGroup.defaults.set(allowed, forKey: key)
    }
}

enum DNSOnDemandRules {
    static func make(active: Bool, allowPrivateRelay: Bool) -> [NEOnDemandRule] {
        if !active {
            let disconnect = NEOnDemandRuleDisconnect()
            disconnect.interfaceTypeMatch = .any
            return [disconnect]
        }

        var rules: [NEOnDemandRule] = []
        if allowPrivateRelay {
            let evaluate = NEOnDemandRuleEvaluateConnection()
            let connection = NEEvaluateConnectionRule(
                matchDomains: PrivateRelaySettings.matchDomains,
                andAction: .neverConnect
            )
            evaluate.connectionRules = [connection]
            rules.append(evaluate)
        }

        let connect = NEOnDemandRuleConnect()
        connect.interfaceTypeMatch = .any
        rules.append(connect)
        return rules
    }
}
