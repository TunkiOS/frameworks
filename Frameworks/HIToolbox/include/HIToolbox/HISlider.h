/// The slider view.
#ifndef __HISLIDER__
#define __HISLIDER__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/HIView.h>
#include <HIToolbox/MacWindows.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Control slider values.
enum {
    /// Control slider: proc.
    kControlSliderProc = 48,
    /// Control slider: live feedback.
    kControlSliderLiveFeedback = (1 << 0),
    /// Control slider: has tick marks.
    kControlSliderHasTickMarks = (1 << 1),
    /// Control slider: reverse direction.
    kControlSliderReverseDirection = (1 << 2),
    /// Control slider: non directional.
    kControlSliderNonDirectional = (1 << 3)
};

/// The control slider orientation type.
typedef UInt16 ControlSliderOrientation;

/// Control slider values.
enum {
    /// Control slider: points down or right.
    kControlSliderPointsDownOrRight = 0,
    /// Control slider: points up or left.
    kControlSliderPointsUpOrLeft = 1,
    /// Control slider: does not point.
    kControlSliderDoesNotPoint = 2
};

/// Constants.
enum {
    /// Control kind slider.
    kControlKindSlider = 'sldr'
};

/// The HIObject class identifier of the HI slider.
#define kHISliderClassID CFSTR ("com.apple.HISlider")

#if !__LP64__

// The slider for 32-bit programs.

/// Makes a slider along the longer side of its bounds.
extern OSStatus CreateSliderControl(WindowRef window, const Rect *boundsRect, SInt32 value, SInt32 minimum, SInt32 maximum, ControlSliderOrientation orientation, UInt16 numTickMarks, Boolean liveTracking, ControlActionUPP liveTrackingProc, ControlRef *outControl);

/// Which way a slider's thumb points.
extern ControlSliderOrientation HISliderGetThumbOrientation(HIViewRef inSlider);

/// Points a slider's thumb another way.
extern OSStatus HISliderSetThumbOrientation(HIViewRef inSlider, ControlSliderOrientation inOrientation);

/// The number of tick marks along a slider.
extern ItemCount HISliderGetTickMarkCount(HIViewRef inSlider);

/// Sets the number of tick marks along a slider.
extern OSStatus HISliderSetTickMarkCount(HIViewRef inSlider, ItemCount inNumTicks);

#endif

#ifdef __cplusplus
}
#endif

#endif /* __HISLIDER__ */
