/// The segmented view.
#ifndef __HISEGMENTEDVIEW__
#define __HISEGMENTEDVIEW__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/HIView.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The HIObject class identifier of the HI segmented view.
#define kHISegmentedViewClassID CFSTR ("com.apple.HISegmentedView")

/// Constants.
enum {
    /// HI segmented view kind.
    kHISegmentedViewKind = 'sgmt'
};

/// HI segment behavior values.
enum {
    /// HI segment behavior: momentary.
    kHISegmentBehaviorMomentary = 1,
    /// HI segment behavior: radio.
    kHISegmentBehaviorRadio = 2,
    /// HI segment behavior: toggles.
    kHISegmentBehaviorToggles = 3,
    /// HI segment behavior: sticky.
    kHISegmentBehaviorSticky = 4
};

/// The HI segment behavior type.
typedef UInt32 HISegmentBehavior;

/// HI segment values.
enum {
    /// HI segment: no attributes.
    kHISegmentNoAttributes = 0,
    /// HI segment: send cmd to user focus.
    kHISegmentSendCmdToUserFocus = (1 << 0)
};

#ifdef __cplusplus
}
#endif

#endif /* __HISEGMENTEDVIEW__ */
