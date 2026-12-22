// Placeholder bodies for what Contacts declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <Contacts/Contacts.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "Contacts: %s is not implemented\n", name);
    abort();
}


@implementation CNChangeHistoryAddContactEvent
- (CNContact *)contact { Stop(__func__); }
- (NSString *)containerIdentifier { Stop(__func__); }
@end

@implementation CNChangeHistoryAddGroupEvent
- (CNGroup *)group { Stop(__func__); }
- (NSString *)containerIdentifier { Stop(__func__); }
@end

@implementation CNChangeHistoryAddMemberToGroupEvent
- (CNContact *)member { Stop(__func__); }
- (CNGroup *)group { Stop(__func__); }
@end

@implementation CNChangeHistoryAddSubgroupToGroupEvent
- (CNGroup *)subgroup { Stop(__func__); }
- (CNGroup *)group { Stop(__func__); }
@end

@implementation CNChangeHistoryDeleteContactEvent
- (NSString *)contactIdentifier { Stop(__func__); }
@end

@implementation CNChangeHistoryDeleteGroupEvent
- (NSString *)groupIdentifier { Stop(__func__); }
@end

@implementation CNChangeHistoryDropEverythingEvent
@end

@implementation CNChangeHistoryEvent
- (void)acceptEventVisitor:(nonnull id<CNChangeHistoryEventVisitor>)visitor { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CNChangeHistoryFetchRequest
- (NSData *)startingToken { Stop(__func__); }
- (void)setStartingToken:(NSData *)value { Stop(__func__); }
- (NSArray<id<CNKeyDescriptor>> *)additionalContactKeyDescriptors { Stop(__func__); }
- (void)setAdditionalContactKeyDescriptors:(NSArray<id<CNKeyDescriptor>> *)value { Stop(__func__); }
- (BOOL)shouldUnifyResults { Stop(__func__); }
- (void)setShouldUnifyResults:(BOOL)value { Stop(__func__); }
- (BOOL)mutableObjects { Stop(__func__); }
- (void)setMutableObjects:(BOOL)value { Stop(__func__); }
- (BOOL)includeGroupChanges { Stop(__func__); }
- (void)setIncludeGroupChanges:(BOOL)value { Stop(__func__); }
- (NSArray<NSString *> *)excludedTransactionAuthors { Stop(__func__); }
- (void)setExcludedTransactionAuthors:(NSArray<NSString *> *)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CNChangeHistoryRemoveMemberFromGroupEvent
- (CNContact *)member { Stop(__func__); }
- (CNGroup *)group { Stop(__func__); }
@end

@implementation CNChangeHistoryRemoveSubgroupFromGroupEvent
- (CNGroup *)subgroup { Stop(__func__); }
- (CNGroup *)group { Stop(__func__); }
@end

@implementation CNChangeHistoryUpdateContactEvent
- (CNContact *)contact { Stop(__func__); }
@end

@implementation CNChangeHistoryUpdateGroupEvent
- (CNGroup *)group { Stop(__func__); }
@end

@implementation CNContact
- (NSString *)identifier { Stop(__func__); }
- (CNContactType)contactType { Stop(__func__); }
- (NSString *)namePrefix { Stop(__func__); }
- (NSString *)givenName { Stop(__func__); }
- (NSString *)middleName { Stop(__func__); }
- (NSString *)familyName { Stop(__func__); }
- (NSString *)previousFamilyName { Stop(__func__); }
- (NSString *)nameSuffix { Stop(__func__); }
- (NSString *)nickname { Stop(__func__); }
- (NSString *)organizationName { Stop(__func__); }
- (NSString *)departmentName { Stop(__func__); }
- (NSString *)jobTitle { Stop(__func__); }
- (NSString *)phoneticGivenName { Stop(__func__); }
- (NSString *)phoneticMiddleName { Stop(__func__); }
- (NSString *)phoneticFamilyName { Stop(__func__); }
- (NSString *)phoneticOrganizationName { Stop(__func__); }
- (NSString *)note { Stop(__func__); }
- (NSData *)imageData { Stop(__func__); }
- (NSData *)thumbnailImageData { Stop(__func__); }
- (BOOL)imageDataAvailable { Stop(__func__); }
- (NSArray<CNLabeledValue<CNPhoneNumber *> *> *)phoneNumbers { Stop(__func__); }
- (NSArray<CNLabeledValue<NSString *> *> *)emailAddresses { Stop(__func__); }
- (NSArray<CNLabeledValue<CNPostalAddress *> *> *)postalAddresses { Stop(__func__); }
- (NSArray<CNLabeledValue<NSString *> *> *)urlAddresses { Stop(__func__); }
- (NSArray<CNLabeledValue<CNContactRelation *> *> *)contactRelations { Stop(__func__); }
- (NSArray<CNLabeledValue<CNSocialProfile *> *> *)socialProfiles { Stop(__func__); }
- (NSArray<CNLabeledValue<CNInstantMessageAddress *> *> *)instantMessageAddresses { Stop(__func__); }
- (NSDateComponents *)birthday { Stop(__func__); }
- (NSDateComponents *)nonGregorianBirthday { Stop(__func__); }
- (NSArray<CNLabeledValue<NSDateComponents *> *> *)dates { Stop(__func__); }
- (BOOL)isKeyAvailable:(nonnull NSString *)key { Stop(__func__); }
- (BOOL)areKeysAvailable:(nonnull NSArray<id<CNKeyDescriptor>> *)keyDescriptors { Stop(__func__); }
+ (nonnull NSString *)localizedStringForKey:(nonnull NSString *)key { Stop(__func__); }
+ (nonnull NSComparator)comparatorForNameSortOrder:(CNContactSortOrder)sortOrder { Stop(__func__); }
+ (nonnull id<CNKeyDescriptor>)descriptorForAllComparatorKeys { Stop(__func__); }
- (BOOL)isUnifiedWithContactWithIdentifier:(nonnull NSString *)contactIdentifier { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForContactsMatchingName:(nonnull NSString *)name { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForContactsMatchingEmailAddress:(nonnull NSString *)emailAddress { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForContactsMatchingPhoneNumber:(nonnull CNPhoneNumber *)phoneNumber { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForContactsWithIdentifiers:(nonnull NSArray<NSString *> *)identifiers { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForContactsInGroupWithIdentifier:(nonnull NSString *)groupIdentifier { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForContactsInContainerWithIdentifier:(nonnull NSString *)containerIdentifier { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (nonnull id)mutableCopyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
+ (NSArray<NSString *> *)readableTypeIdentifiersForItemProvider { Stop(__func__); }
+ (nullable instancetype)objectWithItemProviderData:(nonnull NSData *)data typeIdentifier:(nonnull NSString *)typeIdentifier error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
+ (NSArray<NSString *> *)writableTypeIdentifiersForItemProvider { Stop(__func__); }
- (nullable NSProgress *)loadDataWithTypeIdentifier:(nonnull NSString *)typeIdentifier forItemProviderCompletionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation CNContactFetchRequest
- (nonnull instancetype)initWithKeysToFetch:(nonnull NSArray<id<CNKeyDescriptor>> *)keysToFetch { Stop(__func__); }
- (NSPredicate *)predicate { Stop(__func__); }
- (void)setPredicate:(NSPredicate *)value { Stop(__func__); }
- (NSArray<id<CNKeyDescriptor>> *)keysToFetch { Stop(__func__); }
- (void)setKeysToFetch:(NSArray<id<CNKeyDescriptor>> *)value { Stop(__func__); }
- (BOOL)mutableObjects { Stop(__func__); }
- (void)setMutableObjects:(BOOL)value { Stop(__func__); }
- (BOOL)unifyResults { Stop(__func__); }
- (void)setUnifyResults:(BOOL)value { Stop(__func__); }
- (CNContactSortOrder)sortOrder { Stop(__func__); }
- (void)setSortOrder:(CNContactSortOrder)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CNContactFormatter
+ (nonnull id<CNKeyDescriptor>)descriptorForRequiredKeysForStyle:(CNContactFormatterStyle)style { Stop(__func__); }
+ (id<CNKeyDescriptor>)descriptorForRequiredKeysForNameOrder { Stop(__func__); }
+ (id<CNKeyDescriptor>)descriptorForRequiredKeysForDelimiter { Stop(__func__); }
+ (nullable NSString *)stringFromContact:(nonnull CNContact *)contact style:(CNContactFormatterStyle)style { Stop(__func__); }
+ (nullable NSAttributedString *)attributedStringFromContact:(nonnull CNContact *)contact style:(CNContactFormatterStyle)style defaultAttributes:(nullable NSDictionary *)attributes { Stop(__func__); }
+ (CNContactDisplayNameOrder)nameOrderForContact:(nonnull CNContact *)contact { Stop(__func__); }
+ (nonnull NSString *)delimiterForContact:(nonnull CNContact *)contact { Stop(__func__); }
- (CNContactFormatterStyle)style { Stop(__func__); }
- (void)setStyle:(CNContactFormatterStyle)value { Stop(__func__); }
- (nullable NSString *)stringFromContact:(nonnull CNContact *)contact { Stop(__func__); }
- (nullable NSAttributedString *)attributedStringFromContact:(nonnull CNContact *)contact defaultAttributes:(nullable NSDictionary *)attributes { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CNContactProperty
- (CNContact *)contact { Stop(__func__); }
- (NSString *)key { Stop(__func__); }
- (id)value { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (NSString *)label { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CNContactRelation
+ (nonnull instancetype)contactRelationWithName:(nonnull NSString *)name { Stop(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CNContactStore
+ (CNAuthorizationStatus)authorizationStatusForEntityType:(CNEntityType)entityType { Stop(__func__); }
- (void)requestAccessForEntityType:(CNEntityType)entityType completionHandler:(nonnull void (^)(BOOL, NSError * _Nullable))completionHandler { Stop(__func__); }
- (nullable NSArray<CNContact *> *)unifiedContactsMatchingPredicate:(nonnull NSPredicate *)predicate keysToFetch:(nonnull NSArray<id<CNKeyDescriptor>> *)keys error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable CNContact *)unifiedContactWithIdentifier:(nonnull NSString *)identifier keysToFetch:(nonnull NSArray<id<CNKeyDescriptor>> *)keys error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable CNContact *)unifiedMeContactWithKeysToFetch:(nonnull NSArray<id<CNKeyDescriptor>> *)keys error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable CNFetchResult<NSEnumerator<CNContact *> *> *)enumeratorForContactFetchRequest:(nonnull CNContactFetchRequest *)request error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable CNFetchResult<NSEnumerator<CNChangeHistoryEvent *> *> *)enumeratorForChangeHistoryFetchRequest:(nonnull CNChangeHistoryFetchRequest *)request error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)enumerateContactsWithFetchRequest:(nonnull CNContactFetchRequest *)fetchRequest error:(NSError * _Nullable * _Nullable)error usingBlock:(nonnull void (^)(CNContact * _Nonnull __strong, BOOL * _Nonnull))block { Stop(__func__); }
- (nullable NSArray<CNGroup *> *)groupsMatchingPredicate:(nullable NSPredicate *)predicate error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable NSArray<CNContainer *> *)containersMatchingPredicate:(nullable NSPredicate *)predicate error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)executeSaveRequest:(nonnull CNSaveRequest *)saveRequest error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSData *)currentHistoryToken { Stop(__func__); }
- (nullable NSString *)defaultContainerIdentifier { Stop(__func__); }
@end

@implementation CNContactVCardSerialization
+ (nonnull id<CNKeyDescriptor>)descriptorForRequiredKeys { Stop(__func__); }
+ (nullable NSData *)dataWithContacts:(nonnull NSArray<CNContact *> *)contacts error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable NSArray<CNContact *> *)contactsWithData:(nonnull NSData *)data error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation CNContactsUserDefaults
+ (nonnull instancetype)sharedDefaults { Stop(__func__); }
- (CNContactSortOrder)sortOrder { Stop(__func__); }
- (NSString *)countryCode { Stop(__func__); }
@end

@implementation CNContainer
- (NSString *)identifier { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (CNContainerType)type { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForContainersWithIdentifiers:(nonnull NSArray<NSString *> *)identifiers { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForContainerOfContactWithIdentifier:(nonnull NSString *)contactIdentifier { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForContainerOfGroupWithIdentifier:(nonnull NSString *)groupIdentifier { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CNFetchRequest
@end

@implementation CNFetchResult
- (id)value { Stop(__func__); }
- (NSData *)currentHistoryToken { Stop(__func__); }
@end

@implementation CNGroup
- (NSString *)identifier { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForGroupsWithIdentifiers:(nonnull NSArray<NSString *> *)identifiers { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForSubgroupsInGroupWithIdentifier:(nonnull NSString *)parentGroupIdentifier { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForGroupsInContainerWithIdentifier:(nonnull NSString *)containerIdentifier { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (nonnull id)mutableCopyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CNInstantMessageAddress
- (NSString *)username { Stop(__func__); }
- (NSString *)service { Stop(__func__); }
- (nonnull instancetype)initWithUsername:(nonnull NSString *)username service:(nonnull NSString *)service { Stop(__func__); }
+ (nonnull NSString *)localizedStringForKey:(nonnull NSString *)key { Stop(__func__); }
+ (nonnull NSString *)localizedStringForService:(nonnull NSString *)service { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CNLabeledValue
- (NSString *)identifier { Stop(__func__); }
- (NSString *)label { Stop(__func__); }
- (id)value { Stop(__func__); }
+ (nonnull instancetype)labeledValueWithLabel:(nullable NSString *)label value:(nonnull id)value { Stop(__func__); }
- (nonnull instancetype)initWithLabel:(nullable NSString *)label value:(nonnull id)value { Stop(__func__); }
- (nonnull instancetype)labeledValueBySettingLabel:(nullable NSString *)label { Stop(__func__); }
- (nonnull instancetype)labeledValueBySettingValue:(nonnull id)value { Stop(__func__); }
- (nonnull instancetype)labeledValueBySettingLabel:(nullable NSString *)label value:(nonnull id)value { Stop(__func__); }
+ (nonnull NSString *)localizedStringForLabel:(nonnull NSString *)label { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CNMutableContact
- (CNContactType)contactType { Stop(__func__); }
- (void)setContactType:(CNContactType)value { Stop(__func__); }
- (NSString *)namePrefix { Stop(__func__); }
- (void)setNamePrefix:(NSString *)value { Stop(__func__); }
- (NSString *)givenName { Stop(__func__); }
- (void)setGivenName:(NSString *)value { Stop(__func__); }
- (NSString *)middleName { Stop(__func__); }
- (void)setMiddleName:(NSString *)value { Stop(__func__); }
- (NSString *)familyName { Stop(__func__); }
- (void)setFamilyName:(NSString *)value { Stop(__func__); }
- (NSString *)previousFamilyName { Stop(__func__); }
- (void)setPreviousFamilyName:(NSString *)value { Stop(__func__); }
- (NSString *)nameSuffix { Stop(__func__); }
- (void)setNameSuffix:(NSString *)value { Stop(__func__); }
- (NSString *)nickname { Stop(__func__); }
- (void)setNickname:(NSString *)value { Stop(__func__); }
- (NSString *)organizationName { Stop(__func__); }
- (void)setOrganizationName:(NSString *)value { Stop(__func__); }
- (NSString *)departmentName { Stop(__func__); }
- (void)setDepartmentName:(NSString *)value { Stop(__func__); }
- (NSString *)jobTitle { Stop(__func__); }
- (void)setJobTitle:(NSString *)value { Stop(__func__); }
- (NSString *)phoneticGivenName { Stop(__func__); }
- (void)setPhoneticGivenName:(NSString *)value { Stop(__func__); }
- (NSString *)phoneticMiddleName { Stop(__func__); }
- (void)setPhoneticMiddleName:(NSString *)value { Stop(__func__); }
- (NSString *)phoneticFamilyName { Stop(__func__); }
- (void)setPhoneticFamilyName:(NSString *)value { Stop(__func__); }
- (NSString *)phoneticOrganizationName { Stop(__func__); }
- (void)setPhoneticOrganizationName:(NSString *)value { Stop(__func__); }
- (NSString *)note { Stop(__func__); }
- (void)setNote:(NSString *)value { Stop(__func__); }
- (NSData *)imageData { Stop(__func__); }
- (void)setImageData:(NSData *)value { Stop(__func__); }
- (NSArray<CNLabeledValue<CNPhoneNumber *> *> *)phoneNumbers { Stop(__func__); }
- (void)setPhoneNumbers:(NSArray<CNLabeledValue<CNPhoneNumber *> *> *)value { Stop(__func__); }
- (NSArray<CNLabeledValue<NSString *> *> *)emailAddresses { Stop(__func__); }
- (void)setEmailAddresses:(NSArray<CNLabeledValue<NSString *> *> *)value { Stop(__func__); }
- (NSArray<CNLabeledValue<CNPostalAddress *> *> *)postalAddresses { Stop(__func__); }
- (void)setPostalAddresses:(NSArray<CNLabeledValue<CNPostalAddress *> *> *)value { Stop(__func__); }
- (NSArray<CNLabeledValue<NSString *> *> *)urlAddresses { Stop(__func__); }
- (void)setUrlAddresses:(NSArray<CNLabeledValue<NSString *> *> *)value { Stop(__func__); }
- (NSArray<CNLabeledValue<CNContactRelation *> *> *)contactRelations { Stop(__func__); }
- (void)setContactRelations:(NSArray<CNLabeledValue<CNContactRelation *> *> *)value { Stop(__func__); }
- (NSArray<CNLabeledValue<CNSocialProfile *> *> *)socialProfiles { Stop(__func__); }
- (void)setSocialProfiles:(NSArray<CNLabeledValue<CNSocialProfile *> *> *)value { Stop(__func__); }
- (NSArray<CNLabeledValue<CNInstantMessageAddress *> *> *)instantMessageAddresses { Stop(__func__); }
- (void)setInstantMessageAddresses:(NSArray<CNLabeledValue<CNInstantMessageAddress *> *> *)value { Stop(__func__); }
- (NSDateComponents *)birthday { Stop(__func__); }
- (void)setBirthday:(NSDateComponents *)value { Stop(__func__); }
- (NSDateComponents *)nonGregorianBirthday { Stop(__func__); }
- (void)setNonGregorianBirthday:(NSDateComponents *)value { Stop(__func__); }
- (NSArray<CNLabeledValue<NSDateComponents *> *> *)dates { Stop(__func__); }
- (void)setDates:(NSArray<CNLabeledValue<NSDateComponents *> *> *)value { Stop(__func__); }
@end

@implementation CNMutableGroup
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
@end

@implementation CNMutablePostalAddress
- (NSString *)street { Stop(__func__); }
- (void)setStreet:(NSString *)value { Stop(__func__); }
- (NSString *)subLocality { Stop(__func__); }
- (void)setSubLocality:(NSString *)value { Stop(__func__); }
- (NSString *)city { Stop(__func__); }
- (void)setCity:(NSString *)value { Stop(__func__); }
- (NSString *)subAdministrativeArea { Stop(__func__); }
- (void)setSubAdministrativeArea:(NSString *)value { Stop(__func__); }
- (NSString *)state { Stop(__func__); }
- (void)setState:(NSString *)value { Stop(__func__); }
- (NSString *)postalCode { Stop(__func__); }
- (void)setPostalCode:(NSString *)value { Stop(__func__); }
- (NSString *)country { Stop(__func__); }
- (void)setCountry:(NSString *)value { Stop(__func__); }
- (NSString *)ISOCountryCode { Stop(__func__); }
- (void)setISOCountryCode:(NSString *)value { Stop(__func__); }
@end

@implementation CNPhoneNumber
+ (nullable instancetype)phoneNumberWithStringValue:(nonnull NSString *)stringValue { Stop(__func__); }
- (nullable instancetype)initWithStringValue:(nonnull NSString *)string { Stop(__func__); }
- (null_unspecified instancetype)init { Stop(__func__); }
+ (null_unspecified instancetype)new { Stop(__func__); }
- (NSString *)stringValue { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CNPostalAddress
- (NSString *)street { Stop(__func__); }
- (NSString *)subLocality { Stop(__func__); }
- (NSString *)city { Stop(__func__); }
- (NSString *)subAdministrativeArea { Stop(__func__); }
- (NSString *)state { Stop(__func__); }
- (NSString *)postalCode { Stop(__func__); }
- (NSString *)country { Stop(__func__); }
- (NSString *)ISOCountryCode { Stop(__func__); }
+ (nonnull NSString *)localizedStringForKey:(nonnull NSString *)key { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (nonnull id)mutableCopyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CNPostalAddressFormatter
+ (nonnull NSString *)stringFromPostalAddress:(nonnull CNPostalAddress *)postalAddress style:(CNPostalAddressFormatterStyle)style { Stop(__func__); }
+ (nonnull NSAttributedString *)attributedStringFromPostalAddress:(nonnull CNPostalAddress *)postalAddress style:(CNPostalAddressFormatterStyle)style withDefaultAttributes:(nonnull NSDictionary *)attributes { Stop(__func__); }
- (CNPostalAddressFormatterStyle)style { Stop(__func__); }
- (void)setStyle:(CNPostalAddressFormatterStyle)value { Stop(__func__); }
- (nonnull NSString *)stringFromPostalAddress:(nonnull CNPostalAddress *)postalAddress { Stop(__func__); }
- (nonnull NSAttributedString *)attributedStringFromPostalAddress:(nonnull CNPostalAddress *)postalAddress withDefaultAttributes:(nonnull NSDictionary *)attributes { Stop(__func__); }
@end

@implementation CNSaveRequest
- (void)addContact:(nonnull CNMutableContact *)contact toContainerWithIdentifier:(nullable NSString *)identifier { Stop(__func__); }
- (void)updateContact:(nonnull CNMutableContact *)contact { Stop(__func__); }
- (void)deleteContact:(nonnull CNMutableContact *)contact { Stop(__func__); }
- (void)addGroup:(nonnull CNMutableGroup *)group toContainerWithIdentifier:(nullable NSString *)identifier { Stop(__func__); }
- (void)updateGroup:(nonnull CNMutableGroup *)group { Stop(__func__); }
- (void)deleteGroup:(nonnull CNMutableGroup *)group { Stop(__func__); }
- (void)addSubgroup:(nonnull CNGroup *)subgroup toGroup:(nonnull CNGroup *)group { Stop(__func__); }
- (void)removeSubgroup:(nonnull CNGroup *)subgroup fromGroup:(nonnull CNGroup *)group { Stop(__func__); }
- (void)addMember:(nonnull CNContact *)contact toGroup:(nonnull CNGroup *)group { Stop(__func__); }
- (void)removeMember:(nonnull CNContact *)contact fromGroup:(nonnull CNGroup *)group { Stop(__func__); }
- (NSString *)transactionAuthor { Stop(__func__); }
- (void)setTransactionAuthor:(NSString *)value { Stop(__func__); }
- (BOOL)shouldRefetchContacts { Stop(__func__); }
- (void)setShouldRefetchContacts:(BOOL)value { Stop(__func__); }
@end

@implementation CNSocialProfile
- (NSString *)urlString { Stop(__func__); }
- (NSString *)username { Stop(__func__); }
- (NSString *)userIdentifier { Stop(__func__); }
- (NSString *)service { Stop(__func__); }
- (nonnull instancetype)initWithUrlString:(nullable NSString *)urlString username:(nullable NSString *)username userIdentifier:(nullable NSString *)userIdentifier service:(nullable NSString *)service { Stop(__func__); }
+ (nonnull NSString *)localizedStringForKey:(nonnull NSString *)key { Stop(__func__); }
+ (nonnull NSString *)localizedStringForService:(nonnull NSString *)service { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end
