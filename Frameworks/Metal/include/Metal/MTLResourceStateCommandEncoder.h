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

enum API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0)) MTLSparseTextureMappingMode : NSUInteger {
    MTLSparseTextureMappingModeMap = 0,
    MTLSparseTextureMappingModeUnmap = 1
};

typedef struct {
    uint32_t regionOriginX;
    uint32_t regionOriginY;
    uint32_t regionOriginZ;
    uint32_t regionSizeWidth;
    uint32_t regionSizeHeight;
    uint32_t regionSizeDepth;
    uint32_t mipMapLevel;
    uint32_t sliceId;
} MTLMapIndirectArguments;

API_AVAILABLE(ios(13.0), macos(10.15), tvos(16.0))
@protocol MTLResourceStateCommandEncoder <MTLCommandEncoder>
@optional
- (void)updateTextureMappings:(nonnull id<MTLTexture>)texture mode:(const MTLSparseTextureMappingMode)mode regions:(const MTLRegion * _Nonnull)regions mipLevels:(const NSUInteger * _Nonnull)mipLevels slices:(const NSUInteger * _Nonnull)slices numRegions:(NSUInteger)numRegions API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0));
- (void)updateTextureMapping:(nonnull id<MTLTexture>)texture mode:(const MTLSparseTextureMappingMode)mode region:(const MTLRegion)region mipLevel:(const NSUInteger)mipLevel slice:(const NSUInteger)slice API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0));
- (void)updateTextureMapping:(nonnull id<MTLTexture>)texture mode:(const MTLSparseTextureMappingMode)mode indirectBuffer:(nonnull id<MTLBuffer>)indirectBuffer indirectBufferOffset:(NSUInteger)indirectBufferOffset API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0));
- (void)updateFence:(nonnull id<MTLFence>)fence API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0));
- (void)waitForFence:(nonnull id<MTLFence>)fence API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0), tvos(16.0));
- (void)moveTextureMappingsFromTexture:(nonnull id<MTLTexture>)sourceTexture sourceSlice:(NSUInteger)sourceSlice sourceLevel:(NSUInteger)sourceLevel sourceOrigin:(MTLOrigin)sourceOrigin sourceSize:(MTLSize)sourceSize toTexture:(nonnull id<MTLTexture>)destinationTexture destinationSlice:(NSUInteger)destinationSlice destinationLevel:(NSUInteger)destinationLevel destinationOrigin:(MTLOrigin)destinationOrigin API_AVAILABLE(macos(13.0), ios(16.0));
@end

#ifdef __cplusplus
}
#endif
