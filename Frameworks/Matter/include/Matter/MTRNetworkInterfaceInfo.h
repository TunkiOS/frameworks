#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRBaseClusters.h>
#import <Matter/MTRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) __attribute__((unavailable))
@interface MTRNetworkInterfaceInfo : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, copy, nonatomic) NSNumber * _Nonnull endpointID;
@property (readonly, copy, nonatomic) NSNumber * _Nonnull featureMap;
@property (readonly, assign, nonatomic) MTRNetworkCommissioningFeature type;
@end

#ifdef __cplusplus
}
#endif
