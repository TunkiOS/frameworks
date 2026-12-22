#pragma once
#include <os/availability.h>
#import <PassKit/PKBarcodeEventMetadataRequest.h>

typedef void (^PKInformationRequestCompletionBlock)(PKBarcodeEventMetadataResponse * _Nonnull);
typedef void (^PKSignatureRequestCompletionBlock)(PKBarcodeEventSignatureResponse * _Nonnull);

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), watchos(7.0))
@interface PKPaymentInformationEventExtension : NSObject
@end

@protocol PKPaymentInformationRequestHandling
- (void)handleInformationRequest:(nonnull PKBarcodeEventMetadataRequest *)infoRequest completion:(nonnull PKInformationRequestCompletionBlock)completion;
- (void)handleSignatureRequest:(nonnull PKBarcodeEventSignatureRequest *)signatureRequest completion:(nonnull PKSignatureRequestCompletionBlock)completion;
- (void)handleConfigurationRequest:(nonnull PKBarcodeEventConfigurationRequest *)configurationRequest completion:(nonnull void (^)(void))completion;
@end

#ifdef __cplusplus
}
#endif
