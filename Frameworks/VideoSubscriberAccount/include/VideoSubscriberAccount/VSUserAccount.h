#pragma once
#include <os/availability.h>
#import <VideoSubscriberAccount/VSAppleSubscription.h>
#import <VideoSubscriberAccount/VideoSubscriberAccountDefines.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) VSUserAccountType : NSInteger;
typedef enum VSUserAccountType VSUserAccountType;

enum __attribute__((swift_private)) API_AVAILABLE(ios(16.4), tvos(16.4), macos(13.3)) API_UNAVAILABLE(watchos, macCatalyst) VSUserAccountType : NSInteger {
    VSUserAccountTypeFree,
    VSUserAccountTypePaid
};
enum __attribute__((enum_extensibility(open))) VSOriginatingDeviceCategory : NSInteger;
typedef enum VSOriginatingDeviceCategory VSOriginatingDeviceCategory;

enum __attribute__((swift_private)) API_AVAILABLE(ios(16.4), tvos(16.4), macos(13.3)) API_UNAVAILABLE(watchos, macCatalyst) VSOriginatingDeviceCategory : NSInteger {
    VSOriginatingDeviceCategoryMobile,
    VSOriginatingDeviceCategoryOther
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), tvos(16.4), macos(13.3)) API_UNAVAILABLE(watchos, macCatalyst) __attribute__((swift_private))
@interface VSUserAccount : NSObject
@property (copy, nonatomic, nullable) NSURL *updateURL;
@property (assign, nonatomic) BOOL requiresSystemTrust;
@property (nonatomic, strong, nullable) NSString *accountProviderIdentifier;
@property (copy, nonatomic, nullable) NSString *identifier;
@property (assign, nonatomic) VSUserAccountType accountType;
@property (getter=isSignedOut, assign, nonatomic) BOOL signedOut;
@property (copy, nonatomic, nullable) NSDate *subscriptionBillingCycleEndDate;
@property (copy, nonatomic, nullable) NSArray<NSString *> *tierIdentifiers;
@property (copy, nonatomic, nullable) NSString *billingIdentifier;
@property (copy, nonatomic, nullable) NSString *authenticationData;
@property (readonly, getter=isFromCurrentDevice, nonatomic) BOOL fromCurrentDevice;
@property (readonly, nonatomic) VSOriginatingDeviceCategory deviceCategory;
@property (nonatomic, strong, nullable) VSAppleSubscription *appleSubscription API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), visionos(1.1)) API_UNAVAILABLE(macCatalyst, watchos);
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithAccountType:(VSUserAccountType)accountType updateURL:(nullable NSURL *)url;
@end

#ifdef __cplusplus
}
#endif
