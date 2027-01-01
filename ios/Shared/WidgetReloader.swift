import Foundation
#if canImport(WidgetKit)
import WidgetKit
#endif

enum WidgetReloader {
    static func reload() {
        #if canImport(WidgetKit)
        WidgetCenter.shared.reloadTimelines(ofKind: ProtectionStore.widgetKind)
        WidgetCenter.shared.reloadAllTimelines()
        if #available(iOS 18.0, *) {
            ControlCenter.shared.reloadControls(ofKind: ProtectionStore.controlKind)
            ControlCenter.shared.reloadAllControls()
        }
        #endif
    }
}
