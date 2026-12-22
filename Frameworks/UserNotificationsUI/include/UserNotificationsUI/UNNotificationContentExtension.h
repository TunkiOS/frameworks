#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <AppKit/AppKit.h>

@class UNNotification;
@class UNNotificationAction;
@class UNNotificationResponse;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) UNNotificationContentExtensionMediaPlayPauseButtonType : NSUInteger;
typedef enum UNNotificationContentExtensionMediaPlayPauseButtonType UNNotificationContentExtensionMediaPlayPauseButtonType;

enum API_AVAILABLE(ios(10.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(watchos, tvos) UNNotificationContentExtensionMediaPlayPauseButtonType : NSUInteger {
    UNNotificationContentExtensionMediaPlayPauseButtonTypeNone,
    UNNotificationContentExtensionMediaPlayPauseButtonTypeDefault,
    UNNotificationContentExtensionMediaPlayPauseButtonTypeOverlay
};
enum __attribute__((enum_extensibility(open))) UNNotificationContentExtensionResponseOption : NSUInteger;
typedef enum UNNotificationContentExtensionResponseOption UNNotificationContentExtensionResponseOption;

enum API_AVAILABLE(ios(10.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(watchos, tvos) UNNotificationContentExtensionResponseOption : NSUInteger {
    UNNotificationContentExtensionResponseOptionDoNotDismiss,
    UNNotificationContentExtensionResponseOptionDismiss,
    UNNotificationContentExtensionResponseOptionDismissAndForwardAction
};

API_AVAILABLE(ios(10.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos)
@protocol UNNotificationContentExtension <NSObject>
- (void)didReceiveNotification:(nonnull UNNotification *)notification __attribute__((swift_attr("@MainActor")));
@optional
- (void)didReceiveNotificationResponse:(nonnull UNNotificationResponse *)response completionHandler:(nonnull void (^)(UNNotificationContentExtensionResponseOption))completion;
@property (readonly, assign, nonatomic) UNNotificationContentExtensionMediaPlayPauseButtonType mediaPlayPauseButtonType;
@property (readonly, assign, nonatomic) CGRect mediaPlayPauseButtonFrame;
@property (readonly, copy, nonatomic) NSColor * _Nonnull mediaPlayPauseButtonTintColor;
- (void)mediaPlay;
- (void)mediaPause;
@end

@interface NSExtensionContext(UNNotificationContentExtension)
@property (copy, nonatomic) NSArray<UNNotificationAction *> * _Nonnull notificationActions API_AVAILABLE(ios(12.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
- (void)performNotificationDefaultAction API_AVAILABLE(ios(12.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(watchos, tvos);
- (void)dismissNotificationContentExtension API_AVAILABLE(ios(12.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(watchos, tvos);
- (void)mediaPlayingStarted API_AVAILABLE(ios(10.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(watchos, tvos);
- (void)mediaPlayingPaused API_AVAILABLE(ios(10.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(watchos, tvos);
@end

#ifdef __cplusplus
}
#endif
