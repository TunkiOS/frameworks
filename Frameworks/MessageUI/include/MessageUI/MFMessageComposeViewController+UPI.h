#import <MessageUI/MFMessageComposeViewController.h>

NS_ASSUME_NONNULL_BEGIN

/// Messages that verify a device for payments in India.
@interface MFMessageComposeViewController (UPI)
/// Sets what is told whether the message with the code was sent. It never is here.
- (void)setUPIVerificationCodeSendCompletion:(void (^)(BOOL didSend))completion NS_SWIFT_DISABLE_ASYNC API_AVAILABLE(ios(17.0));
@end

NS_ASSUME_NONNULL_END
