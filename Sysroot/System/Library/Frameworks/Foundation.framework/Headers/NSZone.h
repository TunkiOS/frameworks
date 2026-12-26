/* Memory zones, which allocate no differently from malloc now, and the
 * functions that move an object between ARC and Core Foundation. See
 * "Memory Management" and CFBridgingRetain in Apple's Foundation
 * documentation. */
#ifndef _SYSROOT_NS_ZONE_H
#define _SYSROOT_NS_ZONE_H

#include <CoreFoundation/CFBase.h>
#include <Foundation/NSObjCRuntime.h>
#include <objc/NSObject.h>

@class NSString;

typedef struct _NSZone NSZone;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT NSZone *NSDefaultMallocZone(void) NS_SWIFT_UNAVAILABLE("zones are not used") OBJC_ARC_UNAVAILABLE;
FOUNDATION_EXPORT void *NSZoneMalloc(NSZone *_Nullable zone, NSUInteger size) NS_SWIFT_UNAVAILABLE("zones are not used") OBJC_ARC_UNAVAILABLE;
FOUNDATION_EXPORT void NSZoneFree(NSZone *_Nullable zone, void *memory) NS_SWIFT_UNAVAILABLE("zones are not used") OBJC_ARC_UNAVAILABLE;

/* Pages of memory. */
FOUNDATION_EXPORT NSUInteger NSPageSize(void);
FOUNDATION_EXPORT NSUInteger NSLogPageSize(void);
FOUNDATION_EXPORT NSUInteger NSRoundUpToMultipleOfPageSize(NSUInteger bytes);
FOUNDATION_EXPORT NSUInteger NSRoundDownToMultipleOfPageSize(NSUInteger bytes);

/* An object given to Core Foundation, which must release it, and one taken
 * from it, whose reference passes to the caller. */
#if __has_feature(objc_arc)
NS_INLINE CF_RETURNS_RETAINED CFTypeRef _Nullable CFBridgingRetain(id _Nullable object) {
    return (__bridge_retained CFTypeRef)object;
}
NS_INLINE id _Nullable CFBridgingRelease(CFTypeRef CF_CONSUMED _Nullable object) {
    return (__bridge_transfer id)object;
}
#else
NS_INLINE CF_RETURNS_RETAINED CFTypeRef _Nullable CFBridgingRetain(id _Nullable object) {
    return object ? CFRetain((CFTypeRef)object) : NULL;
}
NS_INLINE NS_RETURNS_RETAINED id _Nullable CFBridgingRelease(CFTypeRef CF_CONSUMED _Nullable object) {
    return [(id)object autorelease];
}
#endif

NS_ASSUME_NONNULL_END

#endif
