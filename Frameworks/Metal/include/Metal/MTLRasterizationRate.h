#pragma once
#include <os/availability.h>
#import <Metal/MTLDevice.h>

#ifdef __cplusplus
extern "C" {
#endif

/// How finely to draw, by index.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15.4), ios(13.0), macCatalyst(13.4), tvos(16.0))
@interface MTLRasterizationRateSampleArray : NSObject
/// The one at an index.
- (nonnull NSNumber *)objectAtIndexedSubscript:(NSUInteger)index;
/// Sets the one at an index.
- (void)setObject:(nonnull NSNumber *)value atIndexedSubscript:(NSUInteger)index;
@end

/// Describes how finely to draw where.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15.4), ios(13.0), macCatalyst(13.4), tvos(16.0))
@interface MTLRasterizationRateLayerDescriptor : NSObject <NSCopying>
/// Makes one with nothing in it.
- (nonnull instancetype)init API_UNAVAILABLE(macos, ios);
/// Makes one.
- (nonnull instancetype)initWithSampleCount:(MTLSize)sampleCount __attribute__((objc_designated_initializer));
/// Makes one.
- (nonnull instancetype)initWithSampleCount:(MTLSize)sampleCount horizontal:(nonnull const float *)horizontal vertical:(nonnull const float *)vertical;
/// How many there are: sample.
@property (readonly, nonatomic) MTLSize sampleCount API_AVAILABLE(ios(13.0), macCatalyst(13.4), macos(10.15.4), tvos(16.0));
/// The most there can be: sample count.
@property (readonly, nonatomic) MTLSize maxSampleCount API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
/// The horizontal sample storage.
@property (readonly, nonatomic) float * _Nonnull horizontalSampleStorage;
/// The vertical sample storage.
@property (readonly, nonatomic) float * _Nonnull verticalSampleStorage;
/// The horizontal.
@property (readonly, nonatomic) MTLRasterizationRateSampleArray * _Nonnull horizontal;
/// The vertical.
@property (readonly, nonatomic) MTLRasterizationRateSampleArray * _Nonnull vertical;
@end

/// How many samples there are.
@interface MTLRasterizationRateLayerDescriptor()
/// How many there are: sample.
@property (readwrite, nonatomic) MTLSize sampleCount API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
@end

/// Such descriptions, by index.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15.4), ios(13.0), macCatalyst(13.4), tvos(16.0))
@interface MTLRasterizationRateLayerArray : NSObject
/// The one at an index.
- (MTLRasterizationRateLayerDescriptor * _Nullable)objectAtIndexedSubscript:(NSUInteger)layerIndex;
/// Sets the one at an index.
- (void)setObject:(MTLRasterizationRateLayerDescriptor * _Nullable)layer atIndexedSubscript:(NSUInteger)layerIndex;
@end

/// Describes how finely to draw each layer.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15.4), ios(13.0), macCatalyst(13.4), tvos(16.0))
@interface MTLRasterizationRateMapDescriptor : NSObject <NSCopying>
/// Makes one for a screen.
+ (nonnull MTLRasterizationRateMapDescriptor *)rasterizationRateMapDescriptorWithScreenSize:(MTLSize)screenSize;
/// Makes one for a screen.
+ (nonnull MTLRasterizationRateMapDescriptor *)rasterizationRateMapDescriptorWithScreenSize:(MTLSize)screenSize layer:(MTLRasterizationRateLayerDescriptor * _Nonnull)layer;
/// Makes one for a screen.
+ (nonnull MTLRasterizationRateMapDescriptor *)rasterizationRateMapDescriptorWithScreenSize:(MTLSize)screenSize layerCount:(NSUInteger)layerCount layers:(MTLRasterizationRateLayerDescriptor *const _Nonnull * _Nonnull)layers;
/// The layer at an index.
- (MTLRasterizationRateLayerDescriptor * _Nullable)layerAtIndex:(NSUInteger)layerIndex;
/// Sets the layer at an index.
- (void)setLayer:(MTLRasterizationRateLayerDescriptor * _Nullable)layer atIndex:(NSUInteger)layerIndex;
/// The layers.
@property (readonly, nonatomic) MTLRasterizationRateLayerArray * _Nonnull layers;
/// The screen size.
@property (nonatomic) MTLSize screenSize;
/// A name for looking at later.
@property (copy, nonatomic, nullable) NSString *label;
/// How many there are: layer.
@property (readonly, nonatomic) NSUInteger layerCount;
@end

/// Says how finely to draw where.
API_AVAILABLE(ios(13.0), macCatalyst(13.4), macos(10.15.4), tvos(16.0))
NS_SWIFT_SENDABLE
@protocol MTLRasterizationRateMap <NSObject>
/// The device it belongs to.
@property (readonly) id<MTLDevice> _Nonnull device;
/// A name for looking at later.
@property (readonly, nullable) NSString *label;
/// The screen size.
@property (readonly) MTLSize screenSize;
/// The physical granularity.
@property (readonly) MTLSize physicalGranularity;
/// How many there are: layer.
@property (readonly) NSUInteger layerCount;
/// The parameter buffer size and align.
@property (readonly) MTLSizeAndAlign parameterBufferSizeAndAlign;
/// Writes it down for shaders.
- (void)copyParameterDataToBuffer:(nonnull id<MTLBuffer>)buffer offset:(NSUInteger)offset;
/// How large a layer is in memory.
- (MTLSize)physicalSizeForLayer:(NSUInteger)layerIndex;
/// Turns a place on the screen side into one on the physical side.
- (MTLCoordinate2D)mapScreenToPhysicalCoordinates:(MTLCoordinate2D)screenCoordinates forLayer:(NSUInteger)layerIndex;
/// Turns a place on the physical side into one on the screen side.
- (MTLCoordinate2D)mapPhysicalToScreenCoordinates:(MTLCoordinate2D)physicalCoordinates forLayer:(NSUInteger)layerIndex;
@end

#ifdef __cplusplus
}
#endif
