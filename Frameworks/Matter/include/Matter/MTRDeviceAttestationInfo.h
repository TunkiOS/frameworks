#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRCertificates.h>
#import <Matter/MTRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRDeviceAttestationInfo : NSObject
@property (readonly, copy, nonatomic) NSData * _Nonnull challenge;
@property (readonly, copy, nonatomic) NSData * _Nonnull nonce;
@property (readonly, copy, nonatomic) MTRTLVBytes _Nonnull elementsTLV;
@property (readonly, copy, nonatomic) NSData * _Nonnull elementsSignature;
@property (readonly, copy, nonatomic) MTRCertificateDERBytes _Nonnull deviceAttestationCertificate;
@property (readonly, copy, nonatomic) MTRCertificateDERBytes _Nonnull productAttestationIntermediateCertificate;
@property (readonly, copy, nonatomic) NSData * _Nonnull certificationDeclaration;
@property (readonly, copy, nonatomic, nullable) NSData *firmwareInfo;
- (nonnull instancetype)initWithDeviceAttestationChallenge:(nonnull NSData *)challenge nonce:(nonnull NSData *)nonce elementsTLV:(nonnull MTRTLVBytes)elementsTLV elementsSignature:(nonnull NSData *)elementsSignature deviceAttestationCertificate:(nonnull MTRCertificateDERBytes)deviceAttestationCertificate productAttestationIntermediateCertificate:(nonnull MTRCertificateDERBytes)processAttestationIntermediateCertificate certificationDeclaration:(nonnull NSData *)certificationDeclaration firmwareInfo:(nonnull NSData *)firmwareInfo;
@end

__attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4))
@interface AttestationInfo : NSObject
@property (copy, nonatomic) NSData * _Nonnull challenge;
@property (copy, nonatomic) NSData * _Nonnull nonce;
@property (copy, nonatomic) NSData * _Nonnull elements;
@property (copy, nonatomic) NSData * _Nonnull elementsSignature;
@property (copy, nonatomic) NSData * _Nonnull dac;
@property (copy, nonatomic) NSData * _Nonnull pai;
@property (copy, nonatomic) NSData * _Nonnull certificationDeclaration;
@property (copy, nonatomic) NSData * _Nonnull firmwareInfo;
- (nonnull instancetype)initWithChallenge:(nonnull NSData *)challenge nonce:(nonnull NSData *)nonce elements:(nonnull NSData *)elements elementsSignature:(nonnull NSData *)elementsSignature dac:(nonnull NSData *)dac pai:(nonnull NSData *)pai certificationDeclaration:(nonnull NSData *)certificationDeclaration firmwareInfo:(nonnull NSData *)firmwareInfo;
@end

#ifdef __cplusplus
}
#endif
