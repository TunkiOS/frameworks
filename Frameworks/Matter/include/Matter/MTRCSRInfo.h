#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRCommandPayloadsObjc.h>
#import <Matter/MTRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTROperationalCSRInfo : NSObject
@property (readonly, copy, nonatomic) MTRCSRDERBytes _Nonnull csr;
@property (readonly, copy, nonatomic) NSData * _Nonnull csrNonce;
@property (readonly, copy, nonatomic) MTRTLVBytes _Nonnull csrElementsTLV;
@property (readonly, copy, nonatomic) NSData * _Nonnull attestationSignature;
- (nonnull instancetype)initWithCSR:(nonnull MTRCSRDERBytes)csr csrNonce:(nonnull NSData *)csrNonce csrElementsTLV:(nonnull MTRTLVBytes)csrElementsTLV attestationSignature:(nonnull NSData *)attestationSignature __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.4, 17.0), macos(13.3, 14.0), watchos(9.4, 10.0), tvos(16.4, 17.0));
- (nullable instancetype)initWithCSRNonce:(nonnull NSData *)csrNonce csrElementsTLV:(nonnull MTRTLVBytes)csrElementsTLV attestationSignature:(nonnull NSData *)attestationSignature __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
- (nullable instancetype)initWithCSRElementsTLV:(nonnull MTRTLVBytes)csrElementsTLV attestationSignature:(nonnull NSData *)attestationSignature __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
- (nullable instancetype)initWithCSRResponseParams:(nonnull MTROperationalCredentialsClusterCSRResponseParams *)responseParams __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface CSRInfo : NSObject
@property (copy, nonatomic) NSData * _Nonnull nonce;
@property (copy, nonatomic) NSData * _Nonnull elements;
@property (copy, nonatomic) NSData * _Nonnull elementsSignature;
@property (copy, nonatomic) NSData * _Nonnull csr;
- (nonnull instancetype)initWithNonce:(nonnull NSData *)nonce elements:(nonnull NSData *)elements elementsSignature:(nonnull NSData *)elementsSignature csr:(nonnull NSData *)csr;
@end

#ifdef __cplusplus
}
#endif
