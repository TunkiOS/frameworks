#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Cocoa/Cocoa.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) BCChatButtonStyle : NSInteger;
typedef enum BCChatButtonStyle BCChatButtonStyle;

enum __attribute__((swift_name("BCChatButton.Style"))) API_DEPRECATED("No longer supported.", macos(10.13.4, 13.0), ios(11.3, 16.1)) BCChatButtonStyle : NSInteger {
    BCChatButtonStyleLight = 0,
    BCChatButtonStyleDark
};

API_DEPRECATED("No longer supported.", macos(10.13.4, 13.0), ios(11.3, 16.1))
@interface BCChatButton : NSControl
- (nonnull instancetype)initWithStyle:(BCChatButtonStyle)style __attribute__((objc_designated_initializer)) API_DEPRECATED("No longer supported.", macos(10.13.4, 13.0), ios(11.3, 16.1));
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder __attribute__((objc_designated_initializer)) API_DEPRECATED("No longer supported.", macos(10.13.4, 13.0), ios(11.3, 16.1));
@end

#ifdef __cplusplus
}
#endif
