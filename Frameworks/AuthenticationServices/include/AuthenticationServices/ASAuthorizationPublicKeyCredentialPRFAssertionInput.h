#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos) __attribute__((swift_private))
@interface ASAuthorizationPublicKeyCredentialPRFAssertionInputValues : NSObject
- (nonnull instancetype)initWithSaltInput1:(nonnull NSData *)saltInput1 saltInput2:(nullable NSData *)saltInput2;
@property (readonly, nonatomic) NSData * _Nonnull saltInput1;
@property (readonly, nonatomic, nullable) NSData *saltInput2;
@end

API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos) __attribute__((swift_private))
@interface ASAuthorizationPublicKeyCredentialPRFAssertionInput : NSObject
- (nonnull instancetype)initWithInputValues:(nullable ASAuthorizationPublicKeyCredentialPRFAssertionInputValues *)inputValues perCredentialInputValues:(nullable NSDictionary<NSData *,ASAuthorizationPublicKeyCredentialPRFAssertionInputValues *> *)perCredentialInputValues;
@property (readonly, nonatomic, nullable) ASAuthorizationPublicKeyCredentialPRFAssertionInputValues *inputValues;
@property (readonly, nonatomic, nullable) NSDictionary<NSData *,ASAuthorizationPublicKeyCredentialPRFAssertionInputValues *> *perCredentialInputValues;
@end

#ifdef __cplusplus
}
#endif
