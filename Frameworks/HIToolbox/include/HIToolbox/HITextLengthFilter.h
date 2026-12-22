/// A text filter object that limits the length of text in a field.
#ifndef __HITEXTLENGTHFILTER__
#define __HITEXTLENGTHFILTER__

#include <HIToolbox/HIToolboxDependencies.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The HIObject class identifier of the HI text length filter.
#define kHITextLengthFilterClassID CFSTR ("com.apple.appobjects.HITextLengthFilter")

/// Constants.
enum {
    /// Event param text length.
    kEventParamTextLength = 'TLEN'
};

#ifdef __cplusplus
}
#endif

#endif /* __HITEXTLENGTHFILTER__ */
