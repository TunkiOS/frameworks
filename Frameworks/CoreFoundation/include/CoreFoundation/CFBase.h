#pragma once
#include <os/availability.h>

#define __COREFOUNDATION_CFBASE__ 1

#include <stddef.h>
#include <TargetConditionals.h>
#include <CoreFoundation/CFAvailability.h>
#include <stdint.h>
#include <stdbool.h>
#include <Block.h>
#include <MacTypes.h>

typedef unsigned long long CFAllocatorTypeID;

#include <malloc/_malloc.h>

#define CF_HAS_TYPED_ALLOCATOR 0

#ifdef __cplusplus
extern "C" {
#endif

struct _malloc_zone_t;

#define TRUE 1
#define FALSE 0
#ifdef __OBJC__

@class NSArray;
@class NSAttributedString;
@class NSString;
@class NSNull;
@class NSCharacterSet;
@class NSData;
@class NSDate;
@class NSTimeZone;
@class NSDictionary;
@class NSError;
@class NSLocale;
@class NSNumber;
@class NSSet;
@class NSURL;
#endif
extern const double kCFCoreFoundationVersionNumber;

#define kCFCoreFoundationVersionNumber10_0 196.40
#define kCFCoreFoundationVersionNumber10_0_3 196.50
#define kCFCoreFoundationVersionNumber10_1 226.00
#define kCFCoreFoundationVersionNumber10_1_1 226.00
#define kCFCoreFoundationVersionNumber10_1_2 227.20
#define kCFCoreFoundationVersionNumber10_1_3 227.20
#define kCFCoreFoundationVersionNumber10_1_4 227.30
#define kCFCoreFoundationVersionNumber10_2 263.00
#define kCFCoreFoundationVersionNumber10_2_1 263.10
#define kCFCoreFoundationVersionNumber10_2_2 263.10
#define kCFCoreFoundationVersionNumber10_2_3 263.30
#define kCFCoreFoundationVersionNumber10_2_4 263.30
#define kCFCoreFoundationVersionNumber10_2_5 263.50
#define kCFCoreFoundationVersionNumber10_2_6 263.50
#define kCFCoreFoundationVersionNumber10_2_7 263.50
#define kCFCoreFoundationVersionNumber10_2_8 263.50
#define kCFCoreFoundationVersionNumber10_3 299.00
#define kCFCoreFoundationVersionNumber10_3_1 299.00
#define kCFCoreFoundationVersionNumber10_3_2 299.00
#define kCFCoreFoundationVersionNumber10_3_3 299.30
#define kCFCoreFoundationVersionNumber10_3_4 299.31
#define kCFCoreFoundationVersionNumber10_3_5 299.31
#define kCFCoreFoundationVersionNumber10_3_6 299.32
#define kCFCoreFoundationVersionNumber10_3_7 299.33
#define kCFCoreFoundationVersionNumber10_3_8 299.33
#define kCFCoreFoundationVersionNumber10_3_9 299.35
#define kCFCoreFoundationVersionNumber10_4 368.00
#define kCFCoreFoundationVersionNumber10_4_1 368.10
#define kCFCoreFoundationVersionNumber10_4_2 368.11
#define kCFCoreFoundationVersionNumber10_4_3 368.18
#define kCFCoreFoundationVersionNumber10_4_4_Intel 368.26
#define kCFCoreFoundationVersionNumber10_4_4_PowerPC 368.25
#define kCFCoreFoundationVersionNumber10_4_5_Intel 368.26
#define kCFCoreFoundationVersionNumber10_4_5_PowerPC 368.25
#define kCFCoreFoundationVersionNumber10_4_6_Intel 368.26
#define kCFCoreFoundationVersionNumber10_4_6_PowerPC 368.25
#define kCFCoreFoundationVersionNumber10_4_7 368.27
#define kCFCoreFoundationVersionNumber10_4_8 368.27
#define kCFCoreFoundationVersionNumber10_4_9 368.28
#define kCFCoreFoundationVersionNumber10_4_10 368.28
#define kCFCoreFoundationVersionNumber10_4_11 368.31
#define kCFCoreFoundationVersionNumber10_5 476.00
#define kCFCoreFoundationVersionNumber10_5_1 476.00
#define kCFCoreFoundationVersionNumber10_5_2 476.10
#define kCFCoreFoundationVersionNumber10_5_3 476.13
#define kCFCoreFoundationVersionNumber10_5_4 476.14
#define kCFCoreFoundationVersionNumber10_5_5 476.15
#define kCFCoreFoundationVersionNumber10_5_6 476.17
#define kCFCoreFoundationVersionNumber10_5_7 476.18
#define kCFCoreFoundationVersionNumber10_5_8 476.19
#define kCFCoreFoundationVersionNumber10_6 550.00
#define kCFCoreFoundationVersionNumber10_6_1 550.00
#define kCFCoreFoundationVersionNumber10_6_2 550.13
#define kCFCoreFoundationVersionNumber10_6_3 550.19
#define kCFCoreFoundationVersionNumber10_6_4 550.29
#define kCFCoreFoundationVersionNumber10_6_5 550.42
#define kCFCoreFoundationVersionNumber10_6_6 550.42
#define kCFCoreFoundationVersionNumber10_6_7 550.42
#define kCFCoreFoundationVersionNumber10_6_8 550.43
#define kCFCoreFoundationVersionNumber10_7 635.00
#define kCFCoreFoundationVersionNumber10_7_1 635.00
#define kCFCoreFoundationVersionNumber10_7_2 635.15
#define kCFCoreFoundationVersionNumber10_7_3 635.19
#define kCFCoreFoundationVersionNumber10_7_4 635.21
#define kCFCoreFoundationVersionNumber10_7_5 635.21
#define kCFCoreFoundationVersionNumber10_8 744.00
#define kCFCoreFoundationVersionNumber10_8_1 744.00
#define kCFCoreFoundationVersionNumber10_8_2 744.12
#define kCFCoreFoundationVersionNumber10_8_3 744.18
#define kCFCoreFoundationVersionNumber10_8_4 744.19
#define kCFCoreFoundationVersionNumber10_9 855.11
#define kCFCoreFoundationVersionNumber10_9_1 855.11
#define kCFCoreFoundationVersionNumber10_9_2 855.14
#define kCFCoreFoundationVersionNumber10_10 1151.16
#define kCFCoreFoundationVersionNumber10_10_1 1151.16
#define kCFCoreFoundationVersionNumber10_10_2 1152
#define kCFCoreFoundationVersionNumber10_10_3 1153.18
#define kCFCoreFoundationVersionNumber10_10_4 1153.18
#define kCFCoreFoundationVersionNumber10_10_5 1153.18
#define kCFCoreFoundationVersionNumber10_10_Max 1199
#define kCFCoreFoundationVersionNumber10_11 1253
#define kCFCoreFoundationVersionNumber10_11_1 1255.1
#define kCFCoreFoundationVersionNumber10_11_2 1256.14
#define kCFCoreFoundationVersionNumber10_11_3 1256.14
#define kCFCoreFoundationVersionNumber10_11_4 1258.1
#define kCFCoreFoundationVersionNumber10_11_Max 1299

typedef unsigned long CFTypeID;
typedef unsigned long CFOptionFlags;
typedef unsigned long CFHashCode;
typedef long CFIndex;
typedef const void *CFTypeRef __attribute__((objc_bridge(id)));
struct __attribute__((objc_bridge(NSString))) __CFString;
typedef const struct __CFString *CFStringRef;
struct __attribute__((objc_bridge_mutable(NSMutableString))) __CFString;
typedef struct __CFString *CFMutableStringRef;
typedef CFTypeRef CFPropertyListRef __attribute__((objc_bridge(id)));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CFComparisonResult : CFIndex;
typedef enum CFComparisonResult CFComparisonResult;

enum CFComparisonResult : CFIndex {
    kCFCompareLessThan = -1L,
    kCFCompareEqualTo = 0,
    kCFCompareGreaterThan = 1
};
#else
typedef CFIndex CFComparisonResult;

enum {
    kCFCompareLessThan = -1L,
    kCFCompareEqualTo = 0,
    kCFCompareGreaterThan = 1
};
#endif
typedef CFComparisonResult (*CFComparatorFunction)(const void *, const void *, void *);
static const CFIndex kCFNotFound = -1;

typedef struct {
    CFIndex location;
    CFIndex length;
} CFRange;
extern CFRange __CFRangeMake(CFIndex loc, CFIndex len);
struct __attribute__((objc_bridge(NSNull))) __CFNull;
typedef const struct __CFNull *CFNullRef;
extern CFTypeID CFNullGetTypeID(void);
extern const CFNullRef kCFNull;
struct __attribute__((objc_bridge(id))) __CFAllocator;
typedef const struct __CFAllocator *CFAllocatorRef;
extern const CFAllocatorRef kCFAllocatorDefault;
extern const CFAllocatorRef kCFAllocatorSystemDefault;
extern const CFAllocatorRef kCFAllocatorMalloc;
extern const CFAllocatorRef kCFAllocatorMallocZone;
extern const CFAllocatorRef kCFAllocatorNull;
extern const CFAllocatorRef kCFAllocatorUseContext;
typedef const void *(*CFAllocatorRetainCallBack)(const void *);
typedef void (*CFAllocatorReleaseCallBack)(const void *);
typedef CFStringRef (*CFAllocatorCopyDescriptionCallBack)(const void *);
typedef void *(*CFAllocatorAllocateCallBack)(CFIndex, CFOptionFlags, void *);
typedef void *(*CFAllocatorReallocateCallBack)(void *, CFIndex, CFOptionFlags, void *);
typedef void (*CFAllocatorDeallocateCallBack)(void *, void *);
typedef CFIndex (*CFAllocatorPreferredSizeCallBack)(CFIndex, CFOptionFlags, void *);

typedef struct {
    CFIndex version;
    void *info;
    CFAllocatorRetainCallBack retain;
    CFAllocatorReleaseCallBack release;
    CFAllocatorCopyDescriptionCallBack copyDescription;
    CFAllocatorAllocateCallBack allocate;
    CFAllocatorReallocateCallBack reallocate;
    CFAllocatorDeallocateCallBack deallocate;
    CFAllocatorPreferredSizeCallBack preferredSize;
} CFAllocatorContext;
extern CFTypeID CFAllocatorGetTypeID(void);
extern void CFAllocatorSetDefault(CFAllocatorRef allocator);
extern CFAllocatorRef CFAllocatorGetDefault(void);
extern CFAllocatorRef CFAllocatorCreate(CFAllocatorRef allocator, CFAllocatorContext *context);
extern CFAllocatorRef CFAllocatorCreateWithZone(CFAllocatorRef allocator, struct _malloc_zone_t *zone) API_UNAVAILABLE(macos, ios, watchos, tvos, visionos);
extern void *CFAllocatorAllocateTyped(CFAllocatorRef allocator, CFIndex size, CFAllocatorTypeID descriptor, CFOptionFlags hint) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0));
extern void *CFAllocatorReallocateTyped(CFAllocatorRef allocator, void *ptr, CFIndex newsize, CFAllocatorTypeID descriptor, CFOptionFlags hint) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0));
extern void *CFAllocatorAllocateBytes(CFAllocatorRef allocator, CFIndex size, CFOptionFlags hint) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0));
extern void *CFAllocatorReallocateBytes(CFAllocatorRef allocator, void *ptr, CFIndex newsize, CFOptionFlags hint) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0));
extern void *CFAllocatorAllocate(CFAllocatorRef allocator, CFIndex size, CFOptionFlags hint);
extern void *CFAllocatorReallocate(CFAllocatorRef allocator, void *ptr, CFIndex newsize, CFOptionFlags hint);
extern void CFAllocatorDeallocate(CFAllocatorRef allocator, void *ptr);
extern CFIndex CFAllocatorGetPreferredSizeForSize(CFAllocatorRef allocator, CFIndex size, CFOptionFlags hint);
extern void CFAllocatorGetContext(CFAllocatorRef allocator, CFAllocatorContext *context);
extern CFTypeID CFGetTypeID(CFTypeRef cf);
extern CFStringRef CFCopyTypeIDDescription(CFTypeID type_id);
extern CFTypeRef CFRetain(CFTypeRef cf);
extern void CFRelease(CFTypeRef cf);
extern CFTypeRef CFAutorelease(__attribute__((cf_consumed)) CFTypeRef arg) API_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));
extern CFIndex CFGetRetainCount(CFTypeRef cf);
extern Boolean CFEqual(CFTypeRef cf1, CFTypeRef cf2);
extern CFHashCode CFHash(CFTypeRef cf);
extern CFStringRef CFCopyDescription(CFTypeRef cf);
extern CFAllocatorRef CFGetAllocator(CFTypeRef cf);
#ifdef __OBJC__
extern CFTypeRef CFMakeCollectable(CFTypeRef cf) __attribute__((unavailable));
#else
extern CFTypeRef CFMakeCollectable(CFTypeRef cf);
#endif

#ifdef __cplusplus
}
#endif

#include <ptrauth.h>

#define ISA_PTRAUTH_DISCRIMINATOR 0x6AE1
