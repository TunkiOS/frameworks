#pragma once
#include <os/availability.h>
#import <Metal/MTLDevice.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15.4), ios(13.0), macCatalyst(13.4), tvos(16.0))
@interface MTLRasterizationRateSampleArray : NSObject
- (nonnull NSNumber *)objectAtIndexedSubscript:(NSUInteger)index;
- (void)setObject:(nonnull NSNumber *)value atIndexedSubscript:(NSUInteger)index;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15.4), ios(13.0), macCatalyst(13.4), tvos(16.0))
@interface MTLRasterizationRateLayerDescriptor : NSObject <NSCopying>
- (nonnull instancetype)init API_UNAVAILABLE(macos, ios);
- (nonnull instancetype)initWithSampleCount:(MTLSize)sampleCount __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithSampleCount:(MTLSize)sampleCount horizontal:(nonnull const float *)horizontal vertical:(nonnull const float *)vertical;
@property (readonly, nonatomic) MTLSize sampleCount API_AVAILABLE(ios(13.0), macCatalyst(13.4), macos(10.15.4), tvos(16.0));
@property (readonly, nonatomic) MTLSize maxSampleCount API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
@property (readonly, nonatomic) float * _Nonnull horizontalSampleStorage;
@property (readonly, nonatomic) float * _Nonnull verticalSampleStorage;
@property (readonly, nonatomic) MTLRasterizationRateSampleArray * _Nonnull horizontal;
@property (readonly, nonatomic) MTLRasterizationRateSampleArray * _Nonnull vertical;
@end

@interface MTLRasterizationRateLayerDescriptor()
@property (readwrite, nonatomic) MTLSize sampleCount API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15.4), ios(13.0), macCatalyst(13.4), tvos(16.0))
@interface MTLRasterizationRateLayerArray : NSObject
- (MTLRasterizationRateLayerDescriptor * _Nullable)objectAtIndexedSubscript:(NSUInteger)layerIndex;
- (void)setObject:(MTLRasterizationRateLayerDescriptor * _Nullable)layer atIndexedSubscript:(NSUInteger)layerIndex;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15.4), ios(13.0), macCatalyst(13.4), tvos(16.0))
@interface MTLRasterizationRateMapDescriptor : NSObject <NSCopying>
+ (nonnull MTLRasterizationRateMapDescriptor *)rasterizationRateMapDescriptorWithScreenSize:(MTLSize)screenSize;
+ (nonnull MTLRasterizationRateMapDescriptor *)rasterizationRateMapDescriptorWithScreenSize:(MTLSize)screenSize layer:(MTLRasterizationRateLayerDescriptor * _Nonnull)layer;
+ (nonnull MTLRasterizationRateMapDescriptor *)rasterizationRateMapDescriptorWithScreenSize:(MTLSize)screenSize layerCount:(NSUInteger)layerCount layers:(MTLRasterizationRateLayerDescriptor *const _Nonnull * _Nonnull)layers;
- (MTLRasterizationRateLayerDescriptor * _Nullable)layerAtIndex:(NSUInteger)layerIndex;
- (void)setLayer:(MTLRasterizationRateLayerDescriptor * _Nullable)layer atIndex:(NSUInteger)layerIndex;
@property (readonly, nonatomic) MTLRasterizationRateLayerArray * _Nonnull layers;
@property (nonatomic) MTLSize screenSize;
@property (copy, nonatomic, nullable) NSString *label;
@property (readonly, nonatomic) NSUInteger layerCount;
@end

API_AVAILABLE(ios(13.0), macCatalyst(13.4), macos(10.15.4), tvos(16.0))
@protocol MTLRasterizationRateMap <NSObject>
@property (readonly) id<MTLDevice> _Nonnull device;
@property (readonly, nullable) NSString *label;
@property (readonly) MTLSize screenSize;
@property (readonly) MTLSize physicalGranularity;
@property (readonly) NSUInteger layerCount;
@property (readonly) MTLSizeAndAlign parameterBufferSizeAndAlign;
- (void)copyParameterDataToBuffer:(nonnull id<MTLBuffer>)buffer offset:(NSUInteger)offset;
- (MTLSize)physicalSizeForLayer:(NSUInteger)layerIndex;
- (MTLCoordinate2D)mapScreenToPhysicalCoordinates:(MTLCoordinate2D)screenCoordinates forLayer:(NSUInteger)layerIndex;
- (MTLCoordinate2D)mapPhysicalToScreenCoordinates:(MTLCoordinate2D)physicalCoordinates forLayer:(NSUInteger)layerIndex;
@end

#ifdef __cplusplus
}
#endif
