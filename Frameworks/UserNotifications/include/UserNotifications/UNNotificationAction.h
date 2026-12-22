#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class UNNotificationActionIcon;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) UNNotificationActionOptions : NSUInteger;
typedef enum UNNotificationActionOptions UNNotificationActionOptions;

enum API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos) UNNotificationActionOptions : NSUInteger {
    UNNotificationActionOptionAuthenticationRequired = (1 << 0),
    UNNotificationActionOptionDestructive = (1 << 1),
    UNNotificationActionOptionForeground = (1 << 2)
};
static const UNNotificationActionOptions UNNotificationActionOptionNone API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos) NS_SWIFT_UNAVAILABLE("Not available in Swift.") = 0;

API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos)
@interface UNNotificationAction : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, atomic) NSString * _Nonnull identifier;
@property (readonly, copy, atomic) NSString * _Nonnull title;
@property (readonly, atomic) UNNotificationActionOptions options;
@property (readonly, copy, atomic, nullable) UNNotificationActionIcon *icon API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
+ (nonnull instancetype)actionWithIdentifier:(nonnull NSString *)identifier title:(nonnull NSString *)title options:(UNNotificationActionOptions)options;
+ (nonnull instancetype)actionWithIdentifier:(nonnull NSString *)identifier title:(nonnull NSString *)title options:(UNNotificationActionOptions)options icon:(nullable UNNotificationActionIcon *)icon API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos)
@interface UNTextInputNotificationAction : UNNotificationAction
+ (nonnull instancetype)actionWithIdentifier:(nonnull NSString *)identifier title:(nonnull NSString *)title options:(UNNotificationActionOptions)options textInputButtonTitle:(nonnull NSString *)textInputButtonTitle textInputPlaceholder:(nonnull NSString *)textInputPlaceholder;
+ (nonnull instancetype)actionWithIdentifier:(nonnull NSString *)identifier title:(nonnull NSString *)title options:(UNNotificationActionOptions)options icon:(nullable UNNotificationActionIcon *)icon textInputButtonTitle:(nonnull NSString *)textInputButtonTitle textInputPlaceholder:(nonnull NSString *)textInputPlaceholder API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0));
@property (readonly, copy, atomic) NSString * _Nonnull textInputButtonTitle;
@property (readonly, copy, atomic) NSString * _Nonnull textInputPlaceholder;
@end

#ifdef __cplusplus
}
#endif
