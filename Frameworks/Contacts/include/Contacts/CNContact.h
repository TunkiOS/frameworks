#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Contacts/ContactsDefines.h>
#import <Contacts/CNLabeledValue.h>
#import <Contacts/CNPhoneNumber.h>
#import <Contacts/CNPostalAddress.h>
#import <Contacts/CNContactRelation.h>
#import <Contacts/CNSocialProfile.h>
#import <Contacts/CNInstantMessageAddress.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CNContactType : NSInteger;
typedef enum CNContactType CNContactType;

enum API_AVAILABLE(macos(10.11)) CNContactType : NSInteger {
    CNContactTypePerson,
    CNContactTypeOrganization
};
enum __attribute__((enum_extensibility(open))) CNContactSortOrder : NSInteger;
typedef enum CNContactSortOrder CNContactSortOrder;

enum API_AVAILABLE(macos(10.11)) CNContactSortOrder : NSInteger {
    CNContactSortOrderNone,
    CNContactSortOrderUserDefault,
    CNContactSortOrderGivenName,
    CNContactSortOrderFamilyName
};

@protocol CNKeyDescriptor <NSObject, NSSecureCoding, NSCopying>
@end

@interface NSString(Contacts) <CNKeyDescriptor>
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface CNContact : NSObject <NSCopying, NSMutableCopying, NSSecureCoding>
@property (readonly, copy, atomic) NSString * _Nonnull identifier;
@property (readonly, atomic) CNContactType contactType;
@property (readonly, copy, atomic) NSString * _Nonnull namePrefix;
@property (readonly, copy, atomic) NSString * _Nonnull givenName;
@property (readonly, copy, atomic) NSString * _Nonnull middleName;
@property (readonly, copy, atomic) NSString * _Nonnull familyName;
@property (readonly, copy, atomic) NSString * _Nonnull previousFamilyName;
@property (readonly, copy, atomic) NSString * _Nonnull nameSuffix;
@property (readonly, copy, atomic) NSString * _Nonnull nickname;
@property (readonly, copy, atomic) NSString * _Nonnull organizationName;
@property (readonly, copy, atomic) NSString * _Nonnull departmentName;
@property (readonly, copy, atomic) NSString * _Nonnull jobTitle;
@property (readonly, copy, atomic) NSString * _Nonnull phoneticGivenName;
@property (readonly, copy, atomic) NSString * _Nonnull phoneticMiddleName;
@property (readonly, copy, atomic) NSString * _Nonnull phoneticFamilyName;
@property (readonly, copy, atomic) NSString *phoneticOrganizationName API_AVAILABLE(macos(10.12));
@property (readonly, copy, atomic) NSString * _Nonnull note;
@property (readonly, copy, atomic, nullable) NSData *imageData;
@property (readonly, copy, atomic, nullable) NSData *thumbnailImageData;
@property (readonly, atomic) BOOL imageDataAvailable API_AVAILABLE(macos(10.12));
@property (readonly, copy, atomic) NSArray<CNLabeledValue<CNPhoneNumber *> *> * _Nonnull phoneNumbers;
@property (readonly, copy, atomic) NSArray<CNLabeledValue<NSString *> *> * _Nonnull emailAddresses;
@property (readonly, copy, atomic) NSArray<CNLabeledValue<CNPostalAddress *> *> * _Nonnull postalAddresses;
@property (readonly, copy, atomic) NSArray<CNLabeledValue<NSString *> *> * _Nonnull urlAddresses;
@property (readonly, copy, atomic) NSArray<CNLabeledValue<CNContactRelation *> *> * _Nonnull contactRelations;
@property (readonly, copy, atomic) NSArray<CNLabeledValue<CNSocialProfile *> *> * _Nonnull socialProfiles;
@property (readonly, copy, atomic) NSArray<CNLabeledValue<CNInstantMessageAddress *> *> * _Nonnull instantMessageAddresses;
@property (readonly, copy, atomic, nullable) NSDateComponents *birthday;
@property (readonly, copy, atomic, nullable) NSDateComponents *nonGregorianBirthday;
@property (readonly, copy, atomic) NSArray<CNLabeledValue<NSDateComponents *> *> * _Nonnull dates;
- (BOOL)isKeyAvailable:(nonnull NSString *)key;
- (BOOL)areKeysAvailable:(nonnull NSArray<id<CNKeyDescriptor>> *)keyDescriptors;
+ (nonnull NSString *)localizedStringForKey:(nonnull NSString *)key;
+ (nonnull NSComparator)comparatorForNameSortOrder:(CNContactSortOrder)sortOrder;
+ (nonnull id<CNKeyDescriptor>)descriptorForAllComparatorKeys;
- (BOOL)isUnifiedWithContactWithIdentifier:(nonnull NSString *)contactIdentifier;
@end

__attribute__((visibility("default"))) extern NSString *const _Nonnull CNContactPropertyNotFetchedExceptionName;
__attribute__((visibility("default"))) extern NSString *const CNContactIdentifierKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNContactNamePrefixKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNContactGivenNameKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNContactMiddleNameKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNContactFamilyNameKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNContactPreviousFamilyNameKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNContactNameSuffixKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNContactNicknameKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNContactOrganizationNameKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNContactDepartmentNameKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNContactJobTitleKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNContactPhoneticGivenNameKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNContactPhoneticMiddleNameKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNContactPhoneticFamilyNameKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNContactPhoneticOrganizationNameKey API_AVAILABLE(macos(10.12));
__attribute__((visibility("default"))) extern NSString *const CNContactBirthdayKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNContactNonGregorianBirthdayKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNContactNoteKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNContactImageDataKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNContactThumbnailImageDataKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNContactImageDataAvailableKey API_AVAILABLE(macos(10.12));
__attribute__((visibility("default"))) extern NSString *const CNContactTypeKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNContactPhoneNumbersKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNContactEmailAddressesKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNContactPostalAddressesKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNContactDatesKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNContactUrlAddressesKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNContactRelationsKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNContactSocialProfilesKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNContactInstantMessageAddressesKey API_AVAILABLE(macos(10.11));

#ifdef __cplusplus
}
#endif
