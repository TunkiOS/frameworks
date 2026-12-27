#pragma once
#include <CoreGraphics/CGBase.h>
#include <CoreGraphics/CGEventTypes.h>
#include <CoreGraphics/CGRemoteOperation.h>

CF_IMPLICIT_BRIDGING_ENABLED

/// Makes a source with one of the states of keys and buttons.
CG_EXTERN CGEventSourceRef _Nullable CGEventSourceCreate(CGEventSourceStateID state)
    CF_SWIFT_NAME(CGEventSource.init(stateID:)) API_AVAILABLE(macos(10.4));
/// The kind of keyboard that a source's events come from.
CG_EXTERN CGEventSourceKeyboardType CGEventSourceGetKeyboardType(CGEventSourceRef _Nullable origin)
    CF_SWIFT_NAME(getter:CGEventSource.keyboardType(self:)) API_AVAILABLE(macos(10.4));
/// Sets the kind of keyboard that a source's events come from.
CG_EXTERN void CGEventSourceSetKeyboardType(CGEventSourceRef _Nullable origin, CGEventSourceKeyboardType kind)
    CF_SWIFT_NAME(setter:CGEventSource.keyboardType(self:_:)) API_AVAILABLE(macos(10.4));

/// Whether a mouse button is down now.
CG_EXTERN bool CGEventSourceButtonState(CGEventSourceStateID state, CGMouseButton button)
    CF_SWIFT_NAME(CGEventSource.buttonState(_:button:)) API_AVAILABLE(macos(10.4));
/// Whether a key is down now.
CG_EXTERN bool CGEventSourceKeyState(CGEventSourceStateID state, CGKeyCode key)
    CF_SWIFT_NAME(CGEventSource.keyState(_:key:)) API_AVAILABLE(macos(10.4));
/// The modifier keys that are down now.
CG_EXTERN CGEventFlags CGEventSourceFlagsState(CGEventSourceStateID state)
    CF_SWIFT_NAME(CGEventSource.flagsState(_:)) API_AVAILABLE(macos(10.4));

CF_IMPLICIT_BRIDGING_DISABLED
