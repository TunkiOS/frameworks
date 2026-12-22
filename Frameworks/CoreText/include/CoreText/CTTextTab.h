/// CTTextTab: tab stops.
#ifndef __CTTEXTTAB__
#define __CTTEXTTAB__
#include <CoreText/CTParagraphStyle.h>
CF_IMPLICIT_BRIDGING_ENABLED
CF_EXTERN_C_BEGIN
CF_ASSUME_NONNULL_BEGIN

/// A reference to a text tab.
typedef const struct CF_RELATED_TYPE(NSTextTab,,) __CTTextTab *CTTextTabRef;

/// The Core Foundation type of tab stops.
CT_EXPORT CFTypeID CTTextTabGetTypeID(void) CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The attribute for tab column terminators.
CT_EXPORT const CFStringRef kCTTabColumnTerminatorsAttributeName
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// A tab stop at a place, with an alignment and options.
CT_EXPORT CTTextTabRef CTTextTabCreate(CTTextAlignment alignment, double location, CFDictionaryRef _Nullable options)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// How text lines up at the tab stop.
CT_EXPORT CTTextAlignment CTTextTabGetAlignment(CTTextTabRef tab)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Where the tab stop is, from the line's start.
CT_EXPORT double CTTextTabGetLocation(CTTextTabRef tab)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The options the tab stop was made with.
CT_EXPORT CFDictionaryRef _Nullable CTTextTabGetOptions(CTTextTabRef tab)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));
CF_ASSUME_NONNULL_END
CF_EXTERN_C_END
CF_IMPLICIT_BRIDGING_DISABLED
#endif
