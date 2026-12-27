// The names HIAccessibility.h gives for roles and actions, for the 32-bit
// HIToolbox off Apple platforms. The Accessibility API isn't here.

#if !canImport(Darwin) && !_pointerBitWidth(_64)
import HIToolboxHeaders
import HIToolboxPrivate

/// HICopyAccessibilityRoleDescription: what a role, with a subrole or without,
/// is called. NULL for one that isn't known.
@c(HICopyAccessibilityRoleDescription)
public func copyAccessibilityRoleDescription(_ role: UnsafeRawPointer?, _ subrole: UnsafeRawPointer?) -> UnsafeMutableRawPointer? {
    guard let role = string(role) else { return nil }
    return AccessibilityDescriptions.role(role, subrole: string(subrole)).flatMap(createString)
}

/// HICopyAccessibilityActionDescription: what an action is called. NULL for
/// one that isn't known.
@c(HICopyAccessibilityActionDescription)
public func copyAccessibilityActionDescription(_ action: UnsafeRawPointer?) -> UnsafeMutableRawPointer? {
    string(action).flatMap(AccessibilityDescriptions.action).flatMap(createString)
}
#endif
