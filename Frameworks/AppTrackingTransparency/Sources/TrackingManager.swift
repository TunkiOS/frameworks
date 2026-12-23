import Foundation

@objc @implementation
extension ATTrackingManager {
    class var trackingAuthorizationStatus: AuthorizationStatus { .denied }

    @objc(requestTrackingAuthorizationWithCompletionHandler:)
    class func requestTrackingAuthorization(completionHandler completion: @escaping (AuthorizationStatus) -> Void) {
        DispatchQueue.global().async { completion(.denied) }
    }
}
