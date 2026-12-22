#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) ASCredentialServiceIdentifierType : NSInteger;
typedef enum ASCredentialServiceIdentifierType ASCredentialServiceIdentifierType;

enum API_AVAILABLE(ios(12.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos) __attribute__((swift_name("ASCredentialServiceIdentifier.IdentifierType"))) ASCredentialServiceIdentifierType : NSInteger {
    ASCredentialServiceIdentifierTypeDomain,
    ASCredentialServiceIdentifierTypeURL,
    ASCredentialServiceIdentifierTypeApp API_AVAILABLE(ios(26.2), macos(26.2), visionos(26.2)) API_UNAVAILABLE(tvos, watchos)
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos)
@interface ASCredentialServiceIdentifier : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier type:(ASCredentialServiceIdentifierType)type;
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier type:(ASCredentialServiceIdentifierType)type displayName:(nonnull NSString *)displayName API_AVAILABLE(ios(26.2), macos(26.2), visionos(26.2)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, copy, nonatomic, nullable) NSString *displayName API_AVAILABLE(ios(26.2), macos(26.2), visionos(26.2)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, copy, nonatomic) NSString * _Nonnull identifier;
@property (readonly, nonatomic) ASCredentialServiceIdentifierType type;
@end

#ifdef __cplusplus
}
#endif
