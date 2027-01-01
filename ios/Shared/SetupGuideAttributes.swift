import ActivityKit
import Foundation

@available(iOS 16.2, *)
struct SetupGuideAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var startedAt: Date
    }
}
