#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class UNNotificationAction;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) UNNotificationCategoryOptions : NSUInteger;
typedef enum UNNotificationCategoryOptions UNNotificationCategoryOptions;

/// How the notifications of a category behave.
enum API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos) UNNotificationCategoryOptions : NSUInteger {
    /// The program is told if one is put away.
    UNNotificationCategoryOptionCustomDismissAction = (1 << 0),
    /// They are shown in a car.
    UNNotificationCategoryOptionAllowInCarPlay API_UNAVAILABLE(macos) = (1 << 1),
    /// The title is shown even if the rest is hidden.
    UNNotificationCategoryOptionHiddenPreviewsShowTitle API_AVAILABLE(macos(10.14), ios(11.0)) API_UNAVAILABLE(watchos, tvos) = (1 << 2),
    /// The subtitle is shown even if the rest is hidden.
    UNNotificationCategoryOptionHiddenPreviewsShowSubtitle API_AVAILABLE(macos(10.14), ios(11.0)) API_UNAVAILABLE(watchos, tvos) = (1 << 3),
    /// They can be read aloud.
    UNNotificationCategoryOptionAllowAnnouncement API_DEPRECATED("No longer supported.", ios(13.0, 15.0), watchos(6.0, 7.0)) API_UNAVAILABLE(macos, tvos) = (1 << 4)
};
/// No options.
static const UNNotificationCategoryOptions UNNotificationCategoryOptionNone API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos) NS_SWIFT_UNAVAILABLE("Not available in Swift.") = (UNNotificationCategoryOptions)0;

/// A kind of notification, with its buttons.
API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos)
@interface UNNotificationCategory : NSObject <NSCopying, NSSecureCoding>
/// What notifications refer to it by.
@property (readonly, copy, atomic) NSString * _Nonnull identifier;
/// The buttons.
@property (readonly, copy, atomic) NSArray<UNNotificationAction *> * _Nonnull actions;
/// The intents that go with such notifications.
@property (readonly, copy, atomic) NSArray<NSString *> * _Nonnull intentIdentifiers;
/// How they behave.
@property (readonly, atomic) UNNotificationCategoryOptions options;
/// The text to show if the notification's own is hidden.
@property (readonly, copy, atomic) NSString *hiddenPreviewsBodyPlaceholder API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos);
/// How to sum up several of them.
@property (readonly, copy, atomic) NSString *categorySummaryFormat API_AVAILABLE(ios(12.0)) API_UNAVAILABLE(tvos, watchos);
/// Makes a category.
+ (nonnull instancetype)categoryWithIdentifier:(nonnull NSString *)identifier actions:(nonnull NSArray<UNNotificationAction *> *)actions intentIdentifiers:(nonnull NSArray<NSString *> *)intentIdentifiers options:(UNNotificationCategoryOptions)options;
/// Makes a category with a text for hidden notifications.
+ (nonnull instancetype)categoryWithIdentifier:(nonnull NSString *)identifier actions:(nonnull NSArray<UNNotificationAction *> *)actions intentIdentifiers:(nonnull NSArray<NSString *> *)intentIdentifiers hiddenPreviewsBodyPlaceholder:(nonnull NSString *)hiddenPreviewsBodyPlaceholder options:(UNNotificationCategoryOptions)options API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos);
/// Makes a category with a text for hidden notifications and one for several.
+ (nonnull instancetype)categoryWithIdentifier:(nonnull NSString *)identifier actions:(nonnull NSArray<UNNotificationAction *> *)actions intentIdentifiers:(nonnull NSArray<NSString *> *)intentIdentifiers hiddenPreviewsBodyPlaceholder:(nullable NSString *)hiddenPreviewsBodyPlaceholder categorySummaryFormat:(nullable NSString *)categorySummaryFormat options:(UNNotificationCategoryOptions)options API_AVAILABLE(ios(12.0)) API_UNAVAILABLE(watchos, tvos);
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
