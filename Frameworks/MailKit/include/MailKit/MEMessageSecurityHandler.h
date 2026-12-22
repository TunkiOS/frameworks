#pragma once
#include <os/availability.h>
#import <MailKit/MEMessageDecoder.h>
#import <MailKit/MEMessageEncoder.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const NSErrorDomain MEMessageSecurityErrorDomain API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, macCatalyst, tvos);
enum MEMessageSecurityErrorCode : NSInteger;
typedef enum MEMessageSecurityErrorCode MEMessageSecurityErrorCode;

enum __attribute__((ns_error_domain(MEMessageSecurityErrorDomain))) API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, macCatalyst, tvos) MEMessageSecurityErrorCode : NSInteger {
    MEMessageSecurityEncodingError = 0,
    MEMessageSecurityDecodingError = 1
};

API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos)
@protocol MEMessageSecurityHandler <MEMessageEncoder, MEMessageDecoder>
- (nullable MEExtensionViewController *)extensionViewControllerForMessageSigners:(nonnull NSArray<MEMessageSigner *> *)messageSigners __attribute__((swift_name("extensionViewController(signers:)")));
- (nullable MEExtensionViewController *)extensionViewControllerForMessageContext:(nonnull NSData *)context __attribute__((swift_name("extensionViewController(messageContext:)")));
- (void)primaryActionClickedForMessageContext:(nonnull NSData *)context completionHandler:(nonnull void (^)(MEExtensionViewController * _Nullable))completionHandler;
@end

#ifdef __cplusplus
}
#endif
