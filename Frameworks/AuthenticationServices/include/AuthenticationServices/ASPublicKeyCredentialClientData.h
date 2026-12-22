#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) ASPublicKeyCredentialClientDataCrossOriginValue : NSInteger;
typedef enum ASPublicKeyCredentialClientDataCrossOriginValue ASPublicKeyCredentialClientDataCrossOriginValue __attribute__((swift_private)) API_AVAILABLE(macos(13.5), macCatalyst(16.6), ios(17.4)) API_UNAVAILABLE(tvos, watchos);

enum ASPublicKeyCredentialClientDataCrossOriginValue : NSInteger {
    ASPublicKeyCredentialClientDataCrossOriginValueNotSet,
    ASPublicKeyCredentialClientDataCrossOriginValueCrossOrigin,
    ASPublicKeyCredentialClientDataCrossOriginValueSameOriginWithAncestors
};

__attribute__((swift_private)) __attribute__((visibility("default"))) API_AVAILABLE(macos(13.5), macCatalyst(16.6), ios(17.4)) API_UNAVAILABLE(tvos, watchos)
@interface ASPublicKeyCredentialClientData : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithChallenge:(nonnull NSData *)challenge origin:(nonnull NSString *)origin;
@property (nonatomic) NSData * _Nonnull challenge;
@property (nonatomic) NSString * _Nonnull origin;
@property (nonatomic, nullable) NSString *topOrigin;
@property (nonatomic) ASPublicKeyCredentialClientDataCrossOriginValue crossOrigin;
@end

#ifdef __cplusplus
}
#endif
