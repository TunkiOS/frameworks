#pragma once
#include <os/availability.h>
#import <SensorKit/SRDeviceUsageCategories.h>
#import <Foundation/Foundation.h>

@class SRApplicationUsage;
@class SRNotificationUsage;
@class SRWebUsage;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRDeviceUsageReport : NSObject
@property (readonly) NSTimeInterval duration;
@property (readonly, copy) NSDictionary<SRDeviceUsageCategoryKey,NSArray<SRApplicationUsage *> *> * _Nonnull applicationUsageByCategory;
@property (readonly, copy) NSDictionary<SRDeviceUsageCategoryKey,NSArray<SRNotificationUsage *> *> * _Nonnull notificationUsageByCategory;
@property (readonly, copy) NSDictionary<SRDeviceUsageCategoryKey,NSArray<SRWebUsage *> *> * _Nonnull webUsageByCategory;
@property (readonly) NSInteger totalScreenWakes;
@property (readonly) NSInteger totalUnlocks;
@property (readonly) NSTimeInterval totalUnlockDuration;
@property (readonly, copy, nonatomic) NSString *version API_AVAILABLE(ios(16.4)) API_UNAVAILABLE(macos, tvos, watchos);
@end

enum __attribute__((enum_extensibility(open))) SRTextInputSessionType : NSInteger;
typedef enum SRTextInputSessionType SRTextInputSessionType;

enum API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos) SRTextInputSessionType : NSInteger {
    SRTextInputSessionTypeKeyboard = 1,
    SRTextInputSessionTypeThirdPartyKeyboard,
    SRTextInputSessionTypePencil,
    SRTextInputSessionTypeDictation
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRTextInputSession : NSObject
@property (readonly) NSTimeInterval duration;
@property (readonly) SRTextInputSessionType sessionType;
@property (readonly, copy) NSString *sessionIdentifier API_AVAILABLE(ios(16.4)) API_UNAVAILABLE(macos, tvos, watchos);
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRApplicationUsage : NSObject
@property (readonly, copy, nullable) NSString *bundleIdentifier;
@property (readonly) NSTimeInterval usageTime;
@property (readonly, copy) NSString *reportApplicationIdentifier API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly, copy) NSArray<SRTextInputSession *> *textInputSessions API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly, copy, nonatomic) NSArray<SRSupplementalCategory *> *supplementalCategories API_AVAILABLE(ios(16.4)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly, nonatomic) NSTimeInterval relativeStartTime API_AVAILABLE(ios(16.4)) API_UNAVAILABLE(macos, tvos, watchos);
@end

enum __attribute__((enum_extensibility(open))) SRNotificationEvent : NSInteger;
typedef enum SRNotificationEvent SRNotificationEvent;

enum API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos) SRNotificationEvent : NSInteger {
    SRNotificationEventUnknown,
    SRNotificationEventReceived,
    SRNotificationEventDefaultAction,
    SRNotificationEventSupplementaryAction,
    SRNotificationEventClear,
    SRNotificationEventNotificationCenterClearAll,
    SRNotificationEventRemoved,
    SRNotificationEventHide,
    SRNotificationEventLongLook,
    SRNotificationEventSilence,
    SRNotificationEventAppLaunch,
    SRNotificationEventExpired,
    SRNotificationEventBannerPulldown,
    SRNotificationEventTapCoalesce,
    SRNotificationEventDeduped,
    SRNotificationEventDeviceActivated,
    SRNotificationEventDeviceUnlocked
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRNotificationUsage : NSObject
@property (readonly, copy, nullable) NSString *bundleIdentifier;
@property (readonly) SRNotificationEvent event;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRWebUsage : NSObject
@property (readonly) NSTimeInterval totalUsageTime;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRMessagesUsageReport : NSObject
@property (readonly) NSTimeInterval duration;
@property (readonly) NSInteger totalOutgoingMessages;
@property (readonly) NSInteger totalIncomingMessages;
@property (readonly) NSInteger totalUniqueContacts;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRPhoneUsageReport : NSObject
@property (readonly) NSTimeInterval duration;
@property (readonly) NSInteger totalOutgoingCalls;
@property (readonly) NSInteger totalIncomingCalls;
@property (readonly) NSInteger totalUniqueContacts;
@property (readonly) NSTimeInterval totalPhoneCallDuration;
@end

#ifdef __cplusplus
}
#endif
