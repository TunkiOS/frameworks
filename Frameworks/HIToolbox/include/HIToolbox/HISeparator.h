/// The visual separator view.
#ifndef __HISEPARATOR__
#define __HISEPARATOR__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Appearance.h>
#include <HIToolbox/CarbonEvents.h>
#include <HIToolbox/Controls.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Constants.
enum {
    /// Control separator line proc.
    kControlSeparatorLineProc = 144
};

/// Constants.
enum {
    /// Control kind separator.
    kControlKindSeparator = 'sepa'
};

/// The HIObject class identifier of the HI visual separator.
#define kHIVisualSeparatorClassID CFSTR ("com.apple.HIVisualSeparator")

#ifdef __cplusplus
}
#endif

#endif /* __HISEPARATOR__ */
