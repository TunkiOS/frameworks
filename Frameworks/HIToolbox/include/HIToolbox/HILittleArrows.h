/// The little arrows (stepper) view.
#ifndef __HILITTLEARROWS__
#define __HILITTLEARROWS__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Appearance.h>
#include <HIToolbox/CarbonEvents.h>
#include <HIToolbox/Controls.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Constants.
enum {
    /// Control little arrows proc.
    kControlLittleArrowsProc = 96
};

/// Constants.
enum {
    /// Control kind little arrows.
    kControlKindLittleArrows = 'larr'
};

/// Constants.
enum {
    /// Control little arrows increment value tag.
    kControlLittleArrowsIncrementValueTag = 'incr'
};

/// The HIObject class identifier of the HI little arrows.
#define kHILittleArrowsClassID CFSTR ("com.apple.HILittleArrows")

#ifdef __cplusplus
}
#endif

#endif /* __HILITTLEARROWS__ */
