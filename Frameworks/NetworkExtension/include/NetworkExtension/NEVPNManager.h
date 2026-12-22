#pragma once
#include <os/availability.h>
#include <Security/Security.h>
#ifdef __OBJC__

@class NEVPNConnection;
@class NEVPNProtocol;
@class NEOnDemandRule;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) NEVPNError : NSInteger;
typedef enum NEVPNError NEVPNError;

enum API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos) NEVPNError : NSInteger {
    NEVPNErrorConfigurationInvalid = 1,
    NEVPNErrorConfigurationDisabled = 2,
    NEVPNErrorConnectionFailed = 3,
    NEVPNErrorConfigurationStale = 4,
    NEVPNErrorConfigurationReadWriteFailed = 5,
    NEVPNErrorConfigurationUnknown = 6
};
#else
typedef NSInteger NEVPNError;

enum API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos) {
    NEVPNErrorConfigurationInvalid = 1,
    NEVPNErrorConfigurationDisabled = 2,
    NEVPNErrorConnectionFailed = 3,
    NEVPNErrorConfigurationStale = 4,
    NEVPNErrorConfigurationReadWriteFailed = 5,
    NEVPNErrorConfigurationUnknown = 6
};
#endif
#ifdef __OBJC__
extern NSString *const NEVPNErrorDomain API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos);
#else
extern int *const NEVPNErrorDomain API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos);
#endif
#ifdef __OBJC__
extern NSString *const NEVPNConfigurationChangeNotification API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos);
#else
extern int *const NEVPNConfigurationChangeNotification API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos);
#endif
#ifdef __OBJC__

API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface NEVPNManager : NSObject
+ (nonnull NEVPNManager *)sharedManager API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos);
- (void)loadFromPreferencesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos);
- (void)removeFromPreferencesWithCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos);
- (void)saveToPreferencesWithCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos);
- (void)setAuthorization:(nonnull AuthorizationRef)authorization API_AVAILABLE(macos(10.11)) API_UNAVAILABLE(ios, watchos, tvos);
@property (copy, nullable) NSArray<NEOnDemandRule *> *onDemandRules API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (getter=isOnDemandEnabled) BOOL onDemandEnabled API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSString *localizedDescription API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (strong, nullable) NEVPNProtocol *protocol API_DEPRECATED("No longer supported.", ios(8.0, 9.0), macos(10.11, 10.11)) API_UNAVAILABLE(tvos, watchos);
@property (strong, nullable) NEVPNProtocol *protocolConfiguration API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (readonly) NEVPNConnection *connection API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (getter=isEnabled) BOOL enabled API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@end

#endif

#ifdef __cplusplus
}
#endif
