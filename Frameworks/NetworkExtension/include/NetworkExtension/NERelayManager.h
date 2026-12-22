#pragma once
#include <os/availability.h>
#ifdef __OBJC__

@class NERelay;
@class NEOnDemandRule;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) NERelayManagerError : NSInteger;
typedef enum NERelayManagerError NERelayManagerError;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos) NERelayManagerError : NSInteger {
    NERelayManagerErrorConfigurationInvalid = 1,
    NERelayManagerErrorConfigurationDisabled = 2,
    NERelayManagerErrorConfigurationStale = 3,
    NERelayManagerErrorConfigurationCannotBeRemoved = 4
};
#else
typedef NSInteger NERelayManagerError;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos) {
    NERelayManagerErrorConfigurationInvalid = 1,
    NERelayManagerErrorConfigurationDisabled = 2,
    NERelayManagerErrorConfigurationStale = 3,
    NERelayManagerErrorConfigurationCannotBeRemoved = 4
};
#endif
#ifdef __OBJC__
extern NSString *const NERelayErrorDomain API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
#else
extern int *const NERelayErrorDomain API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) NERelayManagerClientError : NSInteger;
typedef enum NERelayManagerClientError NERelayManagerClientError;

enum API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos) NERelayManagerClientError : NSInteger {
    NERelayManagerClientErrorNone = 1,
    NERelayManagerClientErrorDNSFailed = 2,
    NERelayManagerClientErrorServerUnreachable = 3,
    NERelayManagerClientErrorServerDisconnected = 4,
    NERelayManagerClientErrorCertificateMissing = 5,
    NERelayManagerClientErrorCertificateInvalid = 6,
    NERelayManagerClientErrorCertificateExpired = 7,
    NERelayManagerClientErrorServerCertificateInvalid = 8,
    NERelayManagerClientErrorServerCertificateExpired = 9,
    NERelayManagerClientErrorOther = 10,
    NERelayManagerClientErrorPvDConfigurationTruncated = 11
};
#else
typedef NSInteger NERelayManagerClientError;

enum API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos) {
    NERelayManagerClientErrorNone = 1,
    NERelayManagerClientErrorDNSFailed = 2,
    NERelayManagerClientErrorServerUnreachable = 3,
    NERelayManagerClientErrorServerDisconnected = 4,
    NERelayManagerClientErrorCertificateMissing = 5,
    NERelayManagerClientErrorCertificateInvalid = 6,
    NERelayManagerClientErrorCertificateExpired = 7,
    NERelayManagerClientErrorServerCertificateInvalid = 8,
    NERelayManagerClientErrorServerCertificateExpired = 9,
    NERelayManagerClientErrorOther = 10,
    NERelayManagerClientErrorPvDConfigurationTruncated = 11
};
#endif
#ifdef __OBJC__
extern NSString *const NERelayClientErrorDomain API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos);
#else
extern int *const NERelayClientErrorDomain API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos);
#endif
#ifdef __OBJC__
extern NSString *const NERelayConfigurationDidChangeNotification API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
#else
extern int *const NERelayConfigurationDidChangeNotification API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
#endif
#ifdef __OBJC__

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface NERelayManager : NSObject
+ (nonnull NERelayManager *)sharedManager;
- (void)loadFromPreferencesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
- (void)removeFromPreferencesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
- (void)saveToPreferencesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
- (void)getLastClientErrors:(NSTimeInterval)seconds completionHandler:(nonnull void (^)(NSArray<NSError *> * _Nullable))completionHandler API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSString *localizedDescription;
@property (getter=isEnabled) BOOL enabled;
@property (getter=isUIToggleEnabled) BOOL UIToggleEnabled;
@property (getter=isDNSFailoverAllowed) BOOL allowDNSFailover API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos);
@property (strong, nullable) NSArray<NERelay *> *relays;
@property (copy, nullable) NSArray<NSString *> *matchDomains;
@property (copy, nullable) NSArray<NSString *> *matchFQDNs;
@property (copy, nullable) NSArray<NSString *> *excludedDomains;
@property (copy, nullable) NSArray<NSString *> *excludedFQDNs;
@property (copy, nullable) NSArray<NEOnDemandRule *> *onDemandRules;
+ (void)loadAllManagersFromPreferencesWithCompletionHandler:(nonnull void (^)(NSArray<NERelayManager *> * _Nonnull __strong, NSError * _Nullable))completionHandler;
@end

#endif

#ifdef __cplusplus
}
#endif
