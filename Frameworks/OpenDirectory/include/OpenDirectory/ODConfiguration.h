#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <OpenDirectory/OpenDirectory.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    /// Messages are not signed.
    ODPacketSigningDisabled = 0,
    /// Messages are signed if the server can.
    ODPacketSigningAllow = 1,
    /// Messages must be signed.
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
/// This computer has an account at the server.
extern NSString *const ODTrustTypeJoined API_AVAILABLE(macos(10.9));
/// Someone's name and password are used.
extern NSString *const ODTrustTypeUsingCredentials API_AVAILABLE(macos(10.9));
/// The server isn't told who asks.
extern NSString *const ODTrustTypeAnonymous API_AVAILABLE(macos(10.9));

/// How to reach a directory on a server.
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
/// The name of the node for the directory.
@property (copy) NSString *nodeName API_AVAILABLE(macos(10.9));
/// A note for people.
@property (copy) NSString *comment API_AVAILABLE(macos(10.9));
/// Where records and attributes come from, unless a module says otherwise.
@property (strong) ODMappings *defaultMappings API_AVAILABLE(macos(10.9));
/// The template that the configuration started from.
@property (copy) NSString *templateName API_AVAILABLE(macos(10.9));
/// Nodes to show under this one.
@property (copy) NSArray *virtualSubnodes API_AVAILABLE(macos(10.9));
/// Whether the node is left out of lists.
@property (assign) BOOL hideRegistration API_AVAILABLE(macos(10.9));
/// The server to ask first.
@property (copy) NSString *preferredDestinationHostName API_AVAILABLE(macos(10.9));
/// The port of that server.
@property (assign) uint16_t preferredDestinationHostPort API_AVAILABLE(macos(10.9));
/// The account of this computer at the server.
@property (readonly, copy) NSString *trustAccount API_AVAILABLE(macos(10.9));
/// A second name of that account.
@property (readonly, copy) NSString *trustMetaAccount API_AVAILABLE(macos(10.9));
/// The name of that account for Kerberos.
@property (readonly, copy) NSString *trustKerberosPrincipal API_AVAILABLE(macos(10.9));
/// How the server knows this computer.
@property (readonly, copy) NSString *trustType API_AVAILABLE(macos(10.9));
/// Whether the server has to prove who it is.
@property (readonly) BOOL trustUsesMutualAuthentication API_AVAILABLE(macos(10.9));
/// Whether the account's key is in the system's key table.
@property (readonly) BOOL trustUsesKerberosKeytab API_AVAILABLE(macos(10.9));
/// Whether the account's password is in the system's keychain.
@property (readonly) BOOL trustUsesSystemKeychain API_AVAILABLE(macos(10.9));
/// Whether messages are signed.
@property (assign) NSInteger packetSigning API_AVAILABLE(macos(10.9));
/// Whether messages are encrypted.
@property (assign) NSInteger packetEncryption API_AVAILABLE(macos(10.9));
/// Whether to refuse servers that someone else could be reading from.
@property (assign) BOOL manInTheMiddleProtection API_AVAILABLE(macos(10.9));
/// How long to wait for an answer.
@property (assign) NSInteger queryTimeoutInSeconds API_AVAILABLE(macos(10.9));
/// How long to wait for a connection.
@property (assign) NSInteger connectionSetupTimeoutInSeconds API_AVAILABLE(macos(10.9));
/// How long to keep a connection that isn't used.
@property (assign) NSInteger connectionIdleTimeoutInSeconds API_AVAILABLE(macos(10.9));
/// The modules that do whatever no other module does.
@property (copy) NSArray *defaultModuleEntries API_AVAILABLE(macos(10.9));
/// The modules that check passwords.
@property (copy) NSArray *authenticationModuleEntries API_AVAILABLE(macos(10.9));
/// The modules that find servers.
@property (copy) NSArray *discoveryModuleEntries API_AVAILABLE(macos(10.9));
/// The modules for everything else.
@property (copy) NSArray *generalModuleEntries API_AVAILABLE(macos(10.9));
/// Makes an empty configuration.
+ (instancetype)configuration;
/// A name for this computer's account, made from its host name.
+ (NSString *)suggestedTrustAccount:(NSString *)hostname API_AVAILABLE(macos(10.9));
/// A random password of a length.
+ (NSString *)suggestedTrustPassword:(size_t)length API_AVAILABLE(macos(10.9));
/// Saves the configuration for the system.
- (BOOL)saveUsingAuthorization:(SFAuthorization *)authorization error:(NSError * *)error API_AVAILABLE(macos(10.9));
/// Gives this computer an account at the server, or uses the one that is there.
- (BOOL)addTrustType:(NSString *)trustType trustAccount:(NSString *)account trustPassword:(NSString *)accountPassword username:(NSString *)username password:(NSString *)password joinExisting:(BOOL)join error:(NSError * *)error API_AVAILABLE(macos(10.9));
/// Gives up this computer's account, and deletes it at the server if asked to.
- (BOOL)removeTrustUsingUsername:(NSString *)username password:(NSString *)password deleteTrustAccount:(BOOL)deleteAccount error:(NSError * *)error API_AVAILABLE(macos(10.9));
@end

#ifdef __cplusplus
}
#endif
