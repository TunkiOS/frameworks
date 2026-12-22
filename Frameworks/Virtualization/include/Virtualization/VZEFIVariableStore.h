#pragma once
#include <os/availability.h>
#import <Security/Security.h>
#import <Virtualization/VZDefines.h>

@class VZEFISignatureDatabaseConfiguration;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) VZEFIVariableStoreInitializationOptions : NSUInteger;
typedef enum VZEFIVariableStoreInitializationOptions VZEFIVariableStoreInitializationOptions;

enum __attribute__((swift_name("VZEFIVariableStore.InitializationOptions"))) API_AVAILABLE(macos(13.0)) VZEFIVariableStoreInitializationOptions : NSUInteger {
    VZEFIVariableStoreInitializationOptionAllowOverwrite = 1ULL << 0
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0))
@interface VZEFIVariableStore : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL;
- (nullable instancetype)initCreatingVariableStoreAtURL:(nonnull NSURL *)URL options:(VZEFIVariableStoreInitializationOptions)options error:(NSError * _Nullable * _Nullable)error;
@property (readonly, copy) NSURL * _Nonnull URL;
- (BOOL)enableSecureBootUsingDefaultPlatformKeyWithError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(27.0));
- (BOOL)enableSecureBootWithPlatformKey:(nonnull SecCertificateRef)platformKey error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("enableSecureBoot(platformKey:)"))) API_AVAILABLE(macos(27.0));
- (BOOL)disableSecureBootWithError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(27.0));
- (BOOL)resetSecureBootWithError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(27.0));
- (BOOL)getSecureBootEnabled:(nonnull BOOL *)enabled error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(27.0)) __attribute__((swift_private));
- (BOOL)enrollDefaultSecureBootSignaturesWithError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(27.0));
- (BOOL)enrollSecureBootSignatures:(nonnull VZEFISignatureDatabaseConfiguration *)signatures error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("enrollSecureBootSignatures(_:)"))) API_AVAILABLE(macos(27.0));
- (nullable VZEFISignatureDatabaseConfiguration *)getEnrolledSecureBootSignaturesWithError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(27.0)) __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
