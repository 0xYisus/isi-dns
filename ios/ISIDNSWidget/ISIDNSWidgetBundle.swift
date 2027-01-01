import SwiftUI
import WidgetKit

@main
struct ISIDNSWidgetBundle: WidgetBundle {
    var body: some Widget {
        ProtectionWidget()
        if #available(iOS 18.0, *) {
            ProtectionControl()
        }
        if #available(iOS 16.2, *) {
            SetupGuideLiveActivity()
        }
    }
}
