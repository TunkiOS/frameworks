#pragma once
#include <os/availability.h>
#import <Matter/MTRBaseDevice.h>
#import <Matter/MTRDefines.h>

@class MTRProductIdentity;
@class MTREndpointInfo;
@class MTRNetworkInterfaceInfo;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRCommissioneeInfo : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, nonatomic) MTRProductIdentity * _Nonnull productIdentity;
@property (readonly, copy, nonatomic, nullable) NSDictionary<NSNumber *,MTREndpointInfo *> *endpointsById;
@property (readonly, copy, nonatomic, nullable) MTREndpointInfo *rootEndpoint;
@property (readonly, copy, nonatomic, nullable) NSDictionary<MTRAttributePath *,NSDictionary<NSString *,id> *> *attributes API_AVAILABLE(ios(26.2), macos(26.2), tvos(26.2), watchos(26.2));
@property (readonly, copy, nonatomic) NSArray<MTRNetworkInterfaceInfo *> * _Nonnull networkInterfaces __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
