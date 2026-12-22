#pragma once
#include <os/availability.h>
#import <MPSCore/MPSKernel.h>
#import <MPSMatrix/MPSMatrixTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSMatrixSoftMax : MPSMatrixUnaryKernel
@property (readwrite, nonatomic) NSUInteger sourceRows;
@property (readwrite, nonatomic) NSUInteger sourceColumns;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inputMatrix:(MPSMatrix * _Nonnull)inputMatrix resultMatrix:(MPSMatrix * _Nonnull)resultMatrix __attribute__((swift_name("encode(commandBuffer:inputMatrix:resultMatrix:)")));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSMatrixLogSoftMax : MPSMatrixSoftMax
@end

API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0))
@interface MPSMatrixSoftMaxGradient : MPSMatrixBinaryKernel
@property (readwrite, nonatomic) NSUInteger sourceRows;
@property (readwrite, nonatomic) NSUInteger sourceColumns;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer gradientMatrix:(MPSMatrix * _Nonnull)gradientMatrix forwardOutputMatrix:(MPSMatrix * _Nonnull)forwardOutputMatrix resultMatrix:(MPSMatrix * _Nonnull)resultMatrix;
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device;
@end

API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0))
@interface MPSMatrixLogSoftMaxGradient : MPSMatrixSoftMaxGradient
@end

#ifdef __cplusplus
}
#endif
