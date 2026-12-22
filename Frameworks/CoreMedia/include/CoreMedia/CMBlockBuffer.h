#pragma once
#include <os/availability.h>
#include <CoreMedia/CMBase.h>
#include <CoreMedia/CMAttachment.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : OSStatus {
    kCMBlockBufferNoErr = 0,
    kCMBlockBufferStructureAllocationFailedErr = -12700,
    kCMBlockBufferBlockAllocationFailedErr = -12701,
    kCMBlockBufferBadCustomBlockSourceErr = -12702,
    kCMBlockBufferBadOffsetParameterErr = -12703,
    kCMBlockBufferBadLengthParameterErr = -12704,
    kCMBlockBufferBadPointerParameterErr = -12705,
    kCMBlockBufferEmptyBBufErr = -12706,
    kCMBlockBufferUnallocatedBlockErr = -12707,
    kCMBlockBufferInsufficientSpaceErr = -12708
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMBlockBufferNoErr = 0,
    kCMBlockBufferStructureAllocationFailedErr = -12700,
    kCMBlockBufferBlockAllocationFailedErr = -12701,
    kCMBlockBufferBadCustomBlockSourceErr = -12702,
    kCMBlockBufferBadOffsetParameterErr = -12703,
    kCMBlockBufferBadLengthParameterErr = -12704,
    kCMBlockBufferBadPointerParameterErr = -12705,
    kCMBlockBufferEmptyBBufErr = -12706,
    kCMBlockBufferUnallocatedBlockErr = -12707,
    kCMBlockBufferInsufficientSpaceErr = -12708
};
#endif
typedef uint32_t CMBlockBufferFlags API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMBlockBufferFlags {
    kCMBlockBufferAssureMemoryNowFlag = (1L << 0),
    kCMBlockBufferAlwaysCopyDataFlag = (1L << 1),
    kCMBlockBufferDontOptimizeDepthFlag = (1L << 2),
    kCMBlockBufferPermitEmptyReferenceFlag = (1L << 3)
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMBlockBufferAssureMemoryNowFlag = (1L << 0),
    kCMBlockBufferAlwaysCopyDataFlag = (1L << 1),
    kCMBlockBufferDontOptimizeDepthFlag = (1L << 2),
    kCMBlockBufferPermitEmptyReferenceFlag = (1L << 3)
};
#endif
struct __attribute__((objc_bridge(id))) OpaqueCMBlockBuffer;
typedef struct OpaqueCMBlockBuffer *CMBlockBufferRef API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));

#pragma pack(push, 4)
typedef struct {
    uint32_t version;
    void * _Nullable (* _Nullable AllocateBlock)(void * _Nullable, size_t);
    void (* _Nullable FreeBlock)(void * _Nullable, void * _Nonnull, size_t);
    void * _Nullable refCon;
} CMBlockBufferCustomBlockSource API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#pragma pack(pop)
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : uint32_t {
    kCMBlockBufferCustomBlockSourceVersion = 0
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMBlockBufferCustomBlockSourceVersion = 0
};
#endif
extern OSStatus CMBlockBufferCreateEmpty(CFAllocatorRef _Nullable structureAllocator, uint32_t subBlockCapacity, CMBlockBufferFlags flags, __attribute__((cf_returns_retained)) CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMBlockBufferCreateWithMemoryBlock(CFAllocatorRef _Nullable structureAllocator, void * _Nullable memoryBlock, size_t blockLength, CFAllocatorRef _Nullable blockAllocator, const CMBlockBufferCustomBlockSource * _Nullable customBlockSource, size_t offsetToData, size_t dataLength, CMBlockBufferFlags flags, __attribute__((cf_returns_retained)) CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMBlockBufferCreateWithBufferReference(CFAllocatorRef _Nullable structureAllocator, CMBlockBufferRef _Nonnull bufferReference, size_t offsetToData, size_t dataLength, CMBlockBufferFlags flags, __attribute__((cf_returns_retained)) CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMBlockBufferCreateContiguous(CFAllocatorRef _Nullable structureAllocator, CMBlockBufferRef _Nonnull sourceBuffer, CFAllocatorRef _Nullable blockAllocator, const CMBlockBufferCustomBlockSource * _Nullable customBlockSource, size_t offsetToData, size_t dataLength, CMBlockBufferFlags flags, __attribute__((cf_returns_retained)) CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CFTypeID CMBlockBufferGetTypeID(void) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMBlockBufferAppendMemoryBlock(CMBlockBufferRef _Nonnull theBuffer, void * _Nullable memoryBlock, size_t blockLength, CFAllocatorRef _Nullable blockAllocator, const CMBlockBufferCustomBlockSource * _Nullable customBlockSource, size_t offsetToData, size_t dataLength, CMBlockBufferFlags flags) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMBlockBufferAppendBufferReference(CMBlockBufferRef _Nonnull theBuffer, CMBlockBufferRef _Nonnull targetBBuf, size_t offsetToData, size_t dataLength, CMBlockBufferFlags flags) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMBlockBufferAssureBlockMemory(CMBlockBufferRef _Nonnull theBuffer) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMBlockBufferAccessDataBytes(CMBlockBufferRef _Nonnull theBuffer, size_t offset, size_t length, void * _Nonnull temporaryBlock, char * _Nullable * _Nonnull returnedPointerOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMBlockBufferCopyDataBytes(CMBlockBufferRef _Nonnull theSourceBuffer, size_t offsetToData, size_t dataLength, void * _Nonnull destination) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMBlockBufferReplaceDataBytes(const void * _Nonnull sourceBytes, CMBlockBufferRef _Nonnull destinationBuffer, size_t offsetIntoDestination, size_t dataLength) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMBlockBufferFillDataBytes(char fillByte, CMBlockBufferRef _Nonnull destinationBuffer, size_t offsetIntoDestination, size_t dataLength) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMBlockBufferGetDataPointer(CMBlockBufferRef _Nonnull theBuffer, size_t offset, size_t * _Nullable lengthAtOffsetOut, size_t * _Nullable totalLengthOut, char * _Nullable * _Nullable dataPointerOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern size_t CMBlockBufferGetDataLength(CMBlockBufferRef _Nonnull theBuffer) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern Boolean CMBlockBufferIsRangeContiguous(CMBlockBufferRef _Nonnull theBuffer, size_t offset, size_t length) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern Boolean CMBlockBufferIsEmpty(CMBlockBufferRef _Nonnull theBuffer) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));

#ifdef __cplusplus
}
#endif
