#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <AddressBook/ABTypedefs.h>
#include <AddressBook/ABGlobalsC.h>

typedef void *ABRecordRef;

#ifdef __cplusplus
extern "C" {
#endif

struct __ABPerson;
typedef struct __ABPerson *ABPersonRef;
struct __ABGroup;
typedef struct __ABGroup *ABGroupRef;
struct __ABSearchElementRef;
typedef struct __ABSearchElementRef *ABSearchElementRef;
struct __ABAddressBookRef;
typedef struct __ABAddressBookRef *ABAddressBookRef;
struct __ABMultiValue;
typedef const struct __ABMultiValue *ABMultiValueRef;
typedef struct __ABMultiValue *ABMutableMultiValueRef;
extern ABAddressBookRef ABGetSharedAddressBook(void);
extern CFArrayRef ABCopyArrayOfMatchingRecords(ABAddressBookRef addressBook, ABSearchElementRef search);
extern bool ABSave(ABAddressBookRef addressBook);
extern bool ABHasUnsavedChanges(ABAddressBookRef addressBook);
extern ABPersonRef ABGetMe(ABAddressBookRef addressBook);
extern void ABSetMe(ABAddressBookRef addressBook, ABPersonRef moi);
extern CFStringRef ABCopyRecordTypeFromUniqueId(ABAddressBookRef addressBook, CFStringRef uniqueId) API_AVAILABLE(macos(10.3));
extern CFIndex ABAddPropertiesAndTypes(ABAddressBookRef addressBook, CFStringRef recordType, CFDictionaryRef propertiesAndTypes);
extern CFIndex ABRemoveProperties(ABAddressBookRef addressBook, CFStringRef recordType, CFArrayRef properties);
extern CFArrayRef ABCopyArrayOfPropertiesForRecordType(ABAddressBookRef addressBook, CFStringRef recordType);
extern ABPropertyType ABTypeOfProperty(ABAddressBookRef addressBook, CFStringRef recordType, CFStringRef property);
extern ABRecordRef ABCopyRecordForUniqueId(ABAddressBookRef addressBook, CFStringRef uniqueId);
extern bool ABAddRecord(ABAddressBookRef addressBook, ABRecordRef record);
extern bool ABRemoveRecord(ABAddressBookRef addressBook, ABRecordRef record);
extern CFArrayRef ABCopyArrayOfAllPeople(ABAddressBookRef addressBook);
extern CFArrayRef ABCopyArrayOfAllGroups(ABAddressBookRef addressBook);
extern ABRecordRef ABRecordCreateCopy(ABRecordRef record) API_AVAILABLE(macos(10.4));
extern CFStringRef ABRecordCopyRecordType(ABRecordRef record);
extern CFTypeRef ABRecordCopyValue(ABRecordRef record, CFStringRef property);
extern bool ABRecordSetValue(ABRecordRef record, CFStringRef property, CFTypeRef value);
extern bool ABRecordRemoveValue(ABRecordRef record, CFStringRef property);
extern bool ABRecordIsReadOnly(ABRecordRef record) API_AVAILABLE(macos(10.4));
extern CFStringRef ABRecordCopyUniqueId(ABRecordRef record);
extern ABPersonRef ABPersonCreate(void);
extern ABPersonRef ABPersonCreateWithVCardRepresentation(CFDataRef vCard);
extern CFDataRef ABPersonCopyVCardRepresentation(ABPersonRef person);
extern CFArrayRef ABPersonCopyParentGroups(ABPersonRef person);
extern ABSearchElementRef ABPersonCreateSearchElement(CFStringRef property, CFStringRef label, CFStringRef key, CFTypeRef value, ABSearchComparison comparison);
extern ABGroupRef ABGroupCreate(void);
extern CFArrayRef ABGroupCopyArrayOfAllMembers(ABGroupRef group);
extern bool ABGroupAddMember(ABGroupRef group, ABPersonRef personToAdd);
extern bool ABGroupRemoveMember(ABGroupRef group, ABPersonRef personToRemove);
extern CFArrayRef ABGroupCopyArrayOfAllSubgroups(ABGroupRef group);
extern bool ABGroupAddGroup(ABGroupRef group, ABGroupRef groupToAdd);
extern bool ABGroupRemoveGroup(ABGroupRef group, ABGroupRef groupToRemove);
extern CFArrayRef ABGroupCopyParentGroups(ABGroupRef group);
extern bool ABGroupSetDistributionIdentifier(ABGroupRef group, ABPersonRef person, CFStringRef property, CFStringRef identifier);
extern CFStringRef ABGroupCopyDistributionIdentifier(ABGroupRef group, ABPersonRef person, CFStringRef property);
extern ABSearchElementRef ABGroupCreateSearchElement(CFStringRef property, CFStringRef label, CFStringRef key, CFTypeRef value, ABSearchComparison comparison);
extern ABSearchElementRef ABSearchElementCreateWithConjunction(ABSearchConjunction conjunction, CFArrayRef childrenSearchElement);
extern bool ABSearchElementMatchesRecord(ABSearchElementRef searchElement, ABRecordRef record);
extern ABMultiValueRef ABMultiValueCreate(void);
extern CFIndex ABMultiValueCount(ABMultiValueRef multiValue);
extern CFTypeRef ABMultiValueCopyValueAtIndex(ABMultiValueRef multiValue, CFIndex index);
extern CFStringRef ABMultiValueCopyLabelAtIndex(ABMultiValueRef multiValue, CFIndex index);
extern CFStringRef ABMultiValueCopyPrimaryIdentifier(ABMultiValueRef multiValue);
extern CFIndex ABMultiValueIndexForIdentifier(ABMultiValueRef multiValue, CFStringRef identifier);
extern CFStringRef ABMultiValueCopyIdentifierAtIndex(ABMultiValueRef multiValue, CFIndex index);
extern ABPropertyType ABMultiValuePropertyType(ABMultiValueRef multiValue);
extern ABMultiValueRef ABMultiValueCreateCopy(ABMultiValueRef multiValue);
extern ABMutableMultiValueRef ABMultiValueCreateMutable(void);
extern bool ABMultiValueAdd(ABMutableMultiValueRef multiValue, CFTypeRef value, CFStringRef label, CFStringRef *outIdentifier);
extern bool ABMultiValueInsert(ABMutableMultiValueRef multiValue, CFTypeRef value, CFStringRef label, CFIndex index, CFStringRef *outIdentifier);
extern bool ABMultiValueRemove(ABMutableMultiValueRef multiValue, CFIndex index);
extern bool ABMultiValueReplaceValue(ABMutableMultiValueRef multiValue, CFTypeRef value, CFIndex index);
extern bool ABMultiValueReplaceLabel(ABMutableMultiValueRef multiValue, CFStringRef label, CFIndex index);
extern bool ABMultiValueSetPrimaryIdentifier(ABMutableMultiValueRef multiValue, CFStringRef identifier);
extern ABMutableMultiValueRef ABMultiValueCreateMutableCopy(ABMultiValueRef multiValue);
extern CFStringRef ABCopyLocalizedPropertyOrLabel(CFStringRef labelOrProperty);
extern CFStringRef ABCreateFormattedAddressFromDictionary(ABAddressBookRef addressBook, CFDictionaryRef address) API_AVAILABLE(macos(10.3));
extern CFStringRef ABCopyDefaultCountryCode(ABAddressBookRef addressBook) API_AVAILABLE(macos(10.3));
extern bool ABPersonSetImageData(ABPersonRef person, CFDataRef imageData);
extern CFDataRef ABPersonCopyImageData(ABPersonRef person);
typedef void (*ABImageClientCallback)(CFDataRef, CFIndex, void *);
extern CFIndex ABBeginLoadingImageDataForClient(ABPersonRef person, ABImageClientCallback callback, void *refcon);
extern void ABCancelLoadingImageDataForTag(CFIndex tag);

#ifdef __cplusplus
}
#endif
