#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, tvos)
@interface PKIssuerProvisioningExtensionPassEntry : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic) NSString * _Nonnull identifier;
@property (readonly, nonatomic) NSString * _Nonnull title;
@property (readonly, nonatomic) CGImageRef art __attribute__((objc_returns_inner_pointer));
@end

#ifdef __cplusplus
}
#endif
