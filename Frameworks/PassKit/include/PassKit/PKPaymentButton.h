#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <AppKit/AppKit.h>
#import <PassKit/PKConstants.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0), ios(8.3))
@interface PKPaymentButton : NSButton
+ (nonnull instancetype)buttonWithType:(PKPaymentButtonType)buttonType style:(PKPaymentButtonStyle)buttonStyle;
- (nonnull instancetype)initWithPaymentButtonType:(PKPaymentButtonType)type paymentButtonStyle:(PKPaymentButtonStyle)style API_AVAILABLE(macos(11.0), ios(9.0)) __attribute__((objc_designated_initializer));
+ (nonnull instancetype)buttonWithType:(PKPaymentButtonType)buttonType style:(PKPaymentButtonStyle)buttonStyle disableCardArt:(BOOL)disableCardArt API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nonnull instancetype)initWithPaymentButtonType:(PKPaymentButtonType)type paymentButtonStyle:(PKPaymentButtonStyle)style disableCardArt:(BOOL)disableCardArt API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos) __attribute__((swift_name("init(type:style:disableCardArt:)")));
@property (assign, nonatomic) CGFloat cornerRadius API_AVAILABLE(ios(12.0), macos(11.0));
@end

#ifdef __cplusplus
}
#endif
