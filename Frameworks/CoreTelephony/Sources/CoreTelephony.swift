import Foundation
import CoreTelephonyPrivate


@objc @implementation
extension CTCarrier {}
@objc @implementation
extension CTCall {}
@objc @implementation
extension CTTelephonyNetworkInfo {
    var subscriberCellularProvider: CTCarrier? { nil }
    var serviceSubscriberCellularProviders: [String: CTCarrier]? { nil }
    var currentRadioAccessTechnology: String? { CellularService().currentRadioAccessTechnology }
    var serviceCurrentRadioAccessTechnology: [String: String]? { CellularService().serviceCurrentRadioAccessTechnology }
    var dataServiceIdentifier: String? { CellularService().dataServiceIdentifier }
    weak var delegate: (any CTTelephonyNetworkInfoDelegate)? {
        get { nil }
        set {}
    }
    var subscriberCellularProviderDidUpdateNotifier: ((CTCarrier) -> Void)? {
        get { nil }
        set {}
    }
    var serviceSubscriberCellularProvidersDidUpdateNotifier: ((String) -> Void)? {
        get { nil }
        set {}
    }
}
@objc @implementation
extension CTCallCenter {
    var currentCalls: Set<CTCall>? { nil }
    var callEventHandler: ((CTCall) -> Void)? {
        get { nil }
        set {}
    }
}
