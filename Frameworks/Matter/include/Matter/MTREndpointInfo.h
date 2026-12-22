#pragma once
#include <os/availability.h>
#import <Matter/MTRDefines.h>

@class MTRDeviceTypeRevision;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTREndpointInfo : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, copy, nonatomic) NSNumber * _Nonnull endpointID;
@property (readonly, copy, nonatomic) NSArray<MTRDeviceTypeRevision *> * _Nonnull deviceTypes;
@property (readonly, copy, nonatomic) NSArray<NSNumber *> * _Nonnull partsList;
@property (readonly, copy, nonatomic) NSArray<MTREndpointInfo *> * _Nonnull children;
@end

#ifdef __cplusplus
}
#endif
