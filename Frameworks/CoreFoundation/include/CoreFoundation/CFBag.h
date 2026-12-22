#pragma once
#include <os/availability.h>

#define __COREFOUNDATION_CFBAG__ 1

#include <CoreFoundation/CFBase.h>

typedef const void *(*CFBagRetainCallBack)(CFAllocatorRef, const void *);
typedef void (*CFBagReleaseCallBack)(CFAllocatorRef, const void *);
typedef CFStringRef (*CFBagCopyDescriptionCallBack)(const void *);
typedef Boolean (*CFBagEqualCallBack)(const void *, const void *);
typedef CFHashCode (*CFBagHashCallBack)(const void *);

typedef struct {
    CFIndex version;
    CFBagRetainCallBack retain;
    CFBagReleaseCallBack release;
    CFBagCopyDescriptionCallBack copyDescription;
    CFBagEqualCallBack equal;
    CFBagHashCallBack hash;
} CFBagCallBacks;

#ifdef __cplusplus
extern "C" {
#endif

extern const CFBagCallBacks kCFTypeBagCallBacks;
extern const CFBagCallBacks kCFCopyStringBagCallBacks;
typedef void (*CFBagApplierFunction)(const void *, void *);
struct __attribute__((objc_bridge(id))) __CFBag;
typedef const struct __CFBag *CFBagRef;
struct __attribute__((objc_bridge_mutable(id))) __CFBag;
typedef struct __CFBag *CFMutableBagRef;
extern CFTypeID CFBagGetTypeID(void);
extern CFBagRef CFBagCreate(CFAllocatorRef allocator, const void **values, CFIndex numValues, const CFBagCallBacks *callBacks);
extern CFBagRef CFBagCreateCopy(CFAllocatorRef allocator, CFBagRef theBag);
extern CFMutableBagRef CFBagCreateMutable(CFAllocatorRef allocator, CFIndex capacity, const CFBagCallBacks *callBacks);
extern CFMutableBagRef CFBagCreateMutableCopy(CFAllocatorRef allocator, CFIndex capacity, CFBagRef theBag);
extern CFIndex CFBagGetCount(CFBagRef theBag);
extern CFIndex CFBagGetCountOfValue(CFBagRef theBag, const void *value);
extern Boolean CFBagContainsValue(CFBagRef theBag, const void *value);
extern const void *CFBagGetValue(CFBagRef theBag, const void *value);
extern Boolean CFBagGetValueIfPresent(CFBagRef theBag, const void *candidate, const void **value);
extern void CFBagGetValues(CFBagRef theBag, const void **values);
extern void CFBagApplyFunction(CFBagRef theBag, __attribute__((noescape)) CFBagApplierFunction applier, void *context);
extern void CFBagAddValue(CFMutableBagRef theBag, const void *value);
extern void CFBagReplaceValue(CFMutableBagRef theBag, const void *value);
extern void CFBagSetValue(CFMutableBagRef theBag, const void *value);
extern void CFBagRemoveValue(CFMutableBagRef theBag, const void *value);
extern void CFBagRemoveAllValues(CFMutableBagRef theBag);

#ifdef __cplusplus
}
#endif
