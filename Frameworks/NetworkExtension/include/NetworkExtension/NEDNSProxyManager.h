#pragma once
#include <os/availability.h>
#ifdef __OBJC__

@class NEDNSProxyProviderProtocol;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) NEDNSProxyManagerError : NSInteger;
typedef enum NEDNSProxyManagerError NEDNSProxyManagerError;

enum API_AVAILABLE(macos(10.15), ios(11.0)) API_UNAVAILABLE(watchos, tvos) NEDNSProxyManagerError : NSInteger {
    NEDNSProxyManagerErrorConfigurationInvalid = 1,
    NEDNSProxyManagerErrorConfigurationDisabled = 2,
    NEDNSProxyManagerErrorConfigurationStale = 3,
    NEDNSProxyManagerErrorConfigurationCannotBeRemoved = 4
};
#else
typedef NSInteger NEDNSProxyManagerError;

enum API_AVAILABLE(macos(10.15), ios(11.0)) API_UNAVAILABLE(watchos, tvos) {
    NEDNSProxyManagerErrorConfigurationInvalid = 1,
    NEDNSProxyManagerErrorConfigurationDisabled = 2,
    NEDNSProxyManagerErrorConfigurationStale = 3,
    NEDNSProxyManagerErrorConfigurationCannotBeRemoved = 4
};
#endif
#ifdef __OBJC__
extern NSString *const _Nonnull NEDNSProxyErrorDomain API_AVAILABLE(macos(10.15), ios(11.0)) API_UNAVAILABLE(watchos, tvos);
#else
extern int *const _Nonnull NEDNSProxyErrorDomain API_AVAILABLE(macos(10.15), ios(11.0)) API_UNAVAILABLE(watchos, tvos);
#endif
#ifdef __OBJC__
extern NSString *const _Nonnull NEDNSProxyConfigurationDidChangeNotification API_AVAILABLE(macos(10.15), ios(11.0)) API_UNAVAILABLE(watchos, tvos);
#else
extern int *const _Nonnull NEDNSProxyConfigurationDidChangeNotification API_AVAILABLE(macos(10.15), ios(11.0)) API_UNAVAILABLE(watchos, tvos);
#endif
#ifdef __OBJC__

API_AVAILABLE(macos(10.15), ios(11.0)) API_UNAVAILABLE(watchos, tvos)
@interface NEDNSProxyManager : NSObject
+ (nonnull NEDNSProxyManager *)sharedManager API_AVAILABLE(macos(10.15), ios(11.0)) API_UNAVAILABLE(watchos, tvos);
- (void)loadFromPreferencesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.15), ios(11.0)) API_UNAVAILABLE(watchos, tvos);
- (void)removeFromPreferencesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.15), ios(11.0)) API_UNAVAILABLE(watchos, tvos);
- (void)saveToPreferencesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.15), ios(11.0)) API_UNAVAILABLE(watchos, tvos);
@property (copy, nullable) NSString *localizedDescription API_AVAILABLE(ios(11.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos);
@property (strong, nullable) NEDNSProxyProviderProtocol *providerProtocol API_AVAILABLE(ios(11.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos);
@property (getter=isEnabled) BOOL enabled API_AVAILABLE(ios(11.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos);
@end

#endif

#ifdef __cplusplus
}
#endif
