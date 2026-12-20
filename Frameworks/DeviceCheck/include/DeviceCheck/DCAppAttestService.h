#pragma once
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// The service responsible for app attestation keys and assertions.
API_AVAILABLE(macos(11.0), ios(14.0), tvos(15.0), watchos(9.0))
@interface DCAppAttestService : NSObject
/// Returns the shared app attestation service.
@property (class, readonly) DCAppAttestService *sharedService;

/// Whether the device provides app attestation.
@property (getter=isSupported, readonly) BOOL supported;

/// Requests the identifier of a new key.
- (void)generateKeyWithCompletionHandler:(void (^)(NSString * _Nullable keyId, NSError * _Nullable error))completionHandler;

/// Requests an attestation object for a key and the supplied client data hash.
- (void)attestKey:(NSString *)keyId clientDataHash:(NSData *)clientDataHash completionHandler:(void (^)(NSData * _Nullable attestationObject, NSError * _Nullable error))completionHandler;

/// Requests an assertion using a previously attested key.
- (void)generateAssertion:(NSString *)keyId clientDataHash:(NSData *)clientDataHash completionHandler:(void (^)(NSData * _Nullable assertionObject, NSError * _Nullable error))completionHandler;
@end

NS_ASSUME_NONNULL_END
