import Foundation
import CoreLocation
import CoreMotion
import UIKit

// UIView adopts Core Location's and Core Motion's body protocols, and not
// Nearby Interaction's, whose adoption the SDK leaves switched off. The
// expected answers were recorded from the system's UIKit on Mac Catalyst
// 27.0; the same program runs against it.

private func protocolNamed(_ name: String) -> Protocol? {
    NSProtocolFromString(name)
}

private func testViewAdoptsBodyProtocols() {
    for name in ["CLBodyIdentifiable", "CMBodyIdentifiable"] {
        guard let proto = protocolNamed(name) else {
            check(false, "\(name) is registered with the runtime")
            continue
        }
        check(class_conformsToProtocol(UIView.self, proto), "UIView itself lists \(name)")
        check(!class_conformsToProtocol(UIResponder.self, proto), "UIResponder does not list \(name)")
        // A subclass inherits the adoption without listing it.
        check(!class_conformsToProtocol(UIWindow.self, proto), "UIWindow does not list \(name) itself")
        check(UIWindow.conforms(to: proto), "but UIWindow conforms to \(name) through UIView")
    }
    let nearby = protocolNamed("NIBodyIdentifiable").map { class_conformsToProtocol(UIView.self, $0) } ?? false
    check(!nearby, "UIView does not adopt NIBodyIdentifiable")
}

@available(iOS 27.0, macCatalyst 27.0, *)
@MainActor private func testSwiftSeesConformances() {
    let view = UIView(frame: .zero)
    let location: any CLBodyIdentifiable = view
    let motion: any CMBodyIdentifiable = view
    check(location === motion, "a view is usable as either protocol from Swift")
    check((UILabel(frame: .zero) as AnyObject) is any CLBodyIdentifiable, "and so is a subclass")
}

func runBodyIdentifiableTests() {
    testViewAdoptsBodyProtocols()
    if #available(iOS 27.0, macCatalyst 27.0, *) {
        MainActor.assumeIsolated { testSwiftSeesConformances() }
    }
}
