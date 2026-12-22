#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <OpenDirectory/OpenDirectory.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    ODPacketSigningDisabled = 0,
    ODPacketSigningAllow = 1,
    ODPacketSigningRequired = 2
};

enum {
    ODPacketEncryptionDisabled = 0,
    ODPacketEncryptionAllow = 1,
    ODPacketEncryptionRequired = 2,
    ODPacketEncryptionSSL = 3
};
@class SFAuthorization;
@class ODMappings;
extern NSString *const ODTrustTypeJoined API_AVAILABLE(macos(10.9));
extern NSString *const ODTrustTypeUsingCredentials API_AVAILABLE(macos(10.9));
extern NSString *const ODTrustTypeAnonymous API_AVAILABLE(macos(10.9));

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9))
@interface ODConfiguration : NSObject {
@protected
    ODSession *session;
    NSString *nodeName;
    NSString *comment;
    NSArray *defaultModuleEntries;
    NSArray *authenticationModuleEntries;
    NSArray *discoveryModuleEntries;
    NSArray *generalModuleEntries;
    ODMappings *defaultMappings;
    NSString *templateName;
    NSArray *virtualSubnodes;
    BOOL hideRegistration;
    NSString *preferredDestinationHostName;
    uint16_t preferredDestinationHostPort;
    NSString *trustAccount;
    NSString *trustType;
    NSString *trustKerberosPrincipal;
    NSString *trustMetaAccount;
    BOOL trustUsesMutualAuthentication;
    BOOL trustUsesKerberosKeytab;
    BOOL trustUsesSystemKeychain;
    NSInteger packetSigning;
    NSInteger packetEncryption;
    BOOL manInTheMiddleProtection;
    NSInteger queryTimeoutInSeconds;
    NSInteger connectionSetupTimeoutInSeconds;
    NSInteger connectionIdleTimeoutInSeconds;
}
@property (copy) NSString *nodeName API_AVAILABLE(macos(10.9));
@property (copy) NSString *comment API_AVAILABLE(macos(10.9));
@property (strong) ODMappings *defaultMappings API_AVAILABLE(macos(10.9));
@property (copy) NSString *templateName API_AVAILABLE(macos(10.9));
@property (copy) NSArray *virtualSubnodes API_AVAILABLE(macos(10.9));
@property (assign) BOOL hideRegistration API_AVAILABLE(macos(10.9));
@property (copy) NSString *preferredDestinationHostName API_AVAILABLE(macos(10.9));
@property (assign) uint16_t preferredDestinationHostPort API_AVAILABLE(macos(10.9));
@property (readonly, copy) NSString *trustAccount API_AVAILABLE(macos(10.9));
@property (readonly, copy) NSString *trustMetaAccount API_AVAILABLE(macos(10.9));
@property (readonly, copy) NSString *trustKerberosPrincipal API_AVAILABLE(macos(10.9));
@property (readonly, copy) NSString *trustType API_AVAILABLE(macos(10.9));
@property (readonly) BOOL trustUsesMutualAuthentication API_AVAILABLE(macos(10.9));
@property (readonly) BOOL trustUsesKerberosKeytab API_AVAILABLE(macos(10.9));
@property (readonly) BOOL trustUsesSystemKeychain API_AVAILABLE(macos(10.9));
@property (assign) NSInteger packetSigning API_AVAILABLE(macos(10.9));
@property (assign) NSInteger packetEncryption API_AVAILABLE(macos(10.9));
@property (assign) BOOL manInTheMiddleProtection API_AVAILABLE(macos(10.9));
@property (assign) NSInteger queryTimeoutInSeconds API_AVAILABLE(macos(10.9));
@property (assign) NSInteger connectionSetupTimeoutInSeconds API_AVAILABLE(macos(10.9));
@property (assign) NSInteger connectionIdleTimeoutInSeconds API_AVAILABLE(macos(10.9));
@property (copy) NSArray *defaultModuleEntries API_AVAILABLE(macos(10.9));
@property (copy) NSArray *authenticationModuleEntries API_AVAILABLE(macos(10.9));
@property (copy) NSArray *discoveryModuleEntries API_AVAILABLE(macos(10.9));
@property (copy) NSArray *generalModuleEntries API_AVAILABLE(macos(10.9));
+ (instancetype)configuration;
+ (NSString *)suggestedTrustAccount:(NSString *)hostname API_AVAILABLE(macos(10.9));
+ (NSString *)suggestedTrustPassword:(size_t)length API_AVAILABLE(macos(10.9));
- (BOOL)saveUsingAuthorization:(SFAuthorization *)authorization error:(NSError * *)error API_AVAILABLE(macos(10.9));
- (BOOL)addTrustType:(NSString *)trustType trustAccount:(NSString *)account trustPassword:(NSString *)accountPassword username:(NSString *)username password:(NSString *)password joinExisting:(BOOL)join error:(NSError * *)error API_AVAILABLE(macos(10.9));
- (BOOL)removeTrustUsingUsername:(NSString *)username password:(NSString *)password deleteTrustAccount:(BOOL)deleteAccount error:(NSError * *)error API_AVAILABLE(macos(10.9));
@end

#ifdef __cplusplus
}
#endif
