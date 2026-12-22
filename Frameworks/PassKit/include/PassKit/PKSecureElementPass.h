#pragma once
#include <os/availability.h>
#import <PassKit/PKPass.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) PKSecureElementPassActivationState : NSInteger;
typedef enum PKSecureElementPassActivationState PKSecureElementPassActivationState;

enum __attribute__((swift_name("PKSecureElementPass.PassActivationState"))) API_AVAILABLE(macos(11.0), ios(13.4), watchos(6.2)) PKSecureElementPassActivationState : NSInteger {
    PKSecureElementPassActivationStateActivated,
    PKSecureElementPassActivationStateRequiresActivation,
    PKSecureElementPassActivationStateActivating,
    PKSecureElementPassActivationStateSuspended,
    PKSecureElementPassActivationStateDeactivated
};

API_AVAILABLE(macos(11.0), ios(13.4), watchos(6.2))
@interface PKSecureElementPass : PKPass
@property (readonly, copy, nonatomic) NSString * _Nonnull primaryAccountIdentifier;
@property (readonly, copy, nonatomic) NSString * _Nonnull primaryAccountNumberSuffix;
@property (readonly, strong) NSString * _Nonnull deviceAccountIdentifier;
@property (readonly, strong) NSString * _Nonnull deviceAccountNumberSuffix;
@property (readonly, nonatomic) PKSecureElementPassActivationState passActivationState;
@property (readonly, getter=isProvisioningAvailable, nonatomic) BOOL provisioningAvailable API_AVAILABLE(ios(27.0), macos(27.0), watchos(27.0));
@property (readonly, copy, nonatomic, nullable) NSString *devicePassIdentifier;
@property (readonly, copy, nonatomic, nullable) NSString *pairedTerminalIdentifier;
@end

#ifdef __cplusplus
}
#endif
