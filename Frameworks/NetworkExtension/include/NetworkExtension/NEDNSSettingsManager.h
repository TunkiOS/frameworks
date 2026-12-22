#pragma once
#include <os/availability.h>
#ifdef __OBJC__

@class NEDNSSettings;
@class NEOnDemandRule;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) NEDNSSettingsManagerError : NSInteger;
typedef enum NEDNSSettingsManagerError NEDNSSettingsManagerError;

enum API_AVAILABLE(macos(11.0), ios(14.0)) API_UNAVAILABLE(watchos, tvos) NEDNSSettingsManagerError : NSInteger {
    NEDNSSettingsManagerErrorConfigurationInvalid = 1,
    NEDNSSettingsManagerErrorConfigurationDisabled = 2,
    NEDNSSettingsManagerErrorConfigurationStale = 3,
    NEDNSSettingsManagerErrorConfigurationCannotBeRemoved = 4
};
#else
typedef NSInteger NEDNSSettingsManagerError;

enum API_AVAILABLE(macos(11.0), ios(14.0)) API_UNAVAILABLE(watchos, tvos) {
    NEDNSSettingsManagerErrorConfigurationInvalid = 1,
    NEDNSSettingsManagerErrorConfigurationDisabled = 2,
    NEDNSSettingsManagerErrorConfigurationStale = 3,
    NEDNSSettingsManagerErrorConfigurationCannotBeRemoved = 4
};
#endif
#ifdef __OBJC__
extern NSString *const _Nonnull NEDNSSettingsErrorDomain API_AVAILABLE(macos(11.0), ios(14.0)) API_UNAVAILABLE(watchos, tvos);
#else
extern int *const _Nonnull NEDNSSettingsErrorDomain API_AVAILABLE(macos(11.0), ios(14.0)) API_UNAVAILABLE(watchos, tvos);
#endif
#ifdef __OBJC__
extern NSString *const _Nonnull NEDNSSettingsConfigurationDidChangeNotification API_AVAILABLE(macos(11.0), ios(14.0)) API_UNAVAILABLE(watchos, tvos);
#else
extern int *const _Nonnull NEDNSSettingsConfigurationDidChangeNotification API_AVAILABLE(macos(11.0), ios(14.0)) API_UNAVAILABLE(watchos, tvos);
#endif
#ifdef __OBJC__

API_AVAILABLE(macos(11.0), ios(14.0)) API_UNAVAILABLE(watchos, tvos)
@interface NEDNSSettingsManager : NSObject
+ (nonnull NEDNSSettingsManager *)sharedManager API_AVAILABLE(macos(11.0), ios(14.0)) API_UNAVAILABLE(watchos, tvos);
- (void)loadFromPreferencesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(11.0), ios(14.0)) API_UNAVAILABLE(watchos, tvos);
- (void)removeFromPreferencesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(11.0), ios(14.0)) API_UNAVAILABLE(watchos, tvos);
- (void)saveToPreferencesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(11.0), ios(14.0)) API_UNAVAILABLE(watchos, tvos);
@property (copy, nullable) NSString *localizedDescription API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
@property (strong, nullable) NEDNSSettings *dnsSettings API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nullable) NSArray<NEOnDemandRule *> *onDemandRules API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, getter=isEnabled) BOOL enabled API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
@end

#endif

#ifdef __cplusplus
}
#endif
