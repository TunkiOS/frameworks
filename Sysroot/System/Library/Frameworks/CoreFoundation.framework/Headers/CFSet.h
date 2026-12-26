/* Sets: values, each once. The callbacks say how a set keeps and compares
 * them; those named kCFType are for objects. See "CFSet" and "CFMutableSet"
 * in Apple's Core Foundation documentation. */
#ifndef _SYSROOT_CF_SET_H
#define _SYSROOT_CF_SET_H

#include <CoreFoundation/CFBase.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

struct CF_BRIDGED_TYPE(NSSet) CF_BRIDGED_MUTABLE_TYPE(NSMutableSet) __CFSet;
typedef const struct __CFSet *CFSetRef;
typedef struct __CFSet *CFMutableSetRef;

typedef const void *(*CFSetRetainCallBack)(CFAllocatorRef allocator, const void *value);
typedef void (*CFSetReleaseCallBack)(CFAllocatorRef allocator, const void *value);
typedef CFStringRef (*CFSetCopyDescriptionCallBack)(const void *value);
typedef Boolean (*CFSetEqualCallBack)(const void *left, const void *right);
typedef CFHashCode (*CFSetHashCallBack)(const void *value);
typedef struct {
    CFIndex version;
    CFSetRetainCallBack retain;
    CFSetReleaseCallBack release;
    CFSetCopyDescriptionCallBack copyDescription;
    CFSetEqualCallBack equal;
    CFSetHashCallBack hash;
} CFSetCallBacks;
CF_EXPORT const CFSetCallBacks kCFTypeSetCallBacks;
CF_EXPORT const CFSetCallBacks kCFCopyStringSetCallBacks;

typedef void (*CFSetApplierFunction)(const void *value, void *context);

CF_EXPORT CFTypeID CFSetGetTypeID(void);

/* Making sets. */
CF_EXPORT CFSetRef CFSetCreate(CFAllocatorRef allocator, const void **values, CFIndex count,
                               const CFSetCallBacks *callbacks);
CF_EXPORT CFSetRef CFSetCreateCopy(CFAllocatorRef allocator, CFSetRef set);
CF_EXPORT CFMutableSetRef CFSetCreateMutable(CFAllocatorRef allocator, CFIndex capacity,
                                             const CFSetCallBacks *callbacks);
CF_EXPORT CFMutableSetRef CFSetCreateMutableCopy(CFAllocatorRef allocator, CFIndex capacity, CFSetRef set);

/* Reading. CFSetGetValue gives the member equal to the one asked for. */
CF_EXPORT CFIndex CFSetGetCount(CFSetRef set);
CF_EXPORT CFIndex CFSetGetCountOfValue(CFSetRef set, const void *value);
CF_EXPORT Boolean CFSetContainsValue(CFSetRef set, const void *value);
CF_EXPORT const void *CFSetGetValue(CFSetRef set, const void *value);
CF_EXPORT Boolean CFSetGetValueIfPresent(CFSetRef set, const void *candidate, const void **value);
CF_EXPORT void CFSetGetValues(CFSetRef set, const void **values);
CF_EXPORT void CFSetApplyFunction(CFSetRef set, CFSetApplierFunction CF_NOESCAPE function, void *context);

/* Changing: Add only what is absent, Replace only what is present, Set in
 * either case. */
CF_EXPORT void CFSetAddValue(CFMutableSetRef set, const void *value);
CF_EXPORT void CFSetReplaceValue(CFMutableSetRef set, const void *value);
CF_EXPORT void CFSetSetValue(CFMutableSetRef set, const void *value);
CF_EXPORT void CFSetRemoveValue(CFMutableSetRef set, const void *value);
CF_EXPORT void CFSetRemoveAllValues(CFMutableSetRef set);

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
