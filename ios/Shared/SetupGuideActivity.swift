import ActivityKit
import Foundation

enum SetupGuideActivity {
    static let timeout: TimeInterval = 10 * 60
    static let startedKey = "setupGuideStartedAt"

    static var startedAt: Date? {
        AppGroup.defaults.object(forKey: startedKey) as? Date
    }

    static var isActive: Bool {
        startedAt != nil
    }

    static func isExpired(startedAt: Date, now: Date = Date()) -> Bool {
        now.timeIntervalSince(startedAt) >= timeout
    }

    static func startIfNeeded(dnsEnabled: Bool) {
        guard !dnsEnabled else { return }
        guard #available(iOS 16.2, *) else { return }
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        Task {
            await replaceActivity(startedAt: Date())
            try? await Task.sleep(nanoseconds: UInt64(timeout * 1_000_000_000))
            await reconcile(dnsEnabled: false)
        }
    }

    static func reconcile(dnsEnabled: Bool) async {
        if dnsEnabled {
            await endAll()
            return
        }
        if let startedAt, isExpired(startedAt: startedAt) {
            await endAll()
            return
        }
        if #available(iOS 16.2, *) {
            if Activity<SetupGuideAttributes>.activities.isEmpty,
               let startedAt,
               Date().timeIntervalSince(startedAt) > 2 {
                AppGroup.defaults.removeObject(forKey: startedKey)
            }
        }
    }

    static func endAll() async {
        AppGroup.defaults.removeObject(forKey: startedKey)
        guard #available(iOS 16.2, *) else { return }
        for activity in Activity<SetupGuideAttributes>.activities {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }

    @available(iOS 16.2, *)
    private static func replaceActivity(startedAt: Date) async {
        await endActivitiesOnly()
        let state = SetupGuideAttributes.ContentState(startedAt: startedAt)
        let content = ActivityContent(state: state, staleDate: startedAt.addingTimeInterval(timeout))
        do {
            _ = try Activity.request(attributes: SetupGuideAttributes(), content: content, pushType: nil)
            AppGroup.defaults.set(startedAt, forKey: startedKey)
        } catch {
            AppGroup.defaults.removeObject(forKey: startedKey)
        }
    }

    @available(iOS 16.2, *)
    private static func endActivitiesOnly() async {
        for activity in Activity<SetupGuideAttributes>.activities {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }
}
