#pragma once
#include <os/availability.h>

#define __COREFOUNDATION_CFSET__ 1

#include <CoreFoundation/CFBase.h>

typedef const void *(*CFSetRetainCallBack)(CFAllocatorRef, const void *);
typedef void (*CFSetReleaseCallBack)(CFAllocatorRef, const void *);
typedef CFStringRef (*CFSetCopyDescriptionCallBack)(const void *);
typedef Boolean (*CFSetEqualCallBack)(const void *, const void *);
typedef CFHashCode (*CFSetHashCallBack)(const void *);

typedef struct {
    CFIndex version;
    CFSetRetainCallBack retain;
    CFSetReleaseCallBack release;
    CFSetCopyDescriptionCallBack copyDescription;
    CFSetEqualCallBack equal;
    CFSetHashCallBack hash;
} CFSetCallBacks;

#ifdef __cplusplus
extern "C" {
#endif

extern const CFSetCallBacks kCFTypeSetCallBacks;
extern const CFSetCallBacks kCFCopyStringSetCallBacks;
typedef void (*CFSetApplierFunction)(const void *, void *);
struct __attribute__((objc_bridge(NSSet))) __CFSet;
typedef const struct __CFSet *CFSetRef;
struct __attribute__((objc_bridge_mutable(NSMutableSet))) __CFSet;
typedef struct __CFSet *CFMutableSetRef;
extern CFTypeID CFSetGetTypeID(void);
extern CFSetRef CFSetCreate(CFAllocatorRef allocator, const void **values, CFIndex numValues, const CFSetCallBacks *callBacks);
extern CFSetRef CFSetCreateCopy(CFAllocatorRef allocator, CFSetRef theSet);
extern CFMutableSetRef CFSetCreateMutable(CFAllocatorRef allocator, CFIndex capacity, const CFSetCallBacks *callBacks);
extern CFMutableSetRef CFSetCreateMutableCopy(CFAllocatorRef allocator, CFIndex capacity, CFSetRef theSet);
extern CFIndex CFSetGetCount(CFSetRef theSet);
extern CFIndex CFSetGetCountOfValue(CFSetRef theSet, const void *value);
extern Boolean CFSetContainsValue(CFSetRef theSet, const void *value);
extern const void *CFSetGetValue(CFSetRef theSet, const void *value);
extern Boolean CFSetGetValueIfPresent(CFSetRef theSet, const void *candidate, const void **value);
extern void CFSetGetValues(CFSetRef theSet, const void **values);
extern void CFSetApplyFunction(CFSetRef theSet, __attribute__((noescape)) CFSetApplierFunction applier, void *context);
extern void CFSetAddValue(CFMutableSetRef theSet, const void *value);
extern void CFSetReplaceValue(CFMutableSetRef theSet, const void *value);
extern void CFSetSetValue(CFMutableSetRef theSet, const void *value);
extern void CFSetRemoveValue(CFMutableSetRef theSet, const void *value);
extern void CFSetRemoveAllValues(CFMutableSetRef theSet);

#ifdef __cplusplus
}
#endif
