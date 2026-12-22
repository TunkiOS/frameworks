/// CTFramesetter: setting text in shapes.
#ifndef __CTFRAMESETTER__
#define __CTFRAMESETTER__
#include <CoreText/CTFrame.h>
#include <CoreText/CTTypesetter.h>
CF_IMPLICIT_BRIDGING_ENABLED
CF_EXTERN_C_BEGIN
CF_ASSUME_NONNULL_BEGIN

/// A reference to a framesetter.
typedef const struct CF_BRIDGED_TYPE(id) __CTFramesetter *CTFramesetterRef;

/// The Core Foundation type of framesetters.
CT_EXPORT CFTypeID CTFramesetterGetTypeID(void) CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// A framesetter over a typesetter.
CT_EXPORT CTFramesetterRef CTFramesetterCreateWithTypesetter(CTTypesetterRef typesetter)
    CT_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));

/// A framesetter for an attributed string.
CT_EXPORT CTFramesetterRef CTFramesetterCreateWithAttributedString(CFAttributedStringRef attrString)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Fills a path with the text from a range's start; a length of 0 takes all that fits.
CT_EXPORT CTFrameRef CTFramesetterCreateFrame(CTFramesetterRef framesetter, CFRange stringRange, CGPathRef path, CFDictionaryRef _Nullable frameAttributes)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The typesetter the framesetter uses.
CT_EXPORT CTTypesetterRef CTFramesetterGetTypesetter(CTFramesetterRef framesetter)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The size a range of text needs within limits, and the part that fits.
CT_EXPORT CGSize CTFramesetterSuggestFrameSizeWithConstraints(CTFramesetterRef framesetter, CFRange stringRange, CFDictionaryRef _Nullable frameAttributes, CGSize constraints, CFRange *_Nullable fitRange)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));
CF_ASSUME_NONNULL_END
CF_EXTERN_C_END
CF_IMPLICIT_BRIDGING_DISABLED
#endif
