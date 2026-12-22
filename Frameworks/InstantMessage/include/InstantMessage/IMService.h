#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class ABPerson;

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const IMServiceStatusChangedNotification API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
extern NSString *const IMMyStatusChangedNotification API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
extern NSString *const IMPersonStatusChangedNotification API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
extern NSString *const IMPersonInfoChangedNotification API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
extern NSString *const IMStatusImagesChangedAppearanceNotification API_DEPRECATED("No longer supported.", macos(10.5, 10.9));

enum {
    IMServiceStatusLoggedOut,
    IMServiceStatusDisconnected,
    IMServiceStatusLoggingOut,
    IMServiceStatusLoggingIn,
    IMServiceStatusLoggedIn
};
typedef NSUInteger IMServiceStatus API_DEPRECATED("No longer supported.", macos(10.5, 10.9));

enum {
    IMPersonStatusUnknown,
    IMPersonStatusOffline,
    IMPersonStatusIdle,
    IMPersonStatusAway,
    IMPersonStatusAvailable,
    IMPersonStatusNoStatus
};
typedef NSUInteger IMPersonStatus API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
NSComparisonResult IMComparePersonStatus(IMPersonStatus status, IMPersonStatus compareTo) API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
extern NSString *IMPersonServiceNameKey API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
extern NSString *IMPersonScreenNameKey API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
extern NSString *IMPersonStatusKey API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
extern NSString *IMPersonStatusMessageKey API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
extern NSString *IMPersonIdleSinceKey API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
extern NSString *IMPersonFirstNameKey API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
extern NSString *IMPersonLastNameKey API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
extern NSString *IMPersonEmailKey API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
extern NSString *IMPersonPictureDataKey API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
extern NSString *IMPersonAVBusyKey API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
extern NSString *IMPersonCapabilitiesKey API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
extern NSString *const IMCapabilityText API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
extern NSString *const IMCapabilityDirectIM API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
extern NSString *const IMCapabilityFileTransfer API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
extern NSString *const IMCapabilityFileSharing API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
extern NSString *const IMCapabilityAudioConference API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
extern NSString *const IMCapabilityVideoConference API_DEPRECATED("No longer supported.", macos(10.5, 10.9));

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.5, 10.9))
@interface IMService : NSObject
+ (NSString *)imageNameForStatus:(IMPersonStatus)status API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
+ (NSArray *)allServices API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
+ (IMService *)serviceWithName:(NSString *)name API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
+ (NSNotificationCenter *)notificationCenter API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
+ (IMPersonStatus)myStatus API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
+ (NSDate *)myIdleTime API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (NSString *)localizedName API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (NSString *)localizedShortName API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (NSString *)name API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (IMServiceStatus)status API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (NSDictionary *)infoForScreenName:(NSString *)screenName API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (NSArray *)infoForAllScreenNames API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (NSArray *)infoForPreferredScreenNames API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (NSArray *)peopleWithScreenName:(NSString *)screenName API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (NSArray *)screenNamesForPerson:(ABPerson *)person API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
@end

@interface IMService(NSDeprecatedMethods)
+ (NSURL *)imageURLForStatus:(IMPersonStatus)status API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
@end

#ifdef __cplusplus
}
#endif
