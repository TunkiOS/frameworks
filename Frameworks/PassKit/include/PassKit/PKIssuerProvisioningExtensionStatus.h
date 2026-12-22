#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, tvos)
@interface PKIssuerProvisioningExtensionStatus : NSObject
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
@property (assign, nonatomic) BOOL requiresAuthentication;
@property (assign, nonatomic) BOOL passEntriesAvailable;
@property (assign, nonatomic) BOOL remotePassEntriesAvailable;
@end

#ifdef __cplusplus
}
#endif
