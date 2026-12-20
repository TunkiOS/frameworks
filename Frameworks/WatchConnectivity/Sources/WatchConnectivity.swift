import Foundation
import WatchConnectivityPrivate


@objc @implementation
extension WCSessionUserInfoTransfer {}
@objc @implementation
extension WCSessionFileTransfer {}
@objc @implementation
extension WCSession {
    @nonobjc private static let instance = WCSession()
    @nonobjc private let connection = UnavailableSession()
    class func isSupported() -> Bool { UnavailableSession().isSupported }
    @objc(defaultSession) class var `default`: WCSession { instance }
    weak var delegate: (any WCSessionDelegate)?
    @objc(activateSession) func activate() {}
    var activationState: WCSessionActivationState { .notActivated }
    @objc(paired) var isPaired: Bool { @objc(isPaired) get { false } }
    @objc(watchAppInstalled) var isWatchAppInstalled: Bool { @objc(isWatchAppInstalled) get { false } }
    @objc(complicationEnabled) var isComplicationEnabled: Bool { @objc(isComplicationEnabled) get { false } }
    @objc(reachable) var isReachable: Bool { @objc(isReachable) get { false } }
    var hasContentPending: Bool { false }
    var applicationContext: [String: Any] { connection.applicationContext }
    var receivedApplicationContext: [String: Any] { connection.receivedApplicationContext }
    var outstandingUserInfoTransfers: [WCSessionUserInfoTransfer] { [] }
    var outstandingFileTransfers: [WCSessionFileTransfer] { [] }
    func updateApplicationContext(_ applicationContext: [String: Any]) throws { throw connection.failure }
    func sendMessage(_ message: [String: Any], replyHandler: (([String: Any]) -> Void)?, errorHandler: ((Error) -> Void)?) {
        errorHandler?(connection.failure)
    }
    func transferUserInfo(_ userInfo: [String: Any]) -> WCSessionUserInfoTransfer? { nil }
    func transferCurrentComplicationUserInfo(_ userInfo: [String: Any]) -> WCSessionUserInfoTransfer? { nil }
}
