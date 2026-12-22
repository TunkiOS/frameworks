#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) ASAuthorizationAppleIDButtonType : NSInteger;
typedef enum ASAuthorizationAppleIDButtonType ASAuthorizationAppleIDButtonType;

enum __attribute__((swift_name("ASAuthorizationAppleIDButton.ButtonType"))) API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos) ASAuthorizationAppleIDButtonType : NSInteger {
    ASAuthorizationAppleIDButtonTypeSignIn,
    ASAuthorizationAppleIDButtonTypeContinue,
    ASAuthorizationAppleIDButtonTypeSignUp API_AVAILABLE(ios(13.2), macos(10.15.1), tvos(13.1)) API_UNAVAILABLE(watchos),
    ASAuthorizationAppleIDButtonTypeDefault = ASAuthorizationAppleIDButtonTypeSignIn
};
enum __attribute__((enum_extensibility(open))) ASAuthorizationAppleIDButtonStyle : NSInteger;
typedef enum ASAuthorizationAppleIDButtonStyle ASAuthorizationAppleIDButtonStyle;

enum __attribute__((swift_name("ASAuthorizationAppleIDButton.Style"))) API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos) ASAuthorizationAppleIDButtonStyle : NSInteger {
    ASAuthorizationAppleIDButtonStyleWhite,
    ASAuthorizationAppleIDButtonStyleWhiteOutline,
    ASAuthorizationAppleIDButtonStyleBlack
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos)
@interface ASAuthorizationAppleIDButton : NSControl <NSAccessibilityButton>
+ (nonnull instancetype)buttonWithType:(ASAuthorizationAppleIDButtonType)type style:(ASAuthorizationAppleIDButtonStyle)style;
- (nonnull instancetype)initWithAuthorizationButtonType:(ASAuthorizationAppleIDButtonType)type authorizationButtonStyle:(ASAuthorizationAppleIDButtonStyle)style __attribute__((objc_designated_initializer));
@property (assign, nonatomic) CGFloat cornerRadius API_UNAVAILABLE(tvos);
@end

#ifdef __cplusplus
}
#endif
