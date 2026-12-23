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
    /// All went well.
    kCMBlockBufferNoErr = 0,
    /// The error: structure allocation failed.
    kCMBlockBufferStructureAllocationFailedErr = -12700,
    /// The error: block allocation failed.
    kCMBlockBufferBlockAllocationFailedErr = -12701,
    /// The error: bad custom block source.
    kCMBlockBufferBadCustomBlockSourceErr = -12702,
    /// The error: bad offset parameter.
    kCMBlockBufferBadOffsetParameterErr = -12703,
    /// The error: bad length parameter.
    kCMBlockBufferBadLengthParameterErr = -12704,
    /// The error: bad pointer parameter.
    kCMBlockBufferBadPointerParameterErr = -12705,
    /// The error: empty b buf.
    kCMBlockBufferEmptyBBufErr = -12706,
    /// The error: unallocated block.
    kCMBlockBufferUnallocatedBlockErr = -12707,
    /// The error: insufficient space.
    kCMBlockBufferInsufficientSpaceErr = -12708
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// All went well.
    kCMBlockBufferNoErr = 0,
    /// The error: structure allocation failed.
    kCMBlockBufferStructureAllocationFailedErr = -12700,
    /// The error: block allocation failed.
    kCMBlockBufferBlockAllocationFailedErr = -12701,
    /// The error: bad custom block source.
    kCMBlockBufferBadCustomBlockSourceErr = -12702,
    /// The error: bad offset parameter.
    kCMBlockBufferBadOffsetParameterErr = -12703,
    /// The error: bad length parameter.
    kCMBlockBufferBadLengthParameterErr = -12704,
    /// The error: bad pointer parameter.
    kCMBlockBufferBadPointerParameterErr = -12705,
    /// The error: empty b buf.
    kCMBlockBufferEmptyBBufErr = -12706,
    /// The error: unallocated block.
    kCMBlockBufferUnallocatedBlockErr = -12707,
    /// The error: insufficient space.
    kCMBlockBufferInsufficientSpaceErr = -12708
};
#endif
/// Options for making a block buffer.
typedef uint32_t CMBlockBufferFlags API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMBlockBufferFlags {
    /// Memory is allocated at once.
    kCMBlockBufferAssureMemoryNowFlag = (1L << 0),
    /// The bytes are copied even if they could be shared.
    kCMBlockBufferAlwaysCopyDataFlag = (1L << 1),
    /// A reference to a reference is kept as it is.
    kCMBlockBufferDontOptimizeDepthFlag = (1L << 2),
    /// A reference to an empty buffer is allowed.
    kCMBlockBufferPermitEmptyReferenceFlag = (1L << 3)
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// Memory is allocated at once.
    kCMBlockBufferAssureMemoryNowFlag = (1L << 0),
    /// The bytes are copied even if they could be shared.
    kCMBlockBufferAlwaysCopyDataFlag = (1L << 1),
    /// A reference to a reference is kept as it is.
    kCMBlockBufferDontOptimizeDepthFlag = (1L << 2),
    /// A reference to an empty buffer is allowed.
    kCMBlockBufferPermitEmptyReferenceFlag = (1L << 3)
};
#endif
struct __attribute__((objc_bridge(id))) OpaqueCMBlockBuffer;
/// Bytes that can be spread over several pieces of memory.
typedef struct OpaqueCMBlockBuffer *CMBlockBufferRef API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));

