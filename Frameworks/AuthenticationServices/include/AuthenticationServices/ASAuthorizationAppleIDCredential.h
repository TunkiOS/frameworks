#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASAuthorization.h>
#import <AuthenticationServices/ASAuthorizationCredential.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) ASUserDetectionStatus : NSInteger;
typedef enum ASUserDetectionStatus ASUserDetectionStatus;

enum ASUserDetectionStatus : NSInteger {
    ASUserDetectionStatusUnsupported,
    ASUserDetectionStatusUnknown,
    ASUserDetectionStatusLikelyReal
};
enum __attribute__((enum_extensibility(open))) ASUserAgeRange : NSInteger;
typedef enum ASUserAgeRange ASUserAgeRange;

enum API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0)) ASUserAgeRange : NSInteger {
    ASUserAgeRangeUnknown,
    ASUserAgeRangeChild,
    ASUserAgeRangeNotChild
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0))
@interface ASAuthorizationAppleIDCredential : NSObject <ASAuthorizationCredential>
@property (readonly, copy, nonatomic) NSString * _Nonnull user;
@property (readonly, copy, nonatomic, nullable) NSString *state;
@property (readonly, copy, nonatomic) NSArray<ASAuthorizationScope> * _Nonnull authorizedScopes;
@property (readonly, copy, nonatomic, nullable) NSData *authorizationCode;
@property (readonly, copy, nonatomic, nullable) NSData *identityToken;
@property (readonly, copy, nonatomic, nullable) NSString *email;
@property (readonly, copy, nonatomic, nullable) NSPersonNameComponents *fullName;
@property (readonly, nonatomic) ASUserDetectionStatus realUserStatus;
@property (readonly, nonatomic) ASUserAgeRange userAgeRange API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
