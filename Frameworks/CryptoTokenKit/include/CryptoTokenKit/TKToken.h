#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Security/Security.h>
#import <CryptoTokenKit/TKSmartCard.h>

@protocol TKTokenSessionDelegate;
@class TKTokenSession;
@class TKTokenKeyAlgorithm;
@class TKTokenKeyExchangeParameters;
@protocol TKTokenDelegate;
@class TKToken;
@protocol TKTokenDriverDelegate;
@class TKTokenDriver;
@class TKTokenConfiguration;
@class TKTokenKeychainContents;
@class TKTokenKeychainItem;
@class TKTokenAuthOperation;
typedef id TKTokenObjectID __attribute__((swift_name("TKToken.ObjectID"))) __attribute__((swift_bridged_typedef)) API_AVAILABLE(macos(10.12), ios(10.0), tvos(11.0), watchos(4.0));
typedef NSString *TKTokenInstanceID __attribute__((swift_name("TKToken.InstanceID"))) __attribute__((swift_bridged_typedef)) API_AVAILABLE(macos(10.15), ios(14.0), tvos(14.0), watchos(7.0));
typedef NSString *TKTokenDriverClassID __attribute__((swift_name("TKTokenDriver.ClassID"))) __attribute__((swift_bridged_typedef)) API_AVAILABLE(macos(10.15), ios(14.0), tvos(14.0), watchos(7.0));

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) TKTokenOperation : NSInteger;
typedef enum TKTokenOperation TKTokenOperation;

enum API_AVAILABLE(macos(10.12), ios(10.0), tvos(11.0), watchos(4.0)) TKTokenOperation : NSInteger {
    TKTokenOperationNone = 0,
    TKTokenOperationReadData = 1,
    TKTokenOperationSignData = 2,
    TKTokenOperationDecryptData = 3,
    TKTokenOperationPerformKeyExchange = 4
};
typedef id TKTokenOperationConstraint API_AVAILABLE(macos(10.12), ios(10.0), tvos(11.0), watchos(4.0));

API_AVAILABLE(macos(10.12), ios(10.0), tvos(11.0), watchos(4.0))
@interface TKTokenKeyAlgorithm : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
- (BOOL)isAlgorithm:(nonnull SecKeyAlgorithm)algorithm;
- (BOOL)supportsAlgorithm:(nonnull SecKeyAlgorithm)algorithm;
@end

API_AVAILABLE(macos(10.12), ios(10.0), tvos(11.0), watchos(4.0))
@interface TKTokenKeyExchangeParameters : NSObject
@property (readonly) NSInteger requestedSize;
@property (readonly, copy, nullable) NSData *sharedInfo;
@end

API_AVAILABLE(macos(10.12), ios(10.0), tvos(11.0), watchos(4.0))
@interface TKTokenSession : NSObject
- (nonnull instancetype)initWithToken:(nonnull TKToken *)token __attribute__((objc_designated_initializer));
@property (readonly) TKToken * _Nonnull token;
@property (weak, nullable) id<TKTokenSessionDelegate> delegate;
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(ios(10.0), macos(10.12), tvos(11.0), watchos(4.0))
@protocol TKTokenSessionDelegate <NSObject>
@optional
- (nullable TKTokenAuthOperation *)tokenSession:(nonnull TKTokenSession *)session beginAuthForOperation:(TKTokenOperation)operation constraint:(nonnull TKTokenOperationConstraint)constraint error:(NSError * _Nullable * _Nullable)error;
- (BOOL)tokenSession:(nonnull TKTokenSession *)session supportsOperation:(TKTokenOperation)operation usingKey:(nonnull TKTokenObjectID)keyObjectID algorithm:(nonnull TKTokenKeyAlgorithm *)algorithm;
- (nullable NSData *)tokenSession:(nonnull TKTokenSession *)session signData:(nonnull NSData *)dataToSign usingKey:(nonnull TKTokenObjectID)keyObjectID algorithm:(nonnull TKTokenKeyAlgorithm *)algorithm error:(NSError * _Nullable * _Nullable)error;
- (nullable NSData *)tokenSession:(nonnull TKTokenSession *)session decryptData:(nonnull NSData *)ciphertext usingKey:(nonnull TKTokenObjectID)keyObjectID algorithm:(nonnull TKTokenKeyAlgorithm *)algorithm error:(NSError * _Nullable * _Nullable)error;
- (nullable NSData *)tokenSession:(nonnull TKTokenSession *)session performKeyExchangeWithPublicKey:(nonnull NSData *)otherPartyPublicKeyData usingKey:(nonnull TKTokenObjectID)objectID algorithm:(nonnull TKTokenKeyAlgorithm *)algorithm parameters:(nonnull TKTokenKeyExchangeParameters *)parameters error:(NSError * _Nullable * _Nullable)error;
@end

API_AVAILABLE(macos(10.12), ios(10.0), tvos(11.0), watchos(4.0))
@interface TKToken : NSObject
- (nonnull instancetype)initWithTokenDriver:(nonnull TKTokenDriver *)tokenDriver instanceID:(nonnull TKTokenInstanceID)instanceID __attribute__((objc_designated_initializer));
@property (readonly) TKTokenDriver * _Nonnull tokenDriver;
@property (weak, nullable) id<TKTokenDelegate> delegate;
@property (readonly) TKTokenConfiguration * _Nonnull configuration API_AVAILABLE(ios(14.0), macos(10.15), tvos(14.0), watchos(7.0));
@property (readonly, nullable) TKTokenKeychainContents *keychainContents;
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(ios(10.0), macos(10.12), tvos(11.0), watchos(4.0))
@protocol TKTokenDelegate <NSObject>
- (nullable TKTokenSession *)token:(nonnull TKToken *)token createSessionWithError:(NSError * _Nullable * _Nullable)error;
@optional
- (void)token:(nonnull TKToken *)token terminateSession:(nonnull TKTokenSession *)session;
@end

API_AVAILABLE(macos(10.12), ios(10.0), tvos(11.0), watchos(4.0))
@interface TKTokenDriver : NSObject
@property (weak, nullable) id<TKTokenDriverDelegate> delegate;
@end

API_AVAILABLE(ios(10.0), macos(10.12), tvos(11.0), watchos(4.0))
@protocol TKTokenDriverDelegate <NSObject>
@optional
- (nullable TKToken *)tokenDriver:(nonnull TKTokenDriver *)driver tokenForConfiguration:(nonnull TKTokenConfiguration *)configuration error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.15), ios(14.0), tvos(14.0), watchos(7.0));
- (void)tokenDriver:(nonnull TKTokenDriver *)driver terminateToken:(nonnull TKToken *)token;
@end

API_AVAILABLE(macos(10.12), ios(10.0), tvos(11.0), watchos(4.0))
@interface TKTokenAuthOperation : NSObject <NSSecureCoding>
- (BOOL)finishWithError:(NSError * _Nullable * _Nullable)error;
@end

API_AVAILABLE(macos(10.12), ios(10.0), tvos(11.0), watchos(4.0))
@interface TKTokenPasswordAuthOperation : TKTokenAuthOperation
@property (copy, nullable) NSString *password;
@end

#ifdef __cplusplus
}
#endif