#pragma pack(push, 4)
/// A program's own functions that make and free the memory of a buffer.
typedef struct {
    uint32_t version;
    void * _Nullable (* _Nullable AllocateBlock)(void * _Nullable, size_t);
    void (* _Nullable FreeBlock)(void * _Nullable, void * _Nonnull, size_t);
    void * _Nullable refCon;
} CMBlockBufferCustomBlockSource API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#pragma pack(pop)
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : uint32_t {
    /// The version of the structure.
    kCMBlockBufferCustomBlockSourceVersion = 0
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// The version of the structure.
    kCMBlockBufferCustomBlockSourceVersion = 0
};
#endif
/// Makes a buffer without memory, to which some can be added.
extern OSStatus CMBlockBufferCreateEmpty(CFAllocatorRef _Nullable structureAllocator, uint32_t subBlockCapacity, CMBlockBufferFlags flags, __attribute__((cf_returns_retained)) CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a buffer of a part of some memory, which is allocated when it isn't given.
extern OSStatus CMBlockBufferCreateWithMemoryBlock(CFAllocatorRef _Nullable structureAllocator, void * _Nullable memoryBlock, size_t blockLength, CFAllocatorRef _Nullable blockAllocator, const CMBlockBufferCustomBlockSource * _Nullable customBlockSource, size_t offsetToData, size_t dataLength, CMBlockBufferFlags flags, __attribute__((cf_returns_retained)) CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a buffer that shares a part of another.
extern OSStatus CMBlockBufferCreateWithBufferReference(CFAllocatorRef _Nullable structureAllocator, CMBlockBufferRef _Nonnull bufferReference, size_t offsetToData, size_t dataLength, CMBlockBufferFlags flags, __attribute__((cf_returns_retained)) CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a buffer in one piece of a part of another, which copies only if it has to.
extern OSStatus CMBlockBufferCreateContiguous(CFAllocatorRef _Nullable structureAllocator, CMBlockBufferRef _Nonnull sourceBuffer, CFAllocatorRef _Nullable blockAllocator, const CMBlockBufferCustomBlockSource * _Nullable customBlockSource, size_t offsetToData, size_t dataLength, CMBlockBufferFlags flags, __attribute__((cf_returns_retained)) CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The Core Foundation type of block buffers.
extern CFTypeID CMBlockBufferGetTypeID(void) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Adds a part of some memory at the end.
extern OSStatus CMBlockBufferAppendMemoryBlock(CMBlockBufferRef _Nonnull theBuffer, void * _Nullable memoryBlock, size_t blockLength, CFAllocatorRef _Nullable blockAllocator, const CMBlockBufferCustomBlockSource * _Nullable customBlockSource, size_t offsetToData, size_t dataLength, CMBlockBufferFlags flags) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Adds a part of another buffer at the end.
extern OSStatus CMBlockBufferAppendBufferReference(CMBlockBufferRef _Nonnull theBuffer, CMBlockBufferRef _Nonnull targetBBuf, size_t offsetToData, size_t dataLength, CMBlockBufferFlags flags) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Allocates all memory that was put off.
extern OSStatus CMBlockBufferAssureBlockMemory(CMBlockBufferRef _Nonnull theBuffer) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Gives a pointer to some bytes, which are copied to memory of the caller's if they are in several pieces.
extern OSStatus CMBlockBufferAccessDataBytes(CMBlockBufferRef _Nonnull theBuffer, size_t offset, size_t length, void * _Nonnull temporaryBlock, char * _Nullable * _Nonnull returnedPointerOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Copies bytes out of a buffer.
extern OSStatus CMBlockBufferCopyDataBytes(CMBlockBufferRef _Nonnull theSourceBuffer, size_t offsetToData, size_t dataLength, void * _Nonnull destination) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Copies bytes into a buffer.
extern OSStatus CMBlockBufferReplaceDataBytes(const void * _Nonnull sourceBytes, CMBlockBufferRef _Nonnull destinationBuffer, size_t offsetIntoDestination, size_t dataLength) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Sets every byte of a range to one value.
extern OSStatus CMBlockBufferFillDataBytes(char fillByte, CMBlockBufferRef _Nonnull destinationBuffer, size_t offsetIntoDestination, size_t dataLength) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Gives a pointer to the bytes at an offset, and how many follow in one piece.
extern OSStatus CMBlockBufferGetDataPointer(CMBlockBufferRef _Nonnull theBuffer, size_t offset, size_t * _Nullable lengthAtOffsetOut, size_t * _Nullable totalLengthOut, char * _Nullable * _Nullable dataPointerOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// How many bytes a buffer has.
extern size_t CMBlockBufferGetDataLength(CMBlockBufferRef _Nonnull theBuffer) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Whether a range is in one piece.
extern Boolean CMBlockBufferIsRangeContiguous(CMBlockBufferRef _Nonnull theBuffer, size_t offset, size_t length) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Whether a buffer has no memory at all.
extern Boolean CMBlockBufferIsEmpty(CMBlockBufferRef _Nonnull theBuffer) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));

#ifdef __cplusplus
}
#endif
