#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class UNNotificationAction;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) UNNotificationCategoryOptions : NSUInteger;
typedef enum UNNotificationCategoryOptions UNNotificationCategoryOptions;

enum API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos) UNNotificationCategoryOptions : NSUInteger {
    UNNotificationCategoryOptionCustomDismissAction = (1 << 0),
    UNNotificationCategoryOptionAllowInCarPlay API_UNAVAILABLE(macos) = (1 << 1),
    UNNotificationCategoryOptionHiddenPreviewsShowTitle API_AVAILABLE(macos(10.14), ios(11.0)) API_UNAVAILABLE(watchos, tvos) = (1 << 2),
    UNNotificationCategoryOptionHiddenPreviewsShowSubtitle API_AVAILABLE(macos(10.14), ios(11.0)) API_UNAVAILABLE(watchos, tvos) = (1 << 3),
    UNNotificationCategoryOptionAllowAnnouncement API_DEPRECATED("No longer supported.", ios(13.0, 15.0), watchos(6.0, 7.0)) API_UNAVAILABLE(macos, tvos) = (1 << 4)
};
static const UNNotificationCategoryOptions UNNotificationCategoryOptionNone API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos) NS_SWIFT_UNAVAILABLE("Not available in Swift.") = 0;

API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos)
@interface UNNotificationCategory : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, atomic) NSString * _Nonnull identifier;
@property (readonly, copy, atomic) NSArray<UNNotificationAction *> * _Nonnull actions;
@property (readonly, copy, atomic) NSArray<NSString *> * _Nonnull intentIdentifiers;
@property (readonly, atomic) UNNotificationCategoryOptions options;
@property (readonly, copy, atomic) NSString *hiddenPreviewsBodyPlaceholder API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, copy, atomic) NSString *categorySummaryFormat API_AVAILABLE(ios(12.0)) API_UNAVAILABLE(tvos, watchos);
+ (nonnull instancetype)categoryWithIdentifier:(nonnull NSString *)identifier actions:(nonnull NSArray<UNNotificationAction *> *)actions intentIdentifiers:(nonnull NSArray<NSString *> *)intentIdentifiers options:(UNNotificationCategoryOptions)options;
+ (nonnull instancetype)categoryWithIdentifier:(nonnull NSString *)identifier actions:(nonnull NSArray<UNNotificationAction *> *)actions intentIdentifiers:(nonnull NSArray<NSString *> *)intentIdentifiers hiddenPreviewsBodyPlaceholder:(nonnull NSString *)hiddenPreviewsBodyPlaceholder options:(UNNotificationCategoryOptions)options API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos);
+ (nonnull instancetype)categoryWithIdentifier:(nonnull NSString *)identifier actions:(nonnull NSArray<UNNotificationAction *> *)actions intentIdentifiers:(nonnull NSArray<NSString *> *)intentIdentifiers hiddenPreviewsBodyPlaceholder:(nullable NSString *)hiddenPreviewsBodyPlaceholder categorySummaryFormat:(nullable NSString *)categorySummaryFormat options:(UNNotificationCategoryOptions)options API_AVAILABLE(ios(12.0)) API_UNAVAILABLE(watchos, tvos);
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
