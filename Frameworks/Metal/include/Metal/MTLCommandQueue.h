#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/Metal.h>

@protocol MTLDevice;
@protocol MTLCommandBuffer;
@protocol MTLResidencySet;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(8.0), macos(10.11))
@protocol MTLCommandQueue <NSObject>
@property (copy, atomic, nullable) NSString *label;
@property (readonly) id<MTLDevice> _Nonnull device;
- (nullable id<MTLCommandBuffer>)commandBuffer;
- (nullable id<MTLCommandBuffer>)commandBufferWithDescriptor:(nonnull MTLCommandBufferDescriptor *)descriptor API_AVAILABLE(macos(11.0), ios(14.0));
- (nullable id<MTLCommandBuffer>)commandBufferWithUnretainedReferences;
- (void)insertDebugCaptureBoundary API_DEPRECATED("No longer supported.", macos(10.11, 10.13), ios(8.0, 11.0));
- (void)addResidencySet:(nonnull id<MTLResidencySet>)residencySet API_AVAILABLE(macos(15.0), ios(18.0));
- (void)addResidencySets:(id<MTLResidencySet> _Nonnull const __unsafe_unretained * _Nonnull)residencySets count:(NSUInteger)count API_AVAILABLE(macos(15.0), ios(18.0));
- (void)removeResidencySet:(nonnull id<MTLResidencySet>)residencySet API_AVAILABLE(macos(15.0), ios(18.0));
- (void)removeResidencySets:(id<MTLResidencySet> _Nonnull const __unsafe_unretained * _Nonnull)residencySets count:(NSUInteger)count API_AVAILABLE(macos(15.0), ios(18.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0), ios(18.0))
@interface MTLCommandQueueDescriptor : NSObject <NSCopying>
@property (readwrite, nonatomic) NSUInteger maxCommandBufferCount;
@property (readwrite, retain, nonatomic, nullable) id<MTLLogState> logState;
@end

#ifdef __cplusplus
}
#endif
