#pragma once
#include <os/availability.h>
#ifdef __OBJC__

@protocol NEAppPushDelegate;
#endif

#ifdef __cplusplus
extern "C" {
#endif

extern const NSErrorDomain NEAppPushErrorDomain API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, watchos, tvos);
#ifdef __OBJC__
enum NEAppPushManagerError : NSInteger;
typedef enum NEAppPushManagerError NEAppPushManagerError;

enum __attribute__((ns_error_domain(NEAppPushErrorDomain))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, watchos, tvos) NEAppPushManagerError : NSInteger {
    NEAppPushManagerErrorConfigurationInvalid = 1,
    NEAppPushManagerErrorConfigurationNotLoaded = 2,
    NEAppPushManagerErrorInternalError = 3,
    NEAppPushManagerErrorInactiveSession = 4
};
#else
typedef NSInteger NEAppPushManagerError;

enum API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, watchos, tvos) {
    NEAppPushManagerErrorConfigurationInvalid = 1,
    NEAppPushManagerErrorConfigurationNotLoaded = 2,
    NEAppPushManagerErrorInternalError = 3,
    NEAppPushManagerErrorInactiveSession = 4
};
#endif
#ifdef __OBJC__

API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface NEPrivateLTENetwork : NSObject <NSCopying, NSSecureCoding>
@property (copy) NSString *mobileCountryCode API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (copy) NSString *mobileNetworkCode API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (copy, nullable) NSString *trackingAreaCode API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(macos, tvos, watchos);
@end

API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface NEAppPushManager : NSObject
@property (copy) NSArray<NSString *> *matchSSIDs API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (copy) NSArray<NEPrivateLTENetwork *> *matchPrivateLTENetworks API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property BOOL matchEthernet API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, tvos, watchos, visionos);
@property BOOL matchMissionCriticalService API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macos, tvos, watchos, visionos);
@property (copy) NSDictionary<NSString *,id> *providerConfiguration API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (copy, nullable) NSString *providerBundleIdentifier API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readwrite, weak, nullable) id<NEAppPushDelegate> delegate;
+ (void)loadAllFromPreferencesWithCompletionHandler:(nonnull void (^)(NSArray<NEAppPushManager *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, watchos, tvos);
- (void)loadFromPreferencesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, watchos, tvos);
- (void)removeFromPreferencesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, watchos, tvos);
- (void)saveToPreferencesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, watchos, tvos);
@property (copy, nullable) NSString *localizedDescription API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (getter=isEnabled) BOOL enabled API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly, getter=isActive) BOOL active API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, tvos, watchos);
@end

API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol NEAppPushDelegate <NSObject>
- (void)appPushManager:(nonnull NEAppPushManager *)manager didReceiveIncomingCallWithUserInfo:(nonnull NSDictionary *)userInfo API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, watchos, tvos);
@end

#endif

#ifdef __cplusplus
}
#endif
