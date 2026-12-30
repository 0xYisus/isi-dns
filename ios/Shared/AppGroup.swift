import Foundation

enum AppGroup {
    static let identifier = "group.com.p3n4.isidns"
    static let resolverDefaultsKey = "selectedResolverID"

    static var defaults: UserDefaults {
        UserDefaults(suiteName: identifier) ?? .standard
    }
}
