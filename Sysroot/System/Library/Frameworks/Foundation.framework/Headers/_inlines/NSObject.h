/* The inline functions of <Foundation/NSObject.h>: an object passing between
   Objective-C, whose references the compiler may count, and CoreFoundation,
   whose references the program counts. */
#ifndef _SYSROOT_INLINES_FOUNDATION_NSOBJECT_H_
#define _SYSROOT_INLINES_FOUNDATION_NSOBJECT_H_

/* A CoreFoundation reference the caller must release. */
NS_INLINE CF_RETURNS_RETAINED CFTypeRef _Nullable CFBridgingRetain(id _Nullable X) {
#if __has_feature(objc_arc)
    return (__bridge_retained CFTypeRef)X;
#else
    return X ? CFRetain((CFTypeRef)X) : NULL;
#endif
}

/* An object in place of a reference the caller would have released. */
NS_INLINE id _Nullable CFBridgingRelease(CFTypeRef CF_CONSUMED _Nullable X) NS_RETURNS_RETAINED {
#if __has_feature(objc_arc)
    return (__bridge_transfer id)X;
#else
    return [(id)X autorelease];
#endif
}

#endif
