#pragma once
#include <os/availability.h>
#import <Foundation/NSObject.h>
#import <VideoSubscriberAccount/VideoSubscriberAccountDefines.h>

typedef NSString *VSAccountProviderAuthenticationScheme __attribute__((swift_wrapper(struct))) API_UNAVAILABLE(macCatalyst);

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const VSAccountProviderAuthenticationScheme VSAccountProviderAuthenticationSchemeSAML __attribute__((swift_name("saml"))) API_AVAILABLE(ios(10.2), tvos(10.1)) API_UNAVAILABLE(macCatalyst);
__attribute__((visibility("default"))) extern const VSAccountProviderAuthenticationScheme VSAccountProviderAuthenticationSchemeAPI __attribute__((swift_name("api"))) API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(macCatalyst);

__attribute__((visibility("default"))) API_AVAILABLE(ios(10.2), tvos(10.1)) API_UNAVAILABLE(macCatalyst)
@interface VSAccountProviderResponse : NSObject
@property (readonly, copy, nonatomic) VSAccountProviderAuthenticationScheme _Nonnull authenticationScheme;
@property (readonly, copy, nonatomic, nullable) NSString *status;
@property (readonly, copy, nonatomic, nullable) NSString *body;
@end

#ifdef __cplusplus
}
#endif
