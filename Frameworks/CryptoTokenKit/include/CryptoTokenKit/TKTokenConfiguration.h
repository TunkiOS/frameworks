#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CryptoTokenKit/TKTokenKeychainItem.h>

@class TKToken;
@class TKTokenDriver;
@class TKTokenDriverConfiguration;
@class TKTokenConfiguration;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.15), ios(14.0), tvos(14.0), watchos(7.0)) __attribute__((swift_name("TKTokenDriver.Configuration")))
@interface TKTokenDriverConfiguration : NSObject
@property (readonly, nonatomic, class) NSDictionary<TKTokenDriverClassID,TKTokenDriverConfiguration *> * _Nonnull driverConfigurations;
@property (readonly, nonatomic) TKTokenDriverClassID _Nonnull classID;
@property (readonly, copy, nonatomic) NSDictionary<TKTokenInstanceID,TKTokenConfiguration *> * _Nonnull tokenConfigurations;
- (nonnull TKTokenConfiguration *)addTokenConfigurationForTokenInstanceID:(nonnull TKTokenInstanceID)instanceID __attribute__((swift_name("addTokenConfiguration(for:)")));
- (void)removeTokenConfigurationForTokenInstanceID:(nonnull TKTokenInstanceID)instanceID __attribute__((swift_name("removeTokenConfiguration(for:)")));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.15), ios(14.0), tvos(14.0), watchos(7.0)) __attribute__((swift_name("TKToken.Configuration")))
@interface TKTokenConfiguration : NSObject
@property (readonly, nonatomic) TKTokenInstanceID _Nonnull instanceID;
@property (readwrite, copy, nonatomic, nullable) NSData *configurationData;
@property (readwrite, copy, nonatomic) NSArray<__kindof TKTokenKeychainItem *> * _Nonnull keychainItems;
- (nullable TKTokenKeychainKey *)keyForObjectID:(nonnull TKTokenObjectID)objectID error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("key(for:)")));
- (nullable TKTokenKeychainCertificate *)certificateForObjectID:(nonnull TKTokenObjectID)objectID error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("certificate(for:)")));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
