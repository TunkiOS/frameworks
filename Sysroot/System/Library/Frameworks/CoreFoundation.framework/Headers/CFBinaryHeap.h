/* Binary heaps: collections that give their least value first, as a queue by
 * priority does. See "CFBinaryHeap" in Apple's Core Foundation
 * documentation. */
#ifndef _SYSROOT_CF_BINARYHEAP_H
#define _SYSROOT_CF_BINARYHEAP_H

#include <CoreFoundation/CFBase.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

struct CF_BRIDGED_MUTABLE_TYPE(id) __CFBinaryHeap;
typedef struct __CFBinaryHeap *CFBinaryHeapRef;

/* How a heap keeps its values and which comes first, and what the
 * comparison gets beside the two values. */
typedef struct {
    CFIndex version;
    const void *(*retain)(CFAllocatorRef allocator, const void *value);
    void (*release)(CFAllocatorRef allocator, const void *value);
    CFStringRef (*copyDescription)(const void *value);
    CFComparisonResult (*compare)(const void *left, const void *right, void *context);
} CFBinaryHeapCallBacks;
CF_EXPORT const CFBinaryHeapCallBacks kCFStringBinaryHeapCallBacks;
typedef struct {
    CFIndex version;
    void *info;
    const void *(*retain)(const void *info);
    void (*release)(const void *info);
    CFStringRef (*copyDescription)(const void *info);
} CFBinaryHeapCompareContext;

typedef void (*CFBinaryHeapApplierFunction)(const void *value, void *context);

/* Making heaps. */
CF_EXPORT CFTypeID CFBinaryHeapGetTypeID(void);
CF_EXPORT CFBinaryHeapRef CFBinaryHeapCreate(CFAllocatorRef allocator, CFIndex capacity,
                                             const CFBinaryHeapCallBacks *callbacks,
                                             const CFBinaryHeapCompareContext *context);
CF_EXPORT CFBinaryHeapRef CFBinaryHeapCreateCopy(CFAllocatorRef allocator, CFIndex capacity, CFBinaryHeapRef heap);

/* Reading. The values come out sorted. */
CF_EXPORT CFIndex CFBinaryHeapGetCount(CFBinaryHeapRef heap);
CF_EXPORT CFIndex CFBinaryHeapGetCountOfValue(CFBinaryHeapRef heap, const void *value);
CF_EXPORT Boolean CFBinaryHeapContainsValue(CFBinaryHeapRef heap, const void *value);
CF_EXPORT const void *CFBinaryHeapGetMinimum(CFBinaryHeapRef heap);
CF_EXPORT Boolean CFBinaryHeapGetMinimumIfPresent(CFBinaryHeapRef heap, const void **value);
CF_EXPORT void CFBinaryHeapGetValues(CFBinaryHeapRef heap, const void **values);
CF_EXPORT void CFBinaryHeapApplyFunction(CFBinaryHeapRef heap, CFBinaryHeapApplierFunction CF_NOESCAPE function,
                                         void *context);

/* Changing. */
CF_EXPORT void CFBinaryHeapAddValue(CFBinaryHeapRef heap, const void *value);
CF_EXPORT void CFBinaryHeapRemoveMinimumValue(CFBinaryHeapRef heap);
CF_EXPORT void CFBinaryHeapRemoveAllValues(CFBinaryHeapRef heap);

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
