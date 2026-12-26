/* What the rest of Core Foundation is built on: linkage and ownership
 * attributes, the basic types, and the functions that take any object. See
 * "Base Utilities", "CFType" and "CFAllocator" in Apple's Core Foundation
 * documentation. */
#ifndef _SYSROOT_CF_BASE_H
#define _SYSROOT_CF_BASE_H

#include <CoreFoundation/CFAvailability.h>
#include <MacTypes.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

/* Linkage. In C++, what CF_EXPORT declares has C's only between the other
 * two. */
#ifdef __cplusplus
#define CF_EXTERN_C_BEGIN extern "C" {
#define CF_EXTERN_C_END }
#else
#define CF_EXTERN_C_BEGIN
#define CF_EXTERN_C_END
#endif
#define CF_EXPORT extern
#define CF_INLINE static __inline__ __attribute__((__always_inline__))

/* Who owns an object that a function returns or takes. The analyzer, ARC and
 * Swift read these; without one, a function's name decides ("Create" and
 * "Copy" give the caller a reference). */
#define CF_RETURNS_RETAINED __attribute__((__cf_returns_retained__))
#define CF_RETURNS_NOT_RETAINED __attribute__((__cf_returns_not_retained__))
#define CF_CONSUMED __attribute__((__cf_consumed__))
#define CF_RELEASES_ARGUMENT CF_CONSUMED
/* Between these, functions follow the naming rule, so Swift and ARC manage
 * what they return. */
#define CF_IMPLICIT_BRIDGING_ENABLED _Pragma("clang arc_cf_code_audited begin")
#define CF_IMPLICIT_BRIDGING_DISABLED _Pragma("clang arc_cf_code_audited end")

/* Pointers: never null unless marked, blocks not kept after the call. */
#define CF_ASSUME_NONNULL_BEGIN _Pragma("clang assume_nonnull begin")
#define CF_ASSUME_NONNULL_END _Pragma("clang assume_nonnull end")
#define CF_NOESCAPE __attribute__((__noescape__))

/* Functions: a format string and its arguments, a result to be used. */
#define CF_FORMAT_FUNCTION(format, first) __attribute__((__format__(CFString, format, first)))
#define CF_FORMAT_ARGUMENT(format) __attribute__((__format_arg__(format)))
#define CF_WARN_UNUSED_RESULT __attribute__((__warn_unused_result__))

/* The Objective-C class whose instances a structure's pointers may be used
 * as ("toll-free bridging"), and one reached through a method. */
#define CF_BRIDGED_TYPE(class) __attribute__((__objc_bridge__(class)))
#define CF_BRIDGED_MUTABLE_TYPE(class) __attribute__((__objc_bridge_mutable__(class)))
#define CF_RELATED_TYPE(class, constructor, getter) \
    __attribute__((__objc_bridge_related__(class, constructor, getter)))

#ifdef __OBJC__
@class NSString, NSAttributedString, NSCharacterSet, NSNull, NSNumber, NSData;
@class NSArray, NSDictionary, NSSet, NSError, NSURL;
@class NSDate, NSLocale, NSTimeZone;
#endif

#ifndef TRUE
#define TRUE 1
#endif
#ifndef FALSE
#define FALSE 0
#endif

CF_EXTERN_C_BEGIN

/* Numbers: a type's identifier, options, a hash, and a count or position. */
typedef unsigned long CFTypeID;
typedef unsigned long CFOptionFlags;
typedef unsigned long CFHashCode;
typedef signed long CFIndex;

/* Any object. */
typedef const void *CFTypeRef CF_BRIDGED_TYPE(id);

/* Strings, declared here because every type can describe itself with one. */
struct CF_BRIDGED_TYPE(NSString) CF_BRIDGED_MUTABLE_TYPE(NSMutableString) __CFString;
typedef const struct __CFString *CFStringRef;
typedef struct __CFString *CFMutableStringRef;

/* What a property list may hold: a string, number, date, data, Boolean,
 * array or dictionary. */
typedef CFTypeRef CFPropertyListRef;

/* The result of comparing two values, and a function that compares them. */
typedef CF_ENUM(CFIndex, CFComparisonResult) {
    kCFCompareLessThan = -1L,
    kCFCompareEqualTo = 0,
    kCFCompareGreaterThan = 1
};
typedef CFComparisonResult (*CFComparatorFunction)(const void *left, const void *right, void *context);

