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

#ifdef __cplusplus
}
#endif

#endif /* __HISLIDER__ */
