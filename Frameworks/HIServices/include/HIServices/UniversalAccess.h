#pragma once
#include <os/availability.h>
#include <CoreGraphics/CoreGraphics.h>
#include <AvailabilityMacros.h>

typedef UInt32 UAZoomChangeFocusType;

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kUAZoomFocusTypeOther = 0,
    kUAZoomFocusTypeInsertionPoint = 1
};
extern Boolean UAZoomEnabled(void) API_AVAILABLE(macos(10.4));
extern OSStatus UAZoomChangeFocus(const CGRect *inRect, const CGRect *inHighlightRect, UAZoomChangeFocusType inType) API_AVAILABLE(macos(10.4));

#ifdef __cplusplus
}
#endif
