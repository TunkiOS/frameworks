#include "AttributeGraphCxx/AGDescription.h"

#if TARGET_OS_MAC
#ifdef __OBJC__
#define AG_BRIDGE(v) (__bridge NSString *)(v)
#else
#define AG_BRIDGE(v) (v)
#endif
const AGDescriptionOption AGDescriptionFormat = AG_BRIDGE(CFSTR("format"));
const AGDescriptionOption AGDescriptionMaxFrames = AG_BRIDGE(CFSTR("max-frames"));
const AGDescriptionOption AGDescriptionIncludeValues = AG_BRIDGE(CFSTR("include-values"));
const AGDescriptionOption AGDescriptionTruncationLimit = AG_BRIDGE(CFSTR("truncation-limit"));
#endif
