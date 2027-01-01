import Foundation

enum WidgetPendingAction: String {
    case none
    case enable
    case disable
    case showGuide
}

struct ProtectionSnapshot: Equatable {
    var isEnabled: Bool
    var configurationSaved: Bool
    var checkPassed: Bool
    var resolverNameKey: String
    var updatedAt: Date

    var showsProtected: Bool {
        isEnabled && checkPassed
    }

    static let empty = ProtectionSnapshot(
        isEnabled: false,
        configurationSaved: false,
        checkPassed: false,
        resolverNameKey: "resolver_quad9",
        updatedAt: Date(timeIntervalSince1970: 0)
    )
}

enum ProtectionStore {
    static let widgetKind = "com.p3n4.isidns.protection"
    static let controlKind = "com.p3n4.isidns.control"
    static let enabledKey = "widgetIsEnabled"
    static let savedKey = "widgetConfigurationSaved"
    static let checkKey = "widgetCheckPassed"
    static let resolverKey = "widgetResolverNameKey"
    static let updatedKey = "widgetUpdatedAt"
    static let pendingKey = "widgetPendingAction"
    static let guideDismissedKey = "widgetGuideDismissed"
    static let toggleFailedKey = "widgetToggleFailed"

    static func load() -> ProtectionSnapshot {
        let defaults = AppGroup.defaults
        let stamp = defaults.object(forKey: updatedKey) as? Date ?? Date(timeIntervalSince1970: 0)
        return ProtectionSnapshot(
            isEnabled: defaults.bool(forKey: enabledKey),
            configurationSaved: defaults.bool(forKey: savedKey),
            checkPassed: defaults.bool(forKey: checkKey),
            resolverNameKey: defaults.string(forKey: resolverKey) ?? "resolver_quad9",
            updatedAt: stamp
        )
    }

    static func save(_ snapshot: ProtectionSnapshot) {
        let defaults = AppGroup.defaults
        defaults.set(snapshot.isEnabled, forKey: enabledKey)
        defaults.set(snapshot.configurationSaved, forKey: savedKey)
        defaults.set(snapshot.checkPassed && snapshot.isEnabled, forKey: checkKey)
        defaults.set(snapshot.resolverNameKey, forKey: resolverKey)
        defaults.set(snapshot.updatedAt, forKey: updatedKey)
    }

    static func pendingAction() -> WidgetPendingAction {
        let raw = AppGroup.defaults.string(forKey: pendingKey) ?? WidgetPendingAction.none.rawValue
        return WidgetPendingAction(rawValue: raw) ?? .none
    }

    static func setPending(_ action: WidgetPendingAction) {
        AppGroup.defaults.set(action.rawValue, forKey: pendingKey)
    }

    static func clearPending() {
        setPending(.none)
    }

    static func toggleFailed() -> Bool {
        AppGroup.defaults.bool(forKey: toggleFailedKey)
    }

    static func setToggleFailed(_ failed: Bool) {
        AppGroup.defaults.set(failed, forKey: toggleFailedKey)
    }
}
