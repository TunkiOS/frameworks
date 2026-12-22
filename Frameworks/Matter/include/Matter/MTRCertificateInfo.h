#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRCertificates.h>
#import <Matter/MTRDefines.h>

@class MTRDistinguishedNameInfo;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRCertificateInfo : NSObject <NSCopying>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithTLVBytes:(nonnull MTRCertificateTLVBytes)bytes;
@property (readonly, retain) MTRDistinguishedNameInfo * _Nonnull issuer;
@property (readonly, retain) MTRDistinguishedNameInfo * _Nonnull subject;
@property (readonly, retain) NSDate * _Nonnull notBefore;
@property (readonly, retain) NSDate * _Nonnull notAfter;
@property (readonly, retain, nullable) NSData *publicKeyData API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRDistinguishedNameInfo : NSObject <NSCopying>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nullable) NSNumber *nodeID;
@property (readonly, nullable) NSNumber *fabricID;
@property (readonly, nullable) NSNumber *rootCACertificateID;
@property (readonly, nullable) NSNumber *intermediateCACertificateID;
@property (readonly) NSSet<NSNumber *> * _Nonnull caseAuthenticatedTags;
@end

#ifdef __cplusplus
}
#endif
