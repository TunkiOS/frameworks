// HIToolbox is a macOS framework; the C interface also builds where there is no SDK.
#if os(macOS) || !canImport(Darwin)
import Foundation
import HIToolboxPrivate
#if canImport(HIToolboxHeaders)
import HIToolboxHeaders
#endif

// Calls that report on, or ask for, interface the system draws: menu
// tracking, the Spotlight search window and the dictionary panel. Nothing
// here draws menus, and no search or dictionary service is available, so
// these report what is true of that.

private let parameterError: Int32 = -50
private let unimplemented: Int32 = -4

@c(GetMenuTrackingData)
public func menuTrackingData(_ menu: OpaquePointer?, _ output: UnsafeMutablePointer<MenuTrackingData>?) -> Int32 {
    let address = menu.map { UInt(bitPattern: UnsafeRawPointer($0)) }
    switch MenuTracking.shared.state(of: address) {
    case .failure(let failure):
        return failure.status
    case .success(let state):
        guard let output else { return parameterError }
        withUnsafeMutableBytes(of: &output.pointee.menu) { $0.storeBytes(of: state.menu, as: UInt.self) }
        output.pointee.itemSelected = state.itemSelected
        output.pointee.itemUnderMouse = state.itemUnderMouse
        output.pointee.itemRect.top = state.itemRect.top
        output.pointee.itemRect.left = state.itemRect.left
        output.pointee.itemRect.bottom = state.itemRect.bottom
        output.pointee.itemRect.right = state.itemRect.right
        output.pointee.virtualMenuTop = state.virtualTop
        output.pointee.virtualMenuBottom = state.virtualBottom
        return 0
    }
}

@c(HISearchWindowShow)
public func showSearchWindow(_ searchString: UnsafeRawPointer?, _ flags: UInt32) -> Int32 {
    // The string may be absent; if present it has to be a string. No flags
    // are defined. There is no search window to show.
    guard searchString == nil || string(searchString) != nil, flags == 0 else { return parameterError }
    return unimplemented
}

/// HIDictionaryWindowShow(dictionary, textString, selectionRange, textFont,
/// textOrigin, verticalText, viewTransform). The range and the origin are
/// passed by value, as two integers and two CGFloats. There is no
/// dictionary panel, so looking a word up shows nothing.
#if _pointerBitWidth(_64)
@c(HIDictionaryWindowShow)
public func showDictionaryWindow(_ dictionary: UnsafeRawPointer?, _ text: UnsafeRawPointer?, _ location: Int, _ length: Int,
                                 _ font: UnsafeRawPointer?, _ x: Double, _ y: Double, _ vertical: UInt8,
                                 _ transform: UnsafeRawPointer?) {}
#else
@c(HIDictionaryWindowShow)
public func showDictionaryWindow(_ dictionary: UnsafeRawPointer?, _ text: UnsafeRawPointer?, _ location: Int, _ length: Int,
                                 _ font: UnsafeRawPointer?, _ x: Float, _ y: Float, _ vertical: UInt8,
                                 _ transform: UnsafeRawPointer?) {}
#endif
#endif
