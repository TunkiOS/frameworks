/* The inline function of <Foundation/NSZone.h>. */
#ifndef _SYSROOT_INLINES_FOUNDATION_NSZONE_H_
#define _SYSROOT_INLINES_FOUNDATION_NSZONE_H_

/* For the garbage collector, which is no more: the object as it is, still
   for the caller to release. */
#if !__has_feature(objc_arc)
NS_INLINE NS_RETURNS_RETAINED id _Nullable NSMakeCollectable(CFTypeRef _Nullable CF_CONSUMED cf) {
    return (id)cf;
}
#endif

#endif
