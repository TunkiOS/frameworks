#pragma once
#include <os/availability.h>
#import <MPSCore/MPSKernel.h>
#import <MPSMatrix/MPSMatrixTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSMatrixFindTopK : MPSMatrixUnaryKernel
@property (readwrite, nonatomic) NSUInteger sourceRows;
@property (readwrite, nonatomic) NSUInteger sourceColumns;
@property (readwrite, nonatomic) NSUInteger indexOffset;
@property (readwrite, nonatomic) NSUInteger numberOfTopKValues;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device numberOfTopKValues:(NSUInteger)numberOfTopKValues __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inputMatrix:(MPSMatrix * _Nonnull)inputMatrix resultIndexMatrix:(MPSMatrix * _Nonnull)resultIndexMatrix resultValueMatrix:(MPSMatrix * _Nonnull)resultValueMatrix __attribute__((swift_name("encode(commandBuffer:inputMatrix:resultIndexMatrix:resultValueMatrix:)")));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device;
@end

#ifdef __cplusplus
}
#endif
