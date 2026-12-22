/// Progress bars, relevance indicators and chasing arrows.
#ifndef __HIPROGRESSVIEWS__
#define __HIPROGRESSVIEWS__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Appearance.h>
#include <HIToolbox/CarbonEvents.h>
#include <HIToolbox/Controls.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Control values.
enum {
    /// Control: progress bar proc.
    kControlProgressBarProc = 80,
    /// Control: relevance bar proc.
    kControlRelevanceBarProc = 81
};

/// Control kind values.
enum {
    /// Control kind: progress bar.
    kControlKindProgressBar = 'prgb',
    /// Control kind: relevance bar.
    kControlKindRelevanceBar = 'relb'
};

/// The HIObject class identifier of the HI progress bar.
#define kHIProgressBarClassID CFSTR ("com.apple.HIProgressBar")

/// Control progress bar values.
enum {
    /// Control progress bar: indeterminate tag.
    kControlProgressBarIndeterminateTag = 'inde',
    /// Control progress bar: animating tag.
    kControlProgressBarAnimatingTag = 'anim'
};

/// Constants.
enum {
    /// Control chasing arrows proc.
    kControlChasingArrowsProc = 112
};

/// Constants.
enum {
    /// Control kind chasing arrows.
    kControlKindChasingArrows = 'carr'
};

/// The HIObject class identifier of the HI chasing arrows.
#define kHIChasingArrowsClassID CFSTR ("com.apple.HIChasingArrows")

/// Constants.
enum {
    /// Control chasing arrows animating tag.
    kControlChasingArrowsAnimatingTag = 'anim'
};

#ifdef __cplusplus
}
#endif

#endif /* __HIPROGRESSVIEWS__ */
