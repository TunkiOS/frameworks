#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDevice.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

/// For the newer commands: describes an argument table.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4ArgumentTableDescriptor : NSObject <NSCopying>
/// The most there can be: buffer bind count.
@property (readwrite, nonatomic) NSUInteger maxBufferBindCount;
/// The most there can be: texture bind count.
@property (readwrite, nonatomic) NSUInteger maxTextureBindCount;
/// The most there can be: sampler state bind count.
@property (readwrite, nonatomic) NSUInteger maxSamplerStateBindCount;
/// Whether everything is empty at first.
@property (readwrite, nonatomic) BOOL initializeBindings;
/// Whether it can do this: attribute strides.
@property (readwrite, nonatomic) BOOL supportAttributeStrides;
/// A name for looking at later.
@property (copy, nonatomic, nullable) NSString *label;
@end

/// For the newer commands: argument table.
API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTL4ArgumentTable <NSObject>
/// Sets the address at an index.
- (void)setAddress:(MTLGPUAddress)gpuAddress atIndex:(NSUInteger)bindingIndex;
/// Sets the address at an index.
- (void)setAddress:(MTLGPUAddress)gpuAddress attributeStride:(NSUInteger)stride atIndex:(NSUInteger)bindingIndex;
/// Sets the resource at an index.
- (void)setResource:(MTLResourceID)resourceID atBufferIndex:(NSUInteger)bindingIndex;
/// Sets the texture at an index.
- (void)setTexture:(MTLResourceID)resourceID atIndex:(NSUInteger)bindingIndex;
/// Sets the sampler state at an index.
- (void)setSamplerState:(MTLResourceID)resourceID atIndex:(NSUInteger)bindingIndex;
/// The device it belongs to.
@property (readonly) id<MTLDevice> _Nonnull device;
/// A name for looking at later.
@property (readonly, nonatomic, nullable) NSString *label;
@end

#ifdef __cplusplus
}
#endif
