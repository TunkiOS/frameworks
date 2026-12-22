// Placeholder bodies for what Collaboration declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <Collaboration/Collaboration.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"CoreServices\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "Collaboration: %s is not implemented\n", name);
    abort();
}


@implementation CBGroupIdentity
+ (nullable CBGroupIdentity *)groupIdentityWithPosixGID:(gid_t)gid authority:(nonnull CBIdentityAuthority *)authority { Stop(__func__); }
- (gid_t)posixGID { Stop(__func__); }
- (NSArray *)members { Stop(__func__); }
- (NSArray<CBIdentity *> *)memberIdentities { Stop(__func__); }
@end

@implementation CBIdentity
+ (nullable CBIdentity *)identityWithName:(nonnull NSString *)name authority:(nonnull CBIdentityAuthority *)authority { Stop(__func__); }
+ (nullable CBIdentity *)identityWithUniqueIdentifier:(nonnull NSUUID *)uuid authority:(nonnull CBIdentityAuthority *)authority { Stop(__func__); }
+ (nullable CBIdentity *)identityWithUUIDString:(nonnull NSString *)uuid authority:(nonnull CBIdentityAuthority *)authority { Stop(__func__); }
+ (nullable CBIdentity *)identityWithPersistentReference:(nonnull NSData *)data { Stop(__func__); }
+ (nonnull CBIdentity *)identityWithCSIdentity:(nonnull CSIdentityRef)csIdentity { Stop(__func__); }
- (CBIdentityAuthority *)authority { Stop(__func__); }
- (NSUUID *)uniqueIdentifier { Stop(__func__); }
- (NSString *)UUIDString { Stop(__func__); }
- (NSString *)fullName { Stop(__func__); }
- (NSString *)posixName { Stop(__func__); }
- (NSArray<NSString *> *)aliases { Stop(__func__); }
- (NSString *)emailAddress { Stop(__func__); }
- (NSImage *)image { Stop(__func__); }
- (NSData *)persistentReference { Stop(__func__); }
- (BOOL)isHidden { Stop(__func__); }
- (BOOL)isMemberOfGroup:(nonnull CBGroupIdentity *)group { Stop(__func__); }
- (CSIdentityRef)CSIdentity { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CBIdentityAuthority
+ (nonnull CBIdentityAuthority *)localIdentityAuthority { Stop(__func__); }
+ (nonnull CBIdentityAuthority *)managedIdentityAuthority { Stop(__func__); }
+ (nonnull CBIdentityAuthority *)defaultIdentityAuthority { Stop(__func__); }
+ (nonnull CBIdentityAuthority *)identityAuthorityWithCSIdentityAuthority:(nonnull CSIdentityAuthorityRef)CSIdentityAuthority { Stop(__func__); }
- (CSIdentityAuthorityRef)CSIdentityAuthority { Stop(__func__); }
- (NSString *)localizedName { Stop(__func__); }
@end

@implementation CBIdentityPicker
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (BOOL)allowsMultipleSelection { Stop(__func__); }
- (void)setAllowsMultipleSelection:(BOOL)value { Stop(__func__); }
- (NSInteger)runModal { Stop(__func__); }
- (void)runModalForWindow:(nonnull NSWindow *)window modalDelegate:(nullable id)delegate didEndSelector:(nullable SEL)didEndSelector contextInfo:(nullable void *)contextInfo { Stop(__func__); }
- (void)runModalForWindow:(nonnull NSWindow *)window completionHandler:(nullable void (^)(NSModalResponse))completionHandler { Stop(__func__); }
- (NSArray<CBIdentity *> *)identities { Stop(__func__); }
@end

@implementation CBUserIdentity
+ (nullable CBUserIdentity *)userIdentityWithPosixUID:(uid_t)uid authority:(nonnull CBIdentityAuthority *)authority { Stop(__func__); }
- (uid_t)posixUID { Stop(__func__); }
- (SecCertificateRef)certificate { Stop(__func__); }
- (BOOL)isEnabled { Stop(__func__); }
- (BOOL)authenticateWithPassword:(nonnull NSString *)password { Stop(__func__); }
@end
