#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CryptoTokenKit/TKToken.h>

@class TKTokenKeychainItem;
@class TKTokenKeychainCertificate;
@class TKTokenKeychainKey;
@class TKTokenKeychainState;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.12), ios(10.0), tvos(11.0), watchos(4.0))
@interface TKTokenKeychainItem : NSObject
- (nonnull instancetype)initWithObjectID:(nonnull TKTokenObjectID)objectID __attribute__((objc_designated_initializer));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, copy) TKTokenObjectID _Nonnull objectID;
@property (copy, nullable) NSString *label;
@property (copy, nullable) NSDictionary<NSNumber *,TKTokenOperationConstraint> *constraints;
@end

API_AVAILABLE(macos(10.12), ios(10.0), tvos(11.0), watchos(4.0))
@interface TKTokenKeychainCertificate : TKTokenKeychainItem
- (nullable instancetype)initWithCertificate:(nonnull SecCertificateRef)certificateRef objectID:(nonnull TKTokenObjectID)objectID __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithObjectID:(nonnull TKTokenObjectID)objectID __attribute__((unavailable));
@property (readonly, copy) NSData * _Nonnull data;
@end

API_AVAILABLE(macos(10.12), ios(10.0), tvos(11.0), watchos(4.0))
@interface TKTokenKeychainKey : TKTokenKeychainItem
- (nullable instancetype)initWithCertificate:(nullable SecCertificateRef)certificateRef objectID:(nonnull TKTokenObjectID)objectID __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithObjectID:(nonnull TKTokenObjectID)objectID __attribute__((unavailable));
@property (copy) NSString * _Nonnull keyType;
@property (copy, nullable) NSData *applicationTag;
@property NSInteger keySizeInBits;
@property (copy, nullable) NSData *publicKeyData;
@property (copy, nullable) NSData *publicKeyHash;
@property BOOL canDecrypt;
@property BOOL canSign;
@property BOOL canPerformKeyExchange;
@property (getter=isSuitableForLogin) BOOL suitableForLogin;
@end

API_AVAILABLE(macos(10.12), ios(10.0), tvos(11.0), watchos(4.0))
@interface TKTokenKeychainContents : NSObject
- (void)fillWithItems:(nonnull NSArray<TKTokenKeychainItem *> *)items;
@property (readonly, copy) NSArray<TKTokenKeychainItem *> * _Nonnull items;
- (nullable TKTokenKeychainKey *)keyForObjectID:(nonnull TKTokenObjectID)objectID error:(NSError * _Nullable * _Nullable)error;
- (nullable TKTokenKeychainCertificate *)certificateForObjectID:(nonnull TKTokenObjectID)objectID error:(NSError * _Nullable * _Nullable)error;
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
