#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class UNNotificationActionIcon;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) UNNotificationActionOptions : NSUInteger;
typedef enum UNNotificationActionOptions UNNotificationActionOptions;

/// How an action behaves.
enum API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos) UNNotificationActionOptions : NSUInteger {
    /// The device has to be unlocked first.
    UNNotificationActionOptionAuthenticationRequired = (1 << 0),
    /// It is shown as one that deletes something.
    UNNotificationActionOptionDestructive = (1 << 1),
    /// It opens the program.
    UNNotificationActionOptionForeground = (1 << 2)
};
/// No options.
static const UNNotificationActionOptions UNNotificationActionOptionNone API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos) NS_SWIFT_UNAVAILABLE("Not available in Swift.") = (UNNotificationActionOptions)0;

/// A button of a notification.
API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos)
@interface UNNotificationAction : NSObject <NSCopying, NSSecureCoding>
/// What the program knows it by.
@property (readonly, copy, atomic) NSString * _Nonnull identifier;
/// The text on the button.
@property (readonly, copy, atomic) NSString * _Nonnull title;
/// How it behaves.
@property (readonly, atomic) UNNotificationActionOptions options;
/// The image next to the text.
@property (readonly, copy, atomic, nullable) UNNotificationActionIcon *icon API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
/// Makes a button.
+ (nonnull instancetype)actionWithIdentifier:(nonnull NSString *)identifier title:(nonnull NSString *)title options:(UNNotificationActionOptions)options;
/// Makes a button with an image.
+ (nonnull instancetype)actionWithIdentifier:(nonnull NSString *)identifier title:(nonnull NSString *)title options:(UNNotificationActionOptions)options icon:(nullable UNNotificationActionIcon *)icon API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0));
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
@end

/// A button that asks for text.
API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos)
@interface UNTextInputNotificationAction : UNNotificationAction
/// Makes a button that asks for text.
+ (nonnull instancetype)actionWithIdentifier:(nonnull NSString *)identifier title:(nonnull NSString *)title options:(UNNotificationActionOptions)options textInputButtonTitle:(nonnull NSString *)textInputButtonTitle textInputPlaceholder:(nonnull NSString *)textInputPlaceholder;
/// Makes a button with an image that asks for text.
+ (nonnull instancetype)actionWithIdentifier:(nonnull NSString *)identifier title:(nonnull NSString *)title options:(UNNotificationActionOptions)options icon:(nullable UNNotificationActionIcon *)icon textInputButtonTitle:(nonnull NSString *)textInputButtonTitle textInputPlaceholder:(nonnull NSString *)textInputPlaceholder API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0));
/// The text on the button that sends what was typed.
@property (readonly, copy, atomic) NSString * _Nonnull textInputButtonTitle;
/// The text to show before anything is typed.
@property (readonly, copy, atomic) NSString * _Nonnull textInputPlaceholder;
@end

#ifdef __cplusplus
}
#endif
