#pragma once
#include <os/availability.h>
#include <stdint.h>
#include <Metal/MTLDefines.h>
#include <Metal/MTLGPUAddress.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

/// For the newer commands: buffer range.
struct MTL4BufferRange {
    /// The buffer address.
    MTLGPUAddress bufferAddress;
    /// The length.
    uint64_t length;
};
typedef struct MTL4BufferRange MTL4BufferRange;
NS_INLINE MTL4BufferRange MTL4BufferRangeMake(MTLGPUAddress bufferAddress, uint64_t length) { return (MTL4BufferRange){.bufferAddress = bufferAddress, .length = length}; }
#else
/// A part of memory by its address.
int MTL4BufferRange;
#endif

#ifdef __cplusplus
}
#endif
