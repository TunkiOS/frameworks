import Foundation

/// The names a text animation is logged by, kept for the life of the program so the C function can
/// hand them out without ownership.
private enum TextAnimationNames {
    static let anticipate: NSString = "Awaiting-new-text animation"
    static let remove: NSString = "Text removal animation"
    static let insert: NSString = "Text insertion animation"
    static let unknown: NSString = "Unknown text animation"
}

// QUIRK: anticipate, remove and insert have names; every other value, the grammar indication
// (10) included, is "Unknown text animation". Observed by calling the function for 0 to 10, -1 and
// 100 on Mac Catalyst 27.0, pinned by Tests/TextOverlayTests.swift.

/// A short English name of a text animation, for logs. It passes an Objective-C object, so it is
/// exported under the C name from a function of another name.
@_cdecl("UIWritingToolsCoordinatorTextAnimationDebugDescription")
public func _compatWritingToolsTextAnimationDebugDescription(_ animationType: Int) -> Unmanaged<NSString> {
    let name: NSString = switch animationType {
    case UIWritingToolsCoordinator.TextAnimation.anticipate.rawValue: TextAnimationNames.anticipate
    case UIWritingToolsCoordinator.TextAnimation.remove.rawValue: TextAnimationNames.remove
    case UIWritingToolsCoordinator.TextAnimation.insert.rawValue: TextAnimationNames.insert
    default: TextAnimationNames.unknown
    }
    return Unmanaged.passUnretained(name)
}
