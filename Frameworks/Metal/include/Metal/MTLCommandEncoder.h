#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>

@protocol MTLDevice;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLResourceUsage : NSUInteger;
typedef enum MTLResourceUsage MTLResourceUsage;

/// What shaders do with a resource.
enum API_AVAILABLE(macos(10.13), ios(11.0)) MTLResourceUsage : NSUInteger {
    /// Read.
    MTLResourceUsageRead = 1 << 0,
    /// Write.
    MTLResourceUsageWrite = 1 << 1,
    /// Sample.
    MTLResourceUsageSample API_DEPRECATED("No longer supported.", macos(10.13, 13.0), ios(11.0, 16.0)) = 1 << 2
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLBarrierScope : NSUInteger;
typedef enum MTLBarrierScope MTLBarrierScope;

/// What has to be ready.
enum API_AVAILABLE(macos(10.14), ios(12.0)) MTLBarrierScope : NSUInteger {
    /// Buffers.
    MTLBarrierScopeBuffers = 1 << 0,
    /// Textures.
    MTLBarrierScopeTextures = 1 << 1,
    /// Render targets.
    MTLBarrierScopeRenderTargets API_AVAILABLE(macos(10.14), macCatalyst(13.0)) API_UNAVAILABLE(ios) = 1 << 2
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLStages : NSUInteger;
typedef enum MTLStages MTLStages;

/// The stages of all passes, as a set.
enum API_AVAILABLE(macos(26.0), ios(26.0)) MTLStages : NSUInteger {
    /// Vertex.
    MTLStageVertex = 1 << 0,
    /// Fragment.
    MTLStageFragment = 1 << 1,
    /// Tile.
    MTLStageTile = 1 << 2,
    /// Object.
    MTLStageObject = 1 << 3,
    /// Mesh.
    MTLStageMesh = 1 << 4,
    /// Resource state.
    MTLStageResourceState = 1 << 26,
    /// Dispatch.
    MTLStageDispatch = 1 << 27,
    /// Blit.
    MTLStageBlit = 1 << 28,
    /// Acceleration structure.
    MTLStageAccelerationStructure = 1 << 29,
    /// Machine learning.
    MTLStageMachineLearning = 1 << 30,
    /// All.
    MTLStageAll = 9223372036854775807L
};

/// Records commands. The kinds have more to say.
API_AVAILABLE(ios(8.0), macos(10.11))
@protocol MTLCommandEncoder <NSObject>
/// The device it belongs to.
@property (readonly) id<MTLDevice> _Nonnull device;
/// A name for looking at later.
@property (copy, atomic, nullable) NSString *label;
/// Ends the pass.
- (void)endEncoding;
/// Makes later stages wait for earlier ones.
- (void)barrierAfterQueueStages:(MTLStages)afterQueueStages beforeStages:(MTLStages)beforeStages API_AVAILABLE(macos(26.0), ios(26.0));
/// Adds a note for looking at later.
- (void)insertDebugSignpost:(nonnull NSString *)string;
/// Starts a named part.
- (void)pushDebugGroup:(nonnull NSString *)string;
/// Ends the named part.
- (void)popDebugGroup;
@end

#ifdef __cplusplus
}
#endif
