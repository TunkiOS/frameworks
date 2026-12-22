#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreServices/CoreServices.h>

@class CBUserIdentity;
@class CBGroupIdentity;
@class CBIdentityAuthority;
@class NSArray<__covariant ObjectType>;
@class NSData;
@class NSImage;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.5))
@interface CBIdentity : NSObject <NSCoding, NSCopying> {
@protected
    id _reserved[4];
}
+ (nullable CBIdentity *)identityWithName:(nonnull NSString *)name authority:(nonnull CBIdentityAuthority *)authority;
+ (nullable CBIdentity *)identityWithUniqueIdentifier:(nonnull NSUUID *)uuid authority:(nonnull CBIdentityAuthority *)authority API_AVAILABLE(macos(10.11));
+ (nullable CBIdentity *)identityWithUUIDString:(nonnull NSString *)uuid authority:(nonnull CBIdentityAuthority *)authority API_DEPRECATED("No longer supported.", macos(10.5, 10.11));
+ (nullable CBIdentity *)identityWithPersistentReference:(nonnull NSData *)data;
+ (nonnull CBIdentity *)identityWithCSIdentity:(nonnull CSIdentityRef)csIdentity NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@property (readonly, nonatomic) CBIdentityAuthority * _Nonnull authority;
@property (readonly, nonatomic) NSUUID *uniqueIdentifier API_AVAILABLE(macos(10.11));
@property (readonly, nonatomic) NSString *UUIDString API_DEPRECATED("No longer supported.", macos(10.5, 10.11));
@property (readonly, nonatomic) NSString * _Nonnull fullName;
@property (readonly, nonatomic) NSString * _Nonnull posixName;
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull aliases;
@property (readonly, nonatomic, nullable) NSString *emailAddress;
@property (readonly, nonatomic, nullable) NSImage *image;
@property (readonly, nonatomic, nullable) NSData *persistentReference;
@property (readonly, getter=isHidden, nonatomic) BOOL hidden;
- (BOOL)isMemberOfGroup:(nonnull CBGroupIdentity *)group;
@property (readonly) CSIdentityRef CSIdentity NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.5))
@interface CBUserIdentity : CBIdentity <NSCoding, NSCopying>
+ (nullable CBUserIdentity *)userIdentityWithPosixUID:(uid_t)uid authority:(nonnull CBIdentityAuthority *)authority;
@property (readonly, nonatomic) uid_t posixUID;
@property (readonly, nonatomic, nullable) SecCertificateRef certificate;
@property (readonly, getter=isEnabled, nonatomic) BOOL enabled;
- (BOOL)authenticateWithPassword:(nonnull NSString *)password;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.5))
@interface CBGroupIdentity : CBIdentity
+ (nullable CBGroupIdentity *)groupIdentityWithPosixGID:(gid_t)gid authority:(nonnull CBIdentityAuthority *)authority;
@property (readonly, nonatomic) gid_t posixGID;
@property (readonly, nonatomic, nullable) NSArray *members API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@property (readonly, nonatomic) NSArray<CBIdentity *> *memberIdentities API_AVAILABLE(macos(10.11));
@end

#ifdef __cplusplus
}
#endif
