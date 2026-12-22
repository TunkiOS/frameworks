#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLTypes.h>
#import <Metal/MTLCommandEncoder.h>
#import <Metal/MTLTexture.h>
#import <Metal/MTLFence.h>
#import <Metal/MTLResourceStatePass.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLSparseTextureMappingMode : NSUInteger;
typedef enum MTLSparseTextureMappingMode MTLSparseTextureMappingMode;

/// Whether to give memory or take it.
enum API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0)) MTLSparseTextureMappingMode : NSUInteger {
    /// Map.
    MTLSparseTextureMappingModeMap = 0,
    /// Unmap.
    MTLSparseTextureMappingModeUnmap = 1
};

/// Which part of a texture to give memory, from a buffer.
typedef struct {
    /// The region origin x.
    uint32_t regionOriginX;
    /// The region origin y.
    uint32_t regionOriginY;
    /// The region origin z.
    uint32_t regionOriginZ;
    /// The region size width.
    uint32_t regionSizeWidth;
    /// The region size height.
    uint32_t regionSizeHeight;
    /// The region size depth.
    uint32_t regionSizeDepth;
    /// The mip map level.
    uint32_t mipMapLevel;
    /// The slice id.
    uint32_t sliceId;
} MTLMapIndirectArguments;

/// Records commands that give textures memory.
API_AVAILABLE(ios(13.0), macos(10.15), tvos(16.0))
@protocol MTLResourceStateCommandEncoder <MTLCommandEncoder>
@optional
/// Changes which memory pieces have.
- (void)updateTextureMappings:(nonnull id<MTLTexture>)texture mode:(const MTLSparseTextureMappingMode)mode regions:(const MTLRegion * _Nonnull)regions mipLevels:(const NSUInteger * _Nonnull)mipLevels slices:(const NSUInteger * _Nonnull)slices numRegions:(NSUInteger)numRegions API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0));
/// Changes which memory pieces have.
- (void)updateTextureMapping:(nonnull id<MTLTexture>)texture mode:(const MTLSparseTextureMappingMode)mode region:(const MTLRegion)region mipLevel:(const NSUInteger)mipLevel slice:(const NSUInteger)slice API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0));
/// Changes which memory pieces have.
- (void)updateTextureMapping:(nonnull id<MTLTexture>)texture mode:(const MTLSparseTextureMappingMode)mode indirectBuffer:(nonnull id<MTLBuffer>)indirectBuffer indirectBufferOffset:(NSUInteger)indirectBufferOffset API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0));
/// Lets go who waits for a fence after this pass.
- (void)updateFence:(nonnull id<MTLFence>)fence API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0));
/// Waits for a fence before this pass.
- (void)waitForFence:(nonnull id<MTLFence>)fence API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0));
/// Changes which memory pieces have.
- (void)moveTextureMappingsFromTexture:(nonnull id<MTLTexture>)sourceTexture sourceSlice:(NSUInteger)sourceSlice sourceLevel:(NSUInteger)sourceLevel sourceOrigin:(MTLOrigin)sourceOrigin sourceSize:(MTLSize)sourceSize toTexture:(nonnull id<MTLTexture>)destinationTexture destinationSlice:(NSUInteger)destinationSlice destinationLevel:(NSUInteger)destinationLevel destinationOrigin:(MTLOrigin)destinationOrigin API_AVAILABLE(macos(13.0), ios(16.0));
@end

#ifdef __cplusplus
}
#endif
