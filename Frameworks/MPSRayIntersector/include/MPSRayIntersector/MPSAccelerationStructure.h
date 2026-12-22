#pragma once
#include <os/availability.h>
#import <MPSCore/MPSCoreTypes.h>
#import <MPSCore/MPSKernel.h>
#import <MPSRayIntersector/MPSRayIntersectorTypes.h>

@class MPSAccelerationStructure;
@class MPSAccelerationStructureGroup;
typedef void (^MPSAccelerationStructureCompletionHandler)(MPSAccelerationStructure * _Nullable) API_DEPRECATED("No longer supported.", macos(10.14, 14.0), ios(12.0, 17.0), macCatalyst(13.0, 17.0), tvos(12.0, 17.0));

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MPSAccelerationStructureUsage : NSUInteger;
typedef enum MPSAccelerationStructureUsage MPSAccelerationStructureUsage;

enum API_DEPRECATED("No longer supported.", macos(10.14, 14.0), ios(12.0, 17.0), macCatalyst(13.0, 17.0), tvos(12.0, 17.0)) MPSAccelerationStructureUsage : NSUInteger {
    MPSAccelerationStructureUsageNone = 0,
    MPSAccelerationStructureUsageRefit = 1,
    MPSAccelerationStructureUsageFrequentRebuild = 2,
    MPSAccelerationStructureUsagePreferGPUBuild API_DEPRECATED("No longer supported.", macos(10.15, 14.0), ios(13.0, 17.0), macCatalyst(13.0, 17.0), tvos(13.0, 17.0)) = 4,
    MPSAccelerationStructureUsagePreferCPUBuild API_DEPRECATED("No longer supported.", macos(10.15, 14.0), ios(13.0, 17.0), macCatalyst(13.0, 17.0), tvos(13.0, 17.0)) = 8
};
enum __attribute__((enum_extensibility(open))) MPSAccelerationStructureStatus : NSUInteger;
typedef enum MPSAccelerationStructureStatus MPSAccelerationStructureStatus;

enum API_DEPRECATED("No longer supported.", macos(10.14, 14.0), ios(12.0, 17.0), macCatalyst(13.0, 17.0), tvos(12.0, 17.0)) MPSAccelerationStructureStatus : NSUInteger {
    MPSAccelerationStructureStatusUnbuilt = 0,
    MPSAccelerationStructureStatusBuilt = 1
};

API_DEPRECATED("No longer supported.", macos(10.14, 14.0), ios(12.0, 17.0), macCatalyst(13.0, 17.0), tvos(12.0, 17.0))
@interface MPSAccelerationStructure : MPSKernel <NSSecureCoding, NSCopying>
@property (readonly, nonatomic) MPSAccelerationStructureGroup * _Nonnull group;
@property (readonly, nonatomic) MPSAxisAlignedBoundingBox boundingBox;
@property (readonly, nonatomic) MPSAccelerationStructureStatus status;
@property (nonatomic) MPSAccelerationStructureUsage usage;
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithGroup:(MPSAccelerationStructureGroup * _Nonnull)group __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder group:(nonnull MPSAccelerationStructureGroup *)group __attribute__((objc_designated_initializer));
- (void)rebuild;
- (void)rebuildWithCompletionHandler:(nonnull MPSAccelerationStructureCompletionHandler)completionHandler;
- (void)encodeRefitToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer __attribute__((swift_name("encodeRefit(commandBuffer:)")));
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device;
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone group:(nonnull MPSAccelerationStructureGroup *)group;
- (void)encodeWithCoder:(NSCoder * _Nonnull)coder;
@end

#ifdef __cplusplus
}
#endif
