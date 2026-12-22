#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <StoreKit/StoreKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(12.2, 18.0), tvos(12.2, 18.0), macos(10.14.4, 15.0), watchos(6.2, 11.0), visionos(1.0, 2.0))
@interface SKPaymentDiscount : NSObject {
@private
    id _internal;
}
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier keyIdentifier:(nonnull NSString *)keyIdentifier nonce:(nonnull NSUUID *)nonce signature:(nonnull NSString *)signature timestamp:(nonnull NSNumber *)timestamp;
@property (readonly, copy, nonatomic) NSString * _Nonnull identifier;
@property (readonly, copy, nonatomic) NSString * _Nonnull keyIdentifier;
@property (readonly, copy, nonatomic) NSUUID * _Nonnull nonce;
@property (readonly, copy, nonatomic) NSString * _Nonnull signature;
@property (readonly, copy, nonatomic) NSNumber * _Nonnull timestamp;
@end

#ifdef __cplusplus
}
#endif
