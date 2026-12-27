/// Disclosure buttons and triangles.
#ifndef __HIDISCLOSUREVIEWS__
#define __HIDISCLOSUREVIEWS__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/HIView.h>
#include <HIToolbox/MacWindows.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The HIObject class identifier of the HI disclosure button.
#define kHIDisclosureButtonClassID CFSTR ("com.apple.HIDisclosureButton")

/// Constants.
enum {
    /// Control kind disclosure button.
    kControlKindDisclosureButton = 'disb'
};

/// Control disclosure button values.
enum {
    /// Control disclosure button: closed.
    kControlDisclosureButtonClosed = 0,
    /// Control disclosure button: disclosed.
    kControlDisclosureButtonDisclosed = 1
};

/// Control triangle values.
enum {
    /// Control triangle: proc.
    kControlTriangleProc = 64,
    /// Control triangle: left facing proc.
    kControlTriangleLeftFacingProc = 65,
    /// Control triangle: auto toggle proc.
    kControlTriangleAutoToggleProc = 66,
    /// Control triangle: left facing auto toggle proc.
    kControlTriangleLeftFacingAutoToggleProc = 67
};

/// The control disclosure triangle orientation type.
typedef UInt16 ControlDisclosureTriangleOrientation;

/// Control disclosure triangle point values.
enum {
    /// Control disclosure triangle point: default.
    kControlDisclosureTrianglePointDefault = 0,
    /// Control disclosure triangle point: right.
    kControlDisclosureTrianglePointRight = 1,
    /// Control disclosure triangle point: left.
    kControlDisclosureTrianglePointLeft = 2
};

/// Constants.
enum {
    /// Control kind disclosure triangle.
    kControlKindDisclosureTriangle = 'dist'
};

/// The HIObject class identifier of the HI disclosure triangle.
#define kHIDisclosureTriangleClassID CFSTR ("com.apple.HIDisclosureTriangle")

/// Constants.
enum {
    /// Control triangle last value tag.
    kControlTriangleLastValueTag = 'last'
};

#if !__LP64__

// The disclosure triangle for 32-bit programs.

/// Makes a disclosure triangle.
extern OSStatus CreateDisclosureTriangleControl(WindowRef inWindow, const Rect *inBoundsRect, ControlDisclosureTriangleOrientation inOrientation, CFStringRef inTitle, SInt32 inInitialValue, Boolean inDrawTitle, Boolean inAutoToggles, ControlRef *outControl);

/// Sets the value a disclosure triangle animates from.
extern OSErr SetDisclosureTriangleLastValue(HIViewRef inDisclosureTriangle, SInt16 inValue);

/// Makes a disclosure button, closed or disclosed.
extern OSStatus CreateDisclosureButtonControl(WindowRef inWindow, const Rect *inBoundsRect, SInt32 inValue, Boolean inAutoToggles, ControlRef *outControl);

/// Sets whether a disclosure triangle draws its title.
extern OSStatus HIDisclosureTriangleSetDisplaysTitle(HIViewRef inDisclosureTriangle, Boolean inDisplaysTitle);

/// Whether a disclosure triangle draws its title.
extern Boolean HIDisclosureTriangleGetDisplaysTitle(HIViewRef inDisclosureTriangle);

#endif

#ifdef __cplusplus
}
#endif

#endif /* __HIDISCLOSUREVIEWS__ */
