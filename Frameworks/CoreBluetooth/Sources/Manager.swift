import Foundation

@objc @implementation
extension CBManager {
    var state: CBManagerState { CBPlatform.shared.radioState }

    var authorization: CBManagerAuthorization { CBManager.currentAuthorization }

    class var authorization: CBManagerAuthorization { currentAuthorization }
}

extension CBManager {
    /// The authorization the radio's state implies: denied when the system says unauthorized, restricted without a radio, otherwise allowed.
    @nonobjc fileprivate static var currentAuthorization: CBManagerAuthorization {
        switch CBPlatform.shared.radioState {
        case .unauthorized: return .denied
        case .unsupported: return .restricted
        default: return .allowedAlways
        }
    }
}