/* The position a search gives when there is none. */
static const CFIndex kCFNotFound = -1;

/* So many items from a position on. */
typedef struct {
    CFIndex location;
    CFIndex length;
} CFRange;

CF_INLINE CFRange CFRangeMake(CFIndex location, CFIndex length) {
    CFRange range = {location, length};
    return range;
}

/* The one null object, for collections, which cannot hold NULL. */
struct CF_BRIDGED_TYPE(NSNull) __CFNull;
typedef const struct __CFNull *CFNullRef;
CF_EXPORT const CFNullRef kCFNull;
CF_EXPORT CFTypeID CFNullGetTypeID(void);

/*
 * Allocators: where objects get their memory. NULL and kCFAllocatorDefault
 * are the thread's default one; kCFAllocatorNull allocates nothing, and as
 * the deallocator of a buffer it leaves the buffer alone.
 */
struct CF_BRIDGED_TYPE(id) __CFAllocator;
typedef const struct __CFAllocator *CFAllocatorRef;
CF_EXPORT const CFAllocatorRef kCFAllocatorDefault;
CF_EXPORT const CFAllocatorRef kCFAllocatorSystemDefault;
CF_EXPORT const CFAllocatorRef kCFAllocatorMalloc;
CF_EXPORT const CFAllocatorRef kCFAllocatorMallocZone;
CF_EXPORT const CFAllocatorRef kCFAllocatorNull;
CF_EXPORT const CFAllocatorRef kCFAllocatorUseContext;

/* An allocator of one's own: a value of its maker's and what to call. */
typedef const void *(*CFAllocatorRetainCallBack)(const void *info);
typedef void (*CFAllocatorReleaseCallBack)(const void *info);
typedef CFStringRef (*CFAllocatorCopyDescriptionCallBack)(const void *info);
typedef void *(*CFAllocatorAllocateCallBack)(CFIndex size, CFOptionFlags hint, void *info);
typedef void *(*CFAllocatorReallocateCallBack)(void *block, CFIndex size, CFOptionFlags hint, void *info);
typedef void (*CFAllocatorDeallocateCallBack)(void *block, void *info);
typedef CFIndex (*CFAllocatorPreferredSizeCallBack)(CFIndex size, CFOptionFlags hint, void *info);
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

CF_EXPORT CFTypeID CFAllocatorGetTypeID(void);
CF_EXPORT CFAllocatorRef CFAllocatorCreate(CFAllocatorRef allocator, CFAllocatorContext *context);
CF_EXPORT CFAllocatorRef CFAllocatorGetDefault(void);
CF_EXPORT void CFAllocatorSetDefault(CFAllocatorRef allocator);
CF_EXPORT void CFAllocatorGetContext(CFAllocatorRef allocator, CFAllocatorContext *context);
CF_EXPORT void *CFAllocatorAllocate(CFAllocatorRef allocator, CFIndex size, CFOptionFlags hint);
CF_EXPORT void *CFAllocatorReallocate(CFAllocatorRef allocator, void *block, CFIndex size, CFOptionFlags hint);
CF_EXPORT void CFAllocatorDeallocate(CFAllocatorRef allocator, void *block);
CF_EXPORT CFIndex CFAllocatorGetPreferredSizeForSize(CFAllocatorRef allocator, CFIndex size, CFOptionFlags hint);

CF_IMPLICIT_BRIDGING_ENABLED

/* References. CFAutorelease gives one up when the pool drains. */
CF_EXPORT CFTypeRef CFRetain(CFTypeRef object);
CF_EXPORT void CFRelease(CFTypeRef object);
CF_EXPORT CFTypeRef CFAutorelease(CFTypeRef CF_CONSUMED object);
CF_EXPORT CFIndex CFGetRetainCount(CFTypeRef object);

/* What every object answers. */
CF_EXPORT Boolean CFEqual(CFTypeRef left, CFTypeRef right);
CF_EXPORT CFHashCode CFHash(CFTypeRef object);
CF_EXPORT CFTypeID CFGetTypeID(CFTypeRef object);
CF_EXPORT CFAllocatorRef CFGetAllocator(CFTypeRef object);
CF_EXPORT CFStringRef CFCopyDescription(CFTypeRef object);
CF_EXPORT CFStringRef CFCopyTypeIDDescription(CFTypeID type);

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
