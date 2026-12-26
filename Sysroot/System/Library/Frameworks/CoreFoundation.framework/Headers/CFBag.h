/* Bags: values, each any number of times. The callbacks say how a bag keeps
 * and compares them; those named kCFType are for objects. See "CFBag" and
 * "CFMutableBag" in Apple's Core Foundation documentation. */
#ifndef _SYSROOT_CF_BAG_H
#define _SYSROOT_CF_BAG_H

#include <CoreFoundation/CFBase.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

struct CF_BRIDGED_TYPE(id) CF_BRIDGED_MUTABLE_TYPE(id) __CFBag;
typedef const struct __CFBag *CFBagRef;
typedef struct __CFBag *CFMutableBagRef;

typedef const void *(*CFBagRetainCallBack)(CFAllocatorRef allocator, const void *value);
typedef void (*CFBagReleaseCallBack)(CFAllocatorRef allocator, const void *value);
typedef CFStringRef (*CFBagCopyDescriptionCallBack)(const void *value);
typedef Boolean (*CFBagEqualCallBack)(const void *left, const void *right);
typedef CFHashCode (*CFBagHashCallBack)(const void *value);
typedef struct {
    CFIndex version;
    CFBagRetainCallBack retain;
    CFBagReleaseCallBack release;
    CFBagCopyDescriptionCallBack copyDescription;
    CFBagEqualCallBack equal;
    CFBagHashCallBack hash;
} CFBagCallBacks;
CF_EXPORT const CFBagCallBacks kCFTypeBagCallBacks;
CF_EXPORT const CFBagCallBacks kCFCopyStringBagCallBacks;

typedef void (*CFBagApplierFunction)(const void *value, void *context);

CF_EXPORT CFTypeID CFBagGetTypeID(void);

/* Making bags. */
CF_EXPORT CFBagRef CFBagCreate(CFAllocatorRef allocator, const void **values, CFIndex count,
                               const CFBagCallBacks *callbacks);
CF_EXPORT CFBagRef CFBagCreateCopy(CFAllocatorRef allocator, CFBagRef bag);
CF_EXPORT CFMutableBagRef CFBagCreateMutable(CFAllocatorRef allocator, CFIndex capacity,
                                             const CFBagCallBacks *callbacks);
CF_EXPORT CFMutableBagRef CFBagCreateMutableCopy(CFAllocatorRef allocator, CFIndex capacity, CFBagRef bag);

/* Reading. The count and the values are with every repetition. */
CF_EXPORT CFIndex CFBagGetCount(CFBagRef bag);
CF_EXPORT CFIndex CFBagGetCountOfValue(CFBagRef bag, const void *value);
CF_EXPORT Boolean CFBagContainsValue(CFBagRef bag, const void *value);
CF_EXPORT const void *CFBagGetValue(CFBagRef bag, const void *value);
CF_EXPORT Boolean CFBagGetValueIfPresent(CFBagRef bag, const void *candidate, const void **value);
CF_EXPORT void CFBagGetValues(CFBagRef bag, const void **values);
CF_EXPORT void CFBagApplyFunction(CFBagRef bag, CFBagApplierFunction CF_NOESCAPE function, void *context);

/* Changing: Add puts in one more, Replace changes one that is present, and
 * Set does whichever applies. */
CF_EXPORT void CFBagAddValue(CFMutableBagRef bag, const void *value);
CF_EXPORT void CFBagReplaceValue(CFMutableBagRef bag, const void *value);
CF_EXPORT void CFBagSetValue(CFMutableBagRef bag, const void *value);
CF_EXPORT void CFBagRemoveValue(CFMutableBagRef bag, const void *value);
CF_EXPORT void CFBagRemoveAllValues(CFMutableBagRef bag);

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
