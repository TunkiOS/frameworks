#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INPersonRelationship.h>

@class INImage;
@class INPersonHandle;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INPersonSuggestionType : NSInteger;
typedef enum INPersonSuggestionType INPersonSuggestionType;

/// Where a person was found.
enum API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2)) API_UNAVAILABLE(tvos) INPersonSuggestionType : NSInteger {
    /// None of them.
    INPersonSuggestionTypeNone API_AVAILABLE(ios(12.0), watchos(5.0)),
    /// Social profile.
    INPersonSuggestionTypeSocialProfile,
    /// Instant message address.
    INPersonSuggestionTypeInstantMessageAddress
};

/// A person.
API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2)) API_UNAVAILABLE(tvos)
@interface INPerson : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nonnull instancetype)initWithPersonHandle:(nonnull INPersonHandle *)personHandle nameComponents:(nullable NSPersonNameComponents *)nameComponents displayName:(nullable NSString *)displayName image:(nullable INImage *)image contactIdentifier:(nullable NSString *)contactIdentifier customIdentifier:(nullable NSString *)customIdentifier;
/// Makes one from the given parts.
- (nonnull instancetype)initWithPersonHandle:(nonnull INPersonHandle *)personHandle nameComponents:(nullable NSPersonNameComponents *)nameComponents displayName:(nullable NSString *)displayName image:(nullable INImage *)image contactIdentifier:(nullable NSString *)contactIdentifier customIdentifier:(nullable NSString *)customIdentifier relationship:(nullable INPersonRelationship)relationship API_AVAILABLE(ios(14.0), watchos(7.0));
/// Makes one from the given parts.
- (nonnull instancetype)initWithPersonHandle:(nonnull INPersonHandle *)personHandle nameComponents:(nullable NSPersonNameComponents *)nameComponents displayName:(nullable NSString *)displayName image:(nullable INImage *)image contactIdentifier:(nullable NSString *)contactIdentifier customIdentifier:(nullable NSString *)customIdentifier isMe:(BOOL)isMe __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(12.0), watchos(5.0));
/// Makes one from the given parts.
- (nonnull instancetype)initWithPersonHandle:(nonnull INPersonHandle *)personHandle nameComponents:(nullable NSPersonNameComponents *)nameComponents displayName:(nullable NSString *)displayName image:(nullable INImage *)image contactIdentifier:(nullable NSString *)contactIdentifier customIdentifier:(nullable NSString *)customIdentifier isMe:(BOOL)isMe suggestionType:(INPersonSuggestionType)suggestionType API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0));
/// Makes one from the given parts.
- (nonnull instancetype)initWithPersonHandle:(nonnull INPersonHandle *)personHandle nameComponents:(nullable NSPersonNameComponents *)nameComponents displayName:(nullable NSString *)displayName image:(nullable INImage *)image contactIdentifier:(nullable NSString *)contactIdentifier customIdentifier:(nullable NSString *)customIdentifier isContactSuggestion:(BOOL)isContactSuggestion suggestionType:(INPersonSuggestionType)suggestionType API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0));
/// The person handle.
@property (readonly, copy, atomic, nullable) INPersonHandle *personHandle;
/// The name components.
@property (readonly, copy, atomic, nullable) NSPersonNameComponents *nameComponents;
/// The display name.
@property (readonly, copy, atomic) NSString * _Nonnull displayName;
/// The image.
@property (readonly, copy, atomic, nullable) INImage *image;
/// The contact identifier.
@property (readonly, copy, atomic, nullable) NSString *contactIdentifier;
/// The custom identifier.
@property (readonly, copy, atomic, nullable) NSString *customIdentifier;
/// The relationship.
@property (readonly, copy, atomic, nullable) INPersonRelationship relationship API_AVAILABLE(ios(10.2));
/// Whether it was only guessed.
@property (readonly, getter=isContactSuggestion, atomic) BOOL contactSuggestion API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0));
@end

/// Persons in what is remembered.
@interface INPerson(INInteraction)
/// The aliases.
@property (readonly, copy, atomic, nullable) NSArray<INPersonHandle *> *aliases;
/// The suggestion type.
@property (readonly, atomic) INPersonSuggestionType suggestionType;
/// Makes one from the given parts.
- (nonnull instancetype)initWithPersonHandle:(nonnull INPersonHandle *)personHandle nameComponents:(nullable NSPersonNameComponents *)nameComponents displayName:(nullable NSString *)displayName image:(nullable INImage *)image contactIdentifier:(nullable NSString *)contactIdentifier customIdentifier:(nullable NSString *)customIdentifier aliases:(nullable NSArray<INPersonHandle *> *)aliases suggestionType:(INPersonSuggestionType)suggestionType;
@end

#ifdef __cplusplus
}
#endif
