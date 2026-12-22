#pragma once
#include <os/availability.h>
#import <PassKit/PKSecureElementPass.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) PKPaymentPassActivationState : NSUInteger;
typedef enum PKPaymentPassActivationState PKPaymentPassActivationState;

enum API_DEPRECATED("No longer supported.", macos(11.0, 100000), ios(8.0, 100000), watchos(3.0, 100000)) PKPaymentPassActivationState : NSUInteger {
    PKPaymentPassActivationStateActivated,
    PKPaymentPassActivationStateRequiresActivation,
    PKPaymentPassActivationStateActivating,
    PKPaymentPassActivationStateSuspended,
    PKPaymentPassActivationStateDeactivated
};

API_AVAILABLE(macos(11.0), ios(8.0), watchos(3.0))
@interface PKPaymentPass : PKSecureElementPass
@property (readonly, nonatomic) PKPaymentPassActivationState activationState API_DEPRECATED("No longer supported.", ios(8.0, 100000.0), macos(11.0, 100000.0), watchos(3.0, 100000.0));
@end

#ifdef __cplusplus
}
#endif
