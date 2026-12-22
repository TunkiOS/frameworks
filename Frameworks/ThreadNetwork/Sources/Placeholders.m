// Placeholder bodies for what ThreadNetwork declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <ThreadNetwork/ThreadNetwork.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "ThreadNetwork: %s is not implemented\n", name);
    abort();
}


@implementation THClient
- (nonnull instancetype)init { Stop(__func__); }
- (void)retrieveAllCredentials:(nonnull void (^)(NSSet<THCredentials *> * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)retrieveAllActiveCredentials:(nonnull void (^)(NSSet<THCredentials *> * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)retrieveActiveCredentialsForNearbyNetworksWithCompletion:(nonnull void (^)(NSSet<THCredentials *> * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)retrieveNearbyNetworkCredentialsWithCompletion:(nonnull void (^)(NSSet<THNearbyNetworkCredentials *> * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)deleteCredentialsForBorderAgent:(nonnull NSData *)borderAgentID completion:(nonnull void (^)(NSError * _Nullable))completion { Stop(__func__); }
- (void)retrieveCredentialsForBorderAgent:(nonnull NSData *)borderAgentID completion:(nonnull void (^)(THCredentials * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)storeCredentialsForBorderAgent:(nonnull NSData *)borderAgentID activeOperationalDataSet:(nonnull NSData *)activeOperationalDataSet completion:(nonnull void (^)(NSError * _Nullable))completion { Stop(__func__); }
- (void)retrievePreferredCredentials:(nonnull void (^)(THCredentials * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)retrieveCredentialsForExtendedPANID:(nonnull NSData *)extendedPANID completion:(nonnull void (^)(THCredentials * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)checkPreferredNetworkForActiveOperationalDataset:(nonnull NSData *)activeOperationalDataSet completion:(nonnull void (^)(BOOL))completion { Stop(__func__); }
- (void)isPreferredNetworkAvailableWithCompletion:(nonnull void (^)(BOOL))completion { Stop(__func__); }
- (void)enableCredentialSharingModeForExtendedPANID:(nonnull NSData *)extendedPANID completion:(nonnull void (^)(NSError * _Nullable))completion { Stop(__func__); }
@end

@implementation THCredentials
- (NSString *)networkName { Stop(__func__); }
- (NSData *)extendedPANID { Stop(__func__); }
- (NSData *)borderAgentID { Stop(__func__); }
- (NSData *)activeOperationalDataSet { Stop(__func__); }
- (NSData *)networkKey { Stop(__func__); }
- (NSData *)PSKC { Stop(__func__); }
- (uint8_t)channel { Stop(__func__); }
- (void)setChannel:(uint8_t)value { Stop(__func__); }
- (NSData *)panID { Stop(__func__); }
- (NSDate *)creationDate { Stop(__func__); }
- (NSDate *)lastModificationDate { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation THNearbyNetworkCredentials
- (BOOL)isForPreferredNetwork { Stop(__func__); }
@end
