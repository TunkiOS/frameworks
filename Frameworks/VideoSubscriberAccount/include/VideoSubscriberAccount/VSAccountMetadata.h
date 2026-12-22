#pragma once
#include <os/availability.h>
#import <os/availability.h>
#import <Foundation/NSObject.h>
#import <VideoSubscriberAccount/VideoSubscriberAccountDefines.h>

@class NSDate;
@class NSString;
@class VSAccountProviderResponse;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), tvos(10.0)) API_UNAVAILABLE(macCatalyst)
@interface VSAccountMetadata : NSObject
@property (readonly, copy, nonatomic, nullable) NSString *accountProviderIdentifier;
@property (readonly, copy, nonatomic, nullable) NSDate *authenticationExpirationDate;
@property (readonly, copy, nonatomic, nullable) NSData *verificationData;
@property (readonly, copy, nonatomic, nullable) NSString *SAMLAttributeQueryResponse;
@property (readonly, nonatomic, strong, nullable) VSAccountProviderResponse *accountProviderResponse API_AVAILABLE(ios(10.2), tvos(10.1));
@end

#ifdef __cplusplus
}
#endif
