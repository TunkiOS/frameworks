#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreServices/CoreServices.h>

@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.5))
@interface CBIdentityAuthority : NSObject {
@private
    id _reserved[2];
}
+ (nonnull CBIdentityAuthority *)localIdentityAuthority;
+ (nonnull CBIdentityAuthority *)managedIdentityAuthority;
+ (nonnull CBIdentityAuthority *)defaultIdentityAuthority;
+ (nonnull CBIdentityAuthority *)identityAuthorityWithCSIdentityAuthority:(nonnull CSIdentityAuthorityRef)CSIdentityAuthority NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@property (readonly) CSIdentityAuthorityRef CSIdentityAuthority NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@property (readonly, nonatomic) NSString * _Nonnull localizedName;
@end

#ifdef __cplusplus
}
#endif
