/// Rez definitions for HISlider.h: its constants and resource templates.

#ifndef __HISLIDER_R__
#define __HISLIDER_R__

#ifndef __CORESERVICES_R__
#include <CoreServices/CoreServices.r>
#endif

/// Control slider proc.
#define kControlSliderProc 48
/// Control slider live feedback.
#define kControlSliderLiveFeedback 0x01
/// Control slider has tick marks.
#define kControlSliderHasTickMarks 0x02
/// Control slider reverse direction.
#define kControlSliderReverseDirection 0x04
/// Control slider non directional.
#define kControlSliderNonDirectional 0x08

/// Control slider points down or right.
#define kControlSliderPointsDownOrRight 0
/// Control slider points up or left.
#define kControlSliderPointsUpOrLeft 1
/// Control slider does not point.
#define kControlSliderDoesNotPoint 2

/// Control kind slider.
#define kControlKindSlider 'sldr'

#endif
