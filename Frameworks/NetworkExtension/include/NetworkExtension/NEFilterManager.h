#pragma once
#include <os/availability.h>
#ifdef __OBJC__

@class NEFilterProviderConfiguration;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) NEFilterManagerError : NSInteger;
typedef enum NEFilterManagerError NEFilterManagerError;

enum API_AVAILABLE(macos(10.11), ios(8.0)) API_UNAVAILABLE(watchos, tvos) NEFilterManagerError : NSInteger {
    NEFilterManagerErrorConfigurationInvalid = 1,
    NEFilterManagerErrorConfigurationDisabled = 2,
    NEFilterManagerErrorConfigurationStale = 3,
    NEFilterManagerErrorConfigurationCannotBeRemoved = 4,
    NEFilterManagerErrorConfigurationPermissionDenied API_AVAILABLE(macos(10.15), ios(13.0)) API_UNAVAILABLE(watchos, tvos) = 5,
    NEFilterManagerErrorConfigurationInternalError API_AVAILABLE(macos(10.15), ios(13.0)) API_UNAVAILABLE(watchos, tvos) = 6
};
#else
typedef NSInteger NEFilterManagerError;

enum API_AVAILABLE(macos(10.11), ios(8.0)) API_UNAVAILABLE(watchos, tvos) {
    NEFilterManagerErrorConfigurationInvalid = 1,
    NEFilterManagerErrorConfigurationDisabled = 2,
    NEFilterManagerErrorConfigurationStale = 3,
    NEFilterManagerErrorConfigurationCannotBeRemoved = 4,
    NEFilterManagerErrorConfigurationPermissionDenied API_AVAILABLE(macos(10.15), ios(13.0)) API_UNAVAILABLE(watchos, tvos) = 5,
    NEFilterManagerErrorConfigurationInternalError API_AVAILABLE(macos(10.15), ios(13.0)) API_UNAVAILABLE(watchos, tvos) = 6
};
#endif
#ifdef __OBJC__
extern NSString *const _Nonnull NEFilterErrorDomain API_AVAILABLE(macos(10.11), ios(8.0)) API_UNAVAILABLE(watchos, tvos);
#else
extern int *const _Nonnull NEFilterErrorDomain API_AVAILABLE(macos(10.11), ios(8.0)) API_UNAVAILABLE(watchos, tvos);
#endif
#ifdef __OBJC__
extern NSString *const _Nonnull NEFilterConfigurationDidChangeNotification API_AVAILABLE(macos(10.11), ios(8.0)) API_UNAVAILABLE(watchos, tvos);
#else
extern int *const _Nonnull NEFilterConfigurationDidChangeNotification API_AVAILABLE(macos(10.11), ios(8.0)) API_UNAVAILABLE(watchos, tvos);
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) NEFilterManagerGrade : NSInteger;
typedef enum NEFilterManagerGrade NEFilterManagerGrade;

enum __attribute__((swift_name("NEFilterManager.Grade"))) API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos) NEFilterManagerGrade : NSInteger {
    NEFilterManagerGradeFirewall = 1,
    NEFilterManagerGradeInspector = 2
};
#else
typedef NSInteger NEFilterManagerGrade;

enum __attribute__((swift_name("NEFilterManager.Grade"))) API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos) {
    NEFilterManagerGradeFirewall = 1,
    NEFilterManagerGradeInspector = 2
};
#endif
#ifdef __OBJC__

API_AVAILABLE(macos(10.11), ios(8.0)) API_UNAVAILABLE(watchos, tvos)
@interface NEFilterManager : NSObject
+ (nonnull NEFilterManager *)sharedManager API_AVAILABLE(macos(10.11), ios(8.0)) API_UNAVAILABLE(watchos, tvos);
- (void)loadFromPreferencesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.11), ios(8.0)) API_UNAVAILABLE(watchos, tvos);
- (void)removeFromPreferencesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.11), ios(8.0)) API_UNAVAILABLE(watchos, tvos);
- (void)saveToPreferencesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.11), ios(8.0)) API_UNAVAILABLE(watchos, tvos);
@property (copy, nullable) NSString *localizedDescription API_AVAILABLE(ios(8.0), macos(10.11)) API_UNAVAILABLE(tvos, watchos);
@property (strong, nullable) NEFilterProviderConfiguration *providerConfiguration API_AVAILABLE(ios(9.0), macos(10.11)) API_UNAVAILABLE(tvos, watchos);
@property (getter=isEnabled) BOOL enabled API_AVAILABLE(ios(8.0), macos(10.11)) API_UNAVAILABLE(tvos, watchos);
@property NEFilterManagerGrade grade API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos);
@property (assign) BOOL disableEncryptedDNSSettings API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos);
@end

#endif

#ifdef __cplusplus
}
#endif
