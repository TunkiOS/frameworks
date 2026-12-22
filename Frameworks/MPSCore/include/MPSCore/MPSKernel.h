#pragma once
#include <os/availability.h>
#import <MPSCore/MPSCoreTypes.h>
#import <MPSCore/MPSCommandBuffer.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(9.0), macCatalyst(13.0), tvos(9.0))
@interface MPSKernel : NSObject <NSCopying, NSSecureCoding>
@property (readwrite, nonatomic) MPSKernelOptions options;
@property (readonly, retain, nonatomic, nonnull) id<MTLDevice> device;
@property (copy, atomic, nullable) NSString *label;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device;
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder;
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
@end

#ifdef __cplusplus
}
#endif
