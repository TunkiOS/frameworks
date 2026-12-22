#if os(macOS)
import AppKitPrivate
import Foundation

/// What the accessibility functions and state (NSAccessibility.m) ask of
/// AppKitPrivate: the words for roles, actions and colours, the roles and
/// actions of AppKit's classes, the lines of text, and the sink that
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

    /// The role, subrole, element flag and enabled flag of the nearest class
    /// in the chain that has its own, under the keys "role", "subrole",
    /// "element" and "enabled".
    @objc class func defaults(forClassChain chain: [String]) -> [String: Any] {
        let found = AccessibilityRoles.defaults(forClassChain: chain)
        var answer: [String: Any] = ["element": found.isElement, "enabled": found.isEnabled]
        answer["role"] = found.role
        answer["subrole"] = found.subrole
        return answer
    }

    /// The role of a button cell of a kind.
    @objc class func buttonRole(_ kind: Int) -> String {
        AccessibilityRoles.button(AccessibilityRoles.ButtonKind(rawValue: kind) ?? .momentaryLight).role
    }

    /// The subrole of a button cell of a kind, or nil for none.
    @objc class func buttonSubrole(_ kind: Int) -> String? {
        AccessibilityRoles.button(AccessibilityRoles.ButtonKind(rawValue: kind) ?? .momentaryLight).subrole
    }

    /// Whether a button cell of a kind keeps a state that is its value.
    @objc class func buttonHasState(_ kind: Int) -> Bool {
        AccessibilityRoles.hasState(AccessibilityRoles.ButtonKind(rawValue: kind) ?? .momentaryLight)
    }

    /// The subrole of a window.
    @objc class func windowSubrole(titled: Bool, utility: Bool) -> String {
        AccessibilityRoles.windowSubrole(titled: titled, utility: utility)
    }

    /// The actions an element of a role offers.
    @objc class func actions(forRole role: String?) -> [String] {
        AccessibilityRoles.actions(forRole: role)
    }

    /// Whether assistive technology may set the value of an element of a
    /// role.
    @objc class func valueIsSettable(forRole role: String?) -> Bool {
        AccessibilityRoles.valueIsSettable(forRole: role)
    }

    /// Whether assistive technology may focus an element of a role.
    @objc class func focusIsSettable(forRole role: String?) -> Bool {
        AccessibilityRoles.focusIsSettable(forRole: role)
    }

    /// The reason given with the exception raised for a bad attribute
    /// value.
    @objc class func badArgumentReason(attribute: String, valueClass: String, value: String, element: String) -> String {
        AccessibilityRoles.badArgumentReason(attribute: attribute, valueClass: valueClass, value: value, element: element)
    }

    /// The error code the bad-argument exception carries.
    @objc class func badArgumentErrorCode() -> String {
        AccessibilityRoles.badArgumentErrorCode
    }

    /// The step a slider moves by.
    @objc class func sliderStep(minimum: Double, maximum: Double) -> Double {
        AccessibilityRoles.sliderStep(minimum: minimum, maximum: maximum)
    }

    /// The line a UTF-16 index of the text is on.
    @objc class func line(forIndex index: Int, in text: String) -> Int {
        AccessibilityText.line(forIndex: index, in: text)
    }

    /// The characters of a line of the text.
    @objc class func range(forLine line: Int, in text: String) -> NSRange {
        AccessibilityText.range(forLine: line, in: text)
    }

    /// The composed character at a UTF-16 index of the text.
    @objc class func composedRange(at index: Int, in text: String) -> NSRange {
        AccessibilityText.composedRange(at: index, in: text)
    }

    /// The part of the text a range covers, or nil.
    @objc class func substring(_ text: String, range: NSRange) -> String? {
        AccessibilityText.substring(text, range: range)
    }

    /// The words for a colour given in sRGB components.
    @objc class func colorName(red: Double, green: Double, blue: Double, alpha: Double) -> String {
        AccessibilityColorNames.name(red: red, green: green, blue: blue, alpha: alpha)
    }

    /// Hands the protected-content request to the installed sink.
    @objc class func setMayContainProtectedContent(_ flag: Bool) -> Bool {
        AccessibilitySinks.current.setMayContainProtectedContent(flag)
    }
}
#endif
