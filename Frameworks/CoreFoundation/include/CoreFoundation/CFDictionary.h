#pragma once
#include <os/availability.h>

#define __COREFOUNDATION_CFDICTIONARY__ 1

#include <CoreFoundation/CFBase.h>

typedef const void *(*CFDictionaryRetainCallBack)(CFAllocatorRef, const void *);
typedef void (*CFDictionaryReleaseCallBack)(CFAllocatorRef, const void *);
typedef CFStringRef (*CFDictionaryCopyDescriptionCallBack)(const void *);
typedef Boolean (*CFDictionaryEqualCallBack)(const void *, const void *);
typedef CFHashCode (*CFDictionaryHashCallBack)(const void *);

typedef struct {
    CFIndex version;
    CFDictionaryRetainCallBack retain;
    CFDictionaryReleaseCallBack release;
    CFDictionaryCopyDescriptionCallBack copyDescription;
    CFDictionaryEqualCallBack equal;
    CFDictionaryHashCallBack hash;
} CFDictionaryKeyCallBacks;

#ifdef __cplusplus
extern "C" {
#endif

extern const CFDictionaryKeyCallBacks kCFTypeDictionaryKeyCallBacks;
extern const CFDictionaryKeyCallBacks kCFCopyStringDictionaryKeyCallBacks;

typedef struct {
    CFIndex version;
    CFDictionaryRetainCallBack retain;
    CFDictionaryReleaseCallBack release;
    CFDictionaryCopyDescriptionCallBack copyDescription;
    CFDictionaryEqualCallBack equal;
} CFDictionaryValueCallBacks;
extern const CFDictionaryValueCallBacks kCFTypeDictionaryValueCallBacks;
typedef void (*CFDictionaryApplierFunction)(const void *, const void *, void *);
struct __attribute__((objc_bridge(NSDictionary))) __CFDictionary;
typedef const struct __CFDictionary *CFDictionaryRef;
struct __attribute__((objc_bridge_mutable(NSMutableDictionary))) __CFDictionary;
typedef struct __CFDictionary *CFMutableDictionaryRef;
extern CFTypeID CFDictionaryGetTypeID(void);
extern CFDictionaryRef CFDictionaryCreate(CFAllocatorRef allocator, const void **keys, const void **values, CFIndex numValues, const CFDictionaryKeyCallBacks *keyCallBacks, const CFDictionaryValueCallBacks *valueCallBacks);
extern CFDictionaryRef CFDictionaryCreateCopy(CFAllocatorRef allocator, CFDictionaryRef theDict);
extern CFMutableDictionaryRef CFDictionaryCreateMutable(CFAllocatorRef allocator, CFIndex capacity, const CFDictionaryKeyCallBacks *keyCallBacks, const CFDictionaryValueCallBacks *valueCallBacks);
extern CFMutableDictionaryRef CFDictionaryCreateMutableCopy(CFAllocatorRef allocator, CFIndex capacity, CFDictionaryRef theDict);
extern CFIndex CFDictionaryGetCount(CFDictionaryRef theDict);
extern CFIndex CFDictionaryGetCountOfKey(CFDictionaryRef theDict, const void *key);
extern CFIndex CFDictionaryGetCountOfValue(CFDictionaryRef theDict, const void *value);
extern Boolean CFDictionaryContainsKey(CFDictionaryRef theDict, const void *key);
extern Boolean CFDictionaryContainsValue(CFDictionaryRef theDict, const void *value);
extern const void *CFDictionaryGetValue(CFDictionaryRef theDict, const void *key);
extern Boolean CFDictionaryGetValueIfPresent(CFDictionaryRef theDict, const void *key, const void **value);
extern void CFDictionaryGetKeysAndValues(CFDictionaryRef theDict, const void **keys, const void **values);
extern void CFDictionaryApplyFunction(CFDictionaryRef theDict, __attribute__((noescape)) CFDictionaryApplierFunction applier, void *context);
extern void CFDictionaryAddValue(CFMutableDictionaryRef theDict, const void *key, const void *value);
extern void CFDictionarySetValue(CFMutableDictionaryRef theDict, const void *key, const void *value);
extern void CFDictionaryReplaceValue(CFMutableDictionaryRef theDict, const void *key, const void *value);
extern void CFDictionaryRemoveValue(CFMutableDictionaryRef theDict, const void *key);
extern void CFDictionaryRemoveAllValues(CFMutableDictionaryRef theDict);

#ifdef __cplusplus
}
#endif
