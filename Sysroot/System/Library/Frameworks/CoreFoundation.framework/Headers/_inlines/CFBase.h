/* The inline function of <CoreFoundation/CFBase.h>. */
#ifndef _SYSROOT_INLINES_COREFOUNDATION_CFBASE_H_
#define _SYSROOT_INLINES_COREFOUNDATION_CFBASE_H_

/* len items from loc on. */
CF_INLINE CFRange CFRangeMake(CFIndex loc, CFIndex len) {
    CFRange range = { loc, len };
    return range;
}

#endif
