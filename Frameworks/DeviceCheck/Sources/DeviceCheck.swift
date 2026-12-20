import Foundation
import DeviceCheckPrivate


@objc @implementation
extension DCDevice {
    @nonobjc private static let instance = DCDevice()
    @objc(currentDevice) class var current: DCDevice { instance }
    @objc(supported) var isSupported: Bool { @objc(isSupported) get { DeviceAttestation.isSupported } }
    func generateToken(completionHandler completion: @escaping (Data?, Error?) -> Void) {
        DeviceAttestation.completeUnavailable { completion($0, $1) }
    }
}
@objc @implementation
extension DCAppAttestService {
    @nonobjc private static let instance = DCAppAttestService()
    @objc(sharedService) class var shared: DCAppAttestService { instance }
    @objc(supported) var isSupported: Bool { @objc(isSupported) get { DeviceAttestation.isSupported } }
    func generateKey(completionHandler: @escaping (String?, Error?) -> Void) {
        DeviceAttestation.completeUnavailable { completionHandler($0, $1) }
    }
    func attestKey(_ keyId: String, clientDataHash: Data, completionHandler: @escaping (Data?, Error?) -> Void) {
        DeviceAttestation.completeUnavailable { completionHandler($0, $1) }
    }
    func generateAssertion(_ keyId: String, clientDataHash: Data, completionHandler: @escaping (Data?, Error?) -> Void) {
        DeviceAttestation.completeUnavailable { completionHandler($0, $1) }
    }
}
