/// CTRunDelegate: room in text for something else.
#ifndef __CTRUNDELEGATE__
#define __CTRUNDELEGATE__
#include <CoreText/CTRun.h>
CF_IMPLICIT_BRIDGING_ENABLED
CF_EXTERN_C_BEGIN
CF_ASSUME_NONNULL_BEGIN

/// A reference to a run delegate.
typedef const struct CF_BRIDGED_TYPE(id) __CTRunDelegate *CTRunDelegateRef;

/// The Core Foundation type of run delegates.
CT_EXPORT CFTypeID CTRunDelegateGetTypeID(void) CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The function for a run delegate deallocate callback.
typedef void (*CTRunDelegateDeallocateCallback) (void *refCon);

/// The function for a run delegate get ascent callback.
typedef CGFloat (*CTRunDelegateGetAscentCallback) (void *refCon);

/// The function for a run delegate get descent callback.
typedef CGFloat (*CTRunDelegateGetDescentCallback) (void *refCon);

/// The function for a run delegate get width callback.
typedef CGFloat (*CTRunDelegateGetWidthCallback) (void *refCon);

/// The layout of run delegate callbacks.
typedef struct {
    CFIndex version;
    CTRunDelegateDeallocateCallback dealloc;
    CTRunDelegateGetAscentCallback getAscent;
    CTRunDelegateGetDescentCallback getDescent;
    CTRunDelegateGetWidthCallback getWidth;
} CTRunDelegateCallbacks;

/// Constants: run delegate version 1 and those like it.
enum {
    /// Run delegate version 1.
    kCTRunDelegateVersion1 = 1,
    /// Run delegate current version.
    kCTRunDelegateCurrentVersion = kCTRunDelegateVersion1
};

/// A run delegate from callbacks that say how much room its text takes.
CT_EXPORT CTRunDelegateRef _Nullable CTRunDelegateCreate(const CTRunDelegateCallbacks* callbacks, void *_Nullable refCon)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The value the delegate's callbacks are given.
CT_EXPORT void *CTRunDelegateGetRefCon(CTRunDelegateRef runDelegate)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

#pragma mark -
#if defined(__OBJC__)
/// Gives an image that stands in text and suits the size of its font.
@protocol CTAdaptiveImageProviding
- (CGImageRef _Nullable)imageForProposedSize:(CGSize)proposedSize scaleFactor:(CGFloat)scaleFactor imageOffset:(out CGPoint * _Nonnull)outImageOffset imageSize:(out CGSize * _Nonnull)outImageSize CF_RETURNS_NOT_RETAINED;
@end
#endif
CF_ASSUME_NONNULL_END
CF_EXTERN_C_END
CF_IMPLICIT_BRIDGING_DISABLED
#endif
