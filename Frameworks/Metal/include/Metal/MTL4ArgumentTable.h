#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDevice.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4ArgumentTableDescriptor : NSObject <NSCopying>
@property (readwrite, nonatomic) NSUInteger maxBufferBindCount;
@property (readwrite, nonatomic) NSUInteger maxTextureBindCount;
@property (readwrite, nonatomic) NSUInteger maxSamplerStateBindCount;
@property (readwrite, nonatomic) BOOL initializeBindings;
@property (readwrite, nonatomic) BOOL supportAttributeStrides;
@property (copy, nonatomic, nullable) NSString *label;
@end

API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTL4ArgumentTable <NSObject>
- (void)setAddress:(MTLGPUAddress)gpuAddress atIndex:(NSUInteger)bindingIndex;
- (void)setAddress:(MTLGPUAddress)gpuAddress attributeStride:(NSUInteger)stride atIndex:(NSUInteger)bindingIndex;
- (void)setResource:(MTLResourceID)resourceID atBufferIndex:(NSUInteger)bindingIndex;
- (void)setTexture:(MTLResourceID)resourceID atIndex:(NSUInteger)bindingIndex;
- (void)setSamplerState:(MTLResourceID)resourceID atIndex:(NSUInteger)bindingIndex;
@property (readonly) id<MTLDevice> _Nonnull device;
@property (readonly, nonatomic, nullable) NSString *label;
@end

#ifdef __cplusplus
}
#endif
