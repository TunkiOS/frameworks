#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) ASCredentialServiceIdentifierType : NSInteger;
typedef enum ASCredentialServiceIdentifierType ASCredentialServiceIdentifierType;

/// What an identifier is.
enum API_AVAILABLE(ios(12.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos) __attribute__((swift_name("ASCredentialServiceIdentifier.IdentifierType"))) ASCredentialServiceIdentifierType : NSInteger {
    ASCredentialServiceIdentifierTypeDomain,
    ASCredentialServiceIdentifierTypeURL,
    ASCredentialServiceIdentifierTypeApp API_AVAILABLE(ios(26.2), macos(26.2), visionos(26.2)) API_UNAVAILABLE(tvos, watchos)
};

/// A website or program that people sign in to. Two are equal whatever their display names are.
__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos)
@interface ASCredentialServiceIdentifier : NSObject <NSCopying, NSSecureCoding>
/// A service whose name for people is its identifier.
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier type:(ASCredentialServiceIdentifierType)type;
/// A service with a name for people.
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier type:(ASCredentialServiceIdentifierType)type displayName:(nonnull NSString *)displayName API_AVAILABLE(ios(26.2), macos(26.2), visionos(26.2)) API_UNAVAILABLE(tvos, watchos);
/// The name for people.
@property (readonly, copy, nonatomic, nullable) NSString *displayName API_AVAILABLE(ios(26.2), macos(26.2), visionos(26.2)) API_UNAVAILABLE(tvos, watchos);
/// The domain, address or program.
@property (readonly, copy, nonatomic) NSString * _Nonnull identifier;
/// What the identifier is.
@property (readonly, nonatomic) ASCredentialServiceIdentifierType type;
@end

#ifdef __cplusplus
}
#endif
