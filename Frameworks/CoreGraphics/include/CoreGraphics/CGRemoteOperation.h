#pragma once
#include <CoreGraphics/CGBase.h>
#include <CoreGraphics/CGError.h>
#include <CoreGraphics/CGGeometry.h>
#include <CoreFoundation/CFDate.h>

/// What an event call reports.
typedef CGError CGEventErr;

/// How many buttons, wheels or rectangles there are.
typedef uint32_t CGButtonCount;
typedef uint32_t CGWheelCount;
typedef uint32_t CGRectCount;

/// The character that a key types, and the number of the key itself.
typedef uint16_t CGCharCode;
typedef uint16_t CGKeyCode;

/// Which events of the machine's own devices still arrive while a program's are held to.
typedef CF_OPTIONS(uint32_t, CGEventFilterMask) {
    kCGEventFilterMaskPermitLocalMouseEvents = 1 << 0,
    kCGEventFilterMaskPermitLocalKeyboardEvents = 1 << 1,
    kCGEventFilterMaskPermitSystemDefinedEvents = 1 << 2
};

/// When they are held back: for a while after a posted event, or during a posted drag.
typedef CF_ENUM(uint32_t, CGEventSuppressionState) {
    kCGEventSuppressionStateSuppressionInterval = 0,
    kCGEventSuppressionStateRemoteMouseDrag = 1,
    kCGNumberOfEventSuppressionStates = 2
};
