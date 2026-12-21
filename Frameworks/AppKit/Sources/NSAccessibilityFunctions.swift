#if os(macOS)
import AppKitPrivate
import Foundation

/// What the accessibility functions (NSAccessibility.m) ask of
/// AppKitPrivate: the words for roles and actions, and the sink that
/// notifications go to.
@objc(_AppKitAccessibilitySupport)
final class AccessibilitySupport: NSObject {
    /// The words for a role, or for its subrole when AppKit names it.
    @objc class func roleDescription(_ role: String, subrole: String?) -> String {
        AccessibilityDescriptions.role(role, subrole: subrole)
    }

    /// The words for an action.
    @objc class func actionDescription(_ action: String) -> String {
        AccessibilityDescriptions.action(action)
    }

    /// Hands a notification to the installed sink.
    @objc class func post(_ notification: String, element: AnyObject, userInfo: [String: Any]?) {
        AccessibilitySinks.current.post(notification, for: element, userInfo: userInfo)
    }

    /// Hands the protected-content request to the installed sink.
    @objc class func setMayContainProtectedContent(_ flag: Bool) -> Bool {
        AccessibilitySinks.current.setMayContainProtectedContent(flag)
    }
}
#endif
