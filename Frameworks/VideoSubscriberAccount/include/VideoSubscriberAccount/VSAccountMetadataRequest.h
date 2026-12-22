#pragma once
#include <os/availability.h>
#import <os/availability.h>
#import <VideoSubscriberAccount/VideoSubscriberAccountDefines.h>
#import <VideoSubscriberAccount/VSAccountProviderResponse.h>
#import <Foundation/NSObject.h>

@class NSArray<__covariant ObjectType>;
@class NSString;
@class VSAccountApplicationProvider;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), tvos(10.0)) API_UNAVAILABLE(macCatalyst)
@interface VSAccountMetadataRequest : NSObject
@property (copy, nonatomic, nullable) NSString *channelIdentifier;
@property (copy, nonatomic) NSArray<NSString *> * _Nonnull supportedAccountProviderIdentifiers;
@property (copy, nonatomic) NSArray<NSString *> * _Nonnull featuredAccountProviderIdentifiers API_AVAILABLE(ios(11.0), tvos(11.0));
@property (copy, nonatomic, nullable) NSString *verificationToken;
@property (assign, nonatomic) BOOL includeAccountProviderIdentifier;
@property (assign, nonatomic) BOOL includeAuthenticationExpirationDate;
@property (copy, nonatomic, nullable) NSString *localizedVideoTitle;
@property (getter=isInterruptionAllowed, assign, nonatomic) BOOL interruptionAllowed;
@property (assign, nonatomic) BOOL forceAuthentication;
@property (copy, nonatomic) NSArray<NSString *> * _Nonnull attributeNames;
@property (copy, nonatomic) NSArray<VSAccountProviderAuthenticationScheme> * _Nonnull supportedAuthenticationSchemes API_AVAILABLE(ios(10.2), tvos(10.1));
@property (copy, nonatomic, nullable) NSString *accountProviderAuthenticationToken API_AVAILABLE(ios(13.0), tvos(13.0));
@property (copy, nonatomic, nullable) NSArray<VSAccountApplicationProvider *> *applicationAccountProviders API_AVAILABLE(ios(14.2), tvos(14.2));
@end

#ifdef __cplusplus
}
#endif
