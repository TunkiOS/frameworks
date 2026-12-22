#pragma once
#include <os/availability.h>

#define __COREFOUNDATION_CFDATA__ 1

#include <CoreFoundation/CFBase.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(NSData))) __CFData;
typedef const struct __CFData *CFDataRef;
struct __attribute__((objc_bridge_mutable(NSMutableData))) __CFData;
typedef struct __CFData *CFMutableDataRef;
extern CFTypeID CFDataGetTypeID(void);
extern CFDataRef CFDataCreate(CFAllocatorRef allocator, const UInt8 *bytes, CFIndex length);
extern CFDataRef CFDataCreateWithBytesNoCopy(CFAllocatorRef allocator, const UInt8 *bytes, CFIndex length, CFAllocatorRef bytesDeallocator);
extern CFDataRef CFDataCreateCopy(CFAllocatorRef allocator, CFDataRef theData);
extern CFMutableDataRef CFDataCreateMutable(CFAllocatorRef allocator, CFIndex capacity);
extern CFMutableDataRef CFDataCreateMutableCopy(CFAllocatorRef allocator, CFIndex capacity, CFDataRef theData);
extern CFIndex CFDataGetLength(CFDataRef theData);
extern const UInt8 *CFDataGetBytePtr(CFDataRef theData);
extern UInt8 *CFDataGetMutableBytePtr(CFMutableDataRef theData);
extern void CFDataGetBytes(CFDataRef theData, CFRange range, UInt8 *buffer);
extern void CFDataSetLength(CFMutableDataRef theData, CFIndex length);
extern void CFDataIncreaseLength(CFMutableDataRef theData, CFIndex extraLength);
extern void CFDataAppendBytes(CFMutableDataRef theData, const UInt8 *bytes, CFIndex length);
extern void CFDataReplaceBytes(CFMutableDataRef theData, CFRange range, const UInt8 *newBytes, CFIndex newLength);
extern void CFDataDeleteBytes(CFMutableDataRef theData, CFRange range);
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CFDataSearchFlags : CFOptionFlags;
typedef enum CFDataSearchFlags CFDataSearchFlags;

enum API_AVAILABLE(macos(10.6), ios(4.0), watchos(2.0), tvos(9.0)) CFDataSearchFlags : CFOptionFlags {
    kCFDataSearchBackwards = 1UL << 0,
    kCFDataSearchAnchored = 1UL << 1
};
#else
typedef CFOptionFlags CFDataSearchFlags;

enum API_AVAILABLE(macos(10.6), ios(4.0), watchos(2.0), tvos(9.0)) {
    kCFDataSearchBackwards = 1UL << 0,
    kCFDataSearchAnchored = 1UL << 1
};
#endif
extern CFRange CFDataFind(CFDataRef theData, CFDataRef dataToFind, CFRange searchRange, CFDataSearchFlags compareOptions) API_AVAILABLE(macos(10.6), ios(4.0), watchos(2.0), tvos(9.0));

#ifdef __cplusplus
}
#endif
