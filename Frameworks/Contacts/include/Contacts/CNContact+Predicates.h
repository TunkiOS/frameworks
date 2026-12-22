#pragma once
#include <os/availability.h>
#import <Contacts/CNContact.h>

@interface CNContact(Predicates)
+ (nonnull NSPredicate *)predicateForContactsMatchingName:(nonnull NSString *)name;
+ (nonnull NSPredicate *)predicateForContactsMatchingEmailAddress:(nonnull NSString *)emailAddress API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0));
+ (nonnull NSPredicate *)predicateForContactsMatchingPhoneNumber:(nonnull CNPhoneNumber *)phoneNumber API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0));
+ (nonnull NSPredicate *)predicateForContactsWithIdentifiers:(nonnull NSArray<NSString *> *)identifiers;
+ (nonnull NSPredicate *)predicateForContactsInGroupWithIdentifier:(nonnull NSString *)groupIdentifier;
+ (nonnull NSPredicate *)predicateForContactsInContainerWithIdentifier:(nonnull NSString *)containerIdentifier;
@end
