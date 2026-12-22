#pragma once
#include <os/availability.h>
#import <Contacts/CNContact.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface CNMutableContact : CNContact
@property (atomic) CNContactType contactType;
@property (copy, atomic) NSString * _Nonnull namePrefix;
@property (copy, atomic) NSString * _Nonnull givenName;
@property (copy, atomic) NSString * _Nonnull middleName;
@property (copy, atomic) NSString * _Nonnull familyName;
@property (copy, atomic) NSString * _Nonnull previousFamilyName;
@property (copy, atomic) NSString * _Nonnull nameSuffix;
@property (copy, atomic) NSString * _Nonnull nickname;
@property (copy, atomic) NSString * _Nonnull organizationName;
@property (copy, atomic) NSString * _Nonnull departmentName;
@property (copy, atomic) NSString * _Nonnull jobTitle;
@property (copy, atomic) NSString * _Nonnull phoneticGivenName;
@property (copy, atomic) NSString * _Nonnull phoneticMiddleName;
@property (copy, atomic) NSString * _Nonnull phoneticFamilyName;
@property (copy, atomic) NSString * _Nonnull phoneticOrganizationName;
@property (copy, atomic) NSString * _Nonnull note;
@property (copy, atomic, nullable) NSData *imageData;
@property (copy, atomic) NSArray<CNLabeledValue<CNPhoneNumber *> *> * _Nonnull phoneNumbers;
@property (copy, atomic) NSArray<CNLabeledValue<NSString *> *> * _Nonnull emailAddresses;
@property (copy, atomic) NSArray<CNLabeledValue<CNPostalAddress *> *> * _Nonnull postalAddresses;
@property (copy, atomic) NSArray<CNLabeledValue<NSString *> *> * _Nonnull urlAddresses;
@property (copy, atomic) NSArray<CNLabeledValue<CNContactRelation *> *> * _Nonnull contactRelations;
@property (copy, atomic) NSArray<CNLabeledValue<CNSocialProfile *> *> * _Nonnull socialProfiles;
@property (copy, atomic) NSArray<CNLabeledValue<CNInstantMessageAddress *> *> * _Nonnull instantMessageAddresses;
@property (copy, atomic, nullable) NSDateComponents *birthday;
@property (copy, atomic, nullable) NSDateComponents *nonGregorianBirthday;
@property (copy, atomic) NSArray<CNLabeledValue<NSDateComponents *> *> * _Nonnull dates;
@end

#ifdef __cplusplus
}
#endif
