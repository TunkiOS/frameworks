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

enum API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2)) API_UNAVAILABLE(tvos) INPersonSuggestionType : NSInteger {
    INPersonSuggestionTypeNone API_AVAILABLE(ios(12.0), watchos(5.0)),
    INPersonSuggestionTypeSocialProfile,
    INPersonSuggestionTypeInstantMessageAddress
};

API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2)) API_UNAVAILABLE(tvos)
@interface INPerson : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithPersonHandle:(nonnull INPersonHandle *)personHandle nameComponents:(nullable NSPersonNameComponents *)nameComponents displayName:(nullable NSString *)displayName image:(nullable INImage *)image contactIdentifier:(nullable NSString *)contactIdentifier customIdentifier:(nullable NSString *)customIdentifier;
- (nonnull instancetype)initWithPersonHandle:(nonnull INPersonHandle *)personHandle nameComponents:(nullable NSPersonNameComponents *)nameComponents displayName:(nullable NSString *)displayName image:(nullable INImage *)image contactIdentifier:(nullable NSString *)contactIdentifier customIdentifier:(nullable NSString *)customIdentifier relationship:(nullable INPersonRelationship)relationship API_AVAILABLE(ios(14.0), watchos(7.0));
- (nonnull instancetype)initWithPersonHandle:(nonnull INPersonHandle *)personHandle nameComponents:(nullable NSPersonNameComponents *)nameComponents displayName:(nullable NSString *)displayName image:(nullable INImage *)image contactIdentifier:(nullable NSString *)contactIdentifier customIdentifier:(nullable NSString *)customIdentifier isMe:(BOOL)isMe __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(12.0), watchos(5.0));
- (nonnull instancetype)initWithPersonHandle:(nonnull INPersonHandle *)personHandle nameComponents:(nullable NSPersonNameComponents *)nameComponents displayName:(nullable NSString *)displayName image:(nullable INImage *)image contactIdentifier:(nullable NSString *)contactIdentifier customIdentifier:(nullable NSString *)customIdentifier isMe:(BOOL)isMe suggestionType:(INPersonSuggestionType)suggestionType API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0));
- (nonnull instancetype)initWithPersonHandle:(nonnull INPersonHandle *)personHandle nameComponents:(nullable NSPersonNameComponents *)nameComponents displayName:(nullable NSString *)displayName image:(nullable INImage *)image contactIdentifier:(nullable NSString *)contactIdentifier customIdentifier:(nullable NSString *)customIdentifier isContactSuggestion:(BOOL)isContactSuggestion suggestionType:(INPersonSuggestionType)suggestionType API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0));
@property (readonly, copy, atomic, nullable) INPersonHandle *personHandle;
@property (readonly, copy, atomic, nullable) NSPersonNameComponents *nameComponents;
@property (readonly, copy, atomic) NSString * _Nonnull displayName;
@property (readonly, copy, atomic, nullable) INImage *image;
@property (readonly, copy, atomic, nullable) NSString *contactIdentifier;
@property (readonly, copy, atomic, nullable) NSString *customIdentifier;
@property (readonly, copy, atomic, nullable) INPersonRelationship relationship API_AVAILABLE(ios(10.2));
@property (readonly, getter=isContactSuggestion, atomic) BOOL contactSuggestion API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0));
@end

@interface INPerson(INInteraction)
@property (readonly, copy, atomic, nullable) NSArray<INPersonHandle *> *aliases;
@property (readonly, atomic) INPersonSuggestionType suggestionType;
- (nonnull instancetype)initWithPersonHandle:(nonnull INPersonHandle *)personHandle nameComponents:(nullable NSPersonNameComponents *)nameComponents displayName:(nullable NSString *)displayName image:(nullable INImage *)image contactIdentifier:(nullable NSString *)contactIdentifier customIdentifier:(nullable NSString *)customIdentifier aliases:(nullable NSArray<INPersonHandle *> *)aliases suggestionType:(INPersonSuggestionType)suggestionType;
@end

#ifdef __cplusplus
}
#endif
