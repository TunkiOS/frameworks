#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <StoreKit/StoreKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

/// An offer, signed by the developer.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(12.2, 18.0), tvos(12.2, 18.0), macos(10.14.4, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@interface SKPaymentDiscount : NSObject {
@private
    id _internal;
}
/// Makes an offer from its parts.
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier keyIdentifier:(nonnull NSString *)keyIdentifier nonce:(nonnull NSUUID *)nonce signature:(nonnull NSString *)signature timestamp:(nonnull NSNumber *)timestamp;
/// Which offer of the product it is.
@property (readonly, copy, nonatomic) NSString * _Nonnull identifier;
/// The key that it was signed with.
@property (readonly, copy, nonatomic) NSString * _Nonnull keyIdentifier;
/// What makes the signature different from all others.
@property (readonly, copy, nonatomic) NSUUID * _Nonnull nonce;
/// The signature.
@property (readonly, copy, nonatomic) NSString * _Nonnull signature;
/// When it was signed, in milliseconds.
@property (readonly, copy, nonatomic) NSNumber * _Nonnull timestamp;
@end

#ifdef __cplusplus
}
#endif
