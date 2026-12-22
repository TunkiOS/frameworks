#pragma once
#include <os/availability.h>
#import <MPSNeuralNetwork/MPSCNNKernel.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0))
@interface MPSNNResizeBilinear : MPSCNNKernel
@property (readonly, nonatomic) NSUInteger resizeWidth;
@property (readonly, nonatomic) NSUInteger resizeHeight;
@property (readonly, nonatomic) BOOL alignCorners;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device resizeWidth:(NSUInteger)resizeWidth resizeHeight:(NSUInteger)resizeHeight alignCorners:(BOOL)alignCorners __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
@end

API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0))
@interface MPSNNCropAndResizeBilinear : MPSCNNKernel
@property (readonly, nonatomic) NSUInteger resizeWidth;
@property (readonly, nonatomic) NSUInteger resizeHeight;
@property (readonly, nonatomic) NSUInteger numberOfRegions;
@property (readonly, nonatomic, nonnull) const MPSRegion *regions;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device resizeWidth:(NSUInteger)resizeWidth resizeHeight:(NSUInteger)resizeHeight numberOfRegions:(NSUInteger)numberOfRegions regions:(const MPSRegion * _Nonnull)regions __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
