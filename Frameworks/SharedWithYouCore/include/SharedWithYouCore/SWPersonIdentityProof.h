#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>
#import <SharedWithYouCore/SWDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0)) __attribute__((swift_name("SWPerson.IdentityProof"))) __attribute__((visibility("default")))
@interface SWPersonIdentityProof : NSObject <NSSecureCoding, NSCopying>
@property (readonly, copy, nonatomic) NSArray<NSData *> * _Nonnull inclusionHashes;
@property (readonly, copy, nonatomic) NSData * _Nonnull publicKey;
@property (readonly, assign, nonatomic) NSUInteger publicKeyIndex;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(ios(16.0), macos(13.0)) __attribute__((swift_name("SWPerson.SignedIdentityProof"))) __attribute__((visibility("default")))
@interface SWSignedPersonIdentityProof : SWPersonIdentityProof
- (nonnull instancetype)initWithPersonIdentityProof:(nonnull SWPersonIdentityProof *)personIdentityProof signatureData:(nonnull NSData *)data;
@property (readonly, copy, nonatomic) NSData * _Nonnull signatureData;
@end

#ifdef __cplusplus
}
#endif
