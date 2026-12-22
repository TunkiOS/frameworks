#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0))
@interface MTRCommissionableBrowserResult : NSObject
@property (readonly, nonatomic) NSString * _Nonnull instanceName;
@property (readonly, nonatomic) NSNumber * _Nonnull vendorID;
@property (readonly, nonatomic) NSNumber * _Nonnull productID;
@property (readonly, nonatomic) NSNumber * _Nonnull discriminator;
@property (readonly, nonatomic) BOOL commissioningMode;
@end

#ifdef __cplusplus
}
#endif
