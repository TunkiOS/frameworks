#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRDefines.h>

@class MTRDescriptorClusterDeviceTypeStruct;
@class MTRDeviceType;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRDeviceTypeRevision : NSObject <NSCopying>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nullable instancetype)initWithDeviceTypeID:(nonnull NSNumber *)deviceTypeID revision:(nonnull NSNumber *)revision;
- (nullable instancetype)initWithDeviceTypeStruct:(nonnull MTRDescriptorClusterDeviceTypeStruct *)deviceTypeStruct __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
@property (readonly, copy, nonatomic) NSNumber * _Nonnull deviceTypeID;
@property (readonly, copy, nonatomic) NSNumber * _Nonnull deviceTypeRevision;
@property (readonly, copy, nonatomic, nullable) MTRDeviceType *typeInformation API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@end

API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4))
@interface MTRDeviceTypeRevision() <NSSecureCoding>
@end

#ifdef __cplusplus
}
#endif
