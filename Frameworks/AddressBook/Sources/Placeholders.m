// Placeholder bodies for what AddressBook declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <AddressBook/AddressBook.h>
#import <AddressBook/ABActions.h>
#import <AddressBook/ABActionsC.h>
#import <AddressBook/ABAddressBook.h>
#import <AddressBook/ABAddressBookC.h>
#import <AddressBook/ABGlobals.h>
#import <AddressBook/ABGlobalsC.h>
#import <AddressBook/ABGroup.h>
#import <AddressBook/ABImageLoading.h>
#import <AddressBook/ABMultiValue.h>
#import <AddressBook/ABPeoplePickerC.h>
#import <AddressBook/ABPeoplePickerView.h>
#import <AddressBook/ABPerson.h>
#import <AddressBook/ABPersonPicker.h>
#import <AddressBook/ABPersonPickerDelegate.h>
#import <AddressBook/ABPersonView.h>
#import <AddressBook/ABRecord.h>
#import <AddressBook/ABSearchElement.h>
#import <AddressBook/ABTypedefs.h>
#import <AddressBook/AddressBookUI.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Carbon\"");
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "AddressBook: %s is not implemented\n", name);
    abort();
}

CFIndex ABAddPropertiesAndTypes(ABAddressBookRef addressBook, CFStringRef recordType, CFDictionaryRef propertiesAndTypes) { Stop(__func__); }
bool ABAddRecord(ABAddressBookRef addressBook, ABRecordRef record) { Stop(__func__); }
CFIndex ABBeginLoadingImageDataForClient(ABPersonRef person, ABImageClientCallback callback, void *refcon) { Stop(__func__); }
void ABCancelLoadingImageDataForTag(CFIndex tag) { Stop(__func__); }
CFArrayRef ABCopyArrayOfAllGroups(ABAddressBookRef addressBook) { Stop(__func__); }
CFArrayRef ABCopyArrayOfAllPeople(ABAddressBookRef addressBook) { Stop(__func__); }
CFArrayRef ABCopyArrayOfMatchingRecords(ABAddressBookRef addressBook, ABSearchElementRef search) { Stop(__func__); }
CFArrayRef ABCopyArrayOfPropertiesForRecordType(ABAddressBookRef addressBook, CFStringRef recordType) { Stop(__func__); }
CFStringRef ABCopyDefaultCountryCode(ABAddressBookRef addressBook) { Stop(__func__); }
CFStringRef ABCopyLocalizedPropertyOrLabel(CFStringRef labelOrProperty) { Stop(__func__); }
ABRecordRef ABCopyRecordForUniqueId(ABAddressBookRef addressBook, CFStringRef uniqueId) { Stop(__func__); }
CFStringRef ABCopyRecordTypeFromUniqueId(ABAddressBookRef addressBook, CFStringRef uniqueId) { Stop(__func__); }
CFStringRef ABCreateFormattedAddressFromDictionary(ABAddressBookRef addressBook, CFDictionaryRef address) { Stop(__func__); }
ABPersonRef ABGetMe(ABAddressBookRef addressBook) { Stop(__func__); }
ABAddressBookRef ABGetSharedAddressBook(void) { Stop(__func__); }
bool ABGroupAddGroup(ABGroupRef group, ABGroupRef groupToAdd) { Stop(__func__); }
bool ABGroupAddMember(ABGroupRef group, ABPersonRef personToAdd) { Stop(__func__); }
CFArrayRef ABGroupCopyArrayOfAllMembers(ABGroupRef group) { Stop(__func__); }
CFArrayRef ABGroupCopyArrayOfAllSubgroups(ABGroupRef group) { Stop(__func__); }
CFStringRef ABGroupCopyDistributionIdentifier(ABGroupRef group, ABPersonRef person, CFStringRef property) { Stop(__func__); }
CFArrayRef ABGroupCopyParentGroups(ABGroupRef group) { Stop(__func__); }
ABGroupRef ABGroupCreate(void) { Stop(__func__); }
ABSearchElementRef ABGroupCreateSearchElement(CFStringRef property, CFStringRef label, CFStringRef key, CFTypeRef value, ABSearchComparison comparison) { Stop(__func__); }
bool ABGroupRemoveGroup(ABGroupRef group, ABGroupRef groupToRemove) { Stop(__func__); }
bool ABGroupRemoveMember(ABGroupRef group, ABPersonRef personToRemove) { Stop(__func__); }
bool ABGroupSetDistributionIdentifier(ABGroupRef group, ABPersonRef person, CFStringRef property, CFStringRef identifier) { Stop(__func__); }
bool ABHasUnsavedChanges(ABAddressBookRef addressBook) { Stop(__func__); }
NSString *ABLocalizedPropertyOrLabel(NSString *propertyOrLabel) { Stop(__func__); }
bool ABMultiValueAdd(ABMutableMultiValueRef multiValue, CFTypeRef value, CFStringRef label, CFStringRef *outIdentifier) { Stop(__func__); }
CFStringRef ABMultiValueCopyIdentifierAtIndex(ABMultiValueRef multiValue, CFIndex index) { Stop(__func__); }
CFStringRef ABMultiValueCopyLabelAtIndex(ABMultiValueRef multiValue, CFIndex index) { Stop(__func__); }
CFStringRef ABMultiValueCopyPrimaryIdentifier(ABMultiValueRef multiValue) { Stop(__func__); }
CFTypeRef ABMultiValueCopyValueAtIndex(ABMultiValueRef multiValue, CFIndex index) { Stop(__func__); }
CFIndex ABMultiValueCount(ABMultiValueRef multiValue) { Stop(__func__); }
ABMultiValueRef ABMultiValueCreate(void) { Stop(__func__); }
ABMultiValueRef ABMultiValueCreateCopy(ABMultiValueRef multiValue) { Stop(__func__); }
ABMutableMultiValueRef ABMultiValueCreateMutable(void) { Stop(__func__); }
ABMutableMultiValueRef ABMultiValueCreateMutableCopy(ABMultiValueRef multiValue) { Stop(__func__); }
CFIndex ABMultiValueIndexForIdentifier(ABMultiValueRef multiValue, CFStringRef identifier) { Stop(__func__); }
bool ABMultiValueInsert(ABMutableMultiValueRef multiValue, CFTypeRef value, CFStringRef label, CFIndex index, CFStringRef *outIdentifier) { Stop(__func__); }
ABPropertyType ABMultiValuePropertyType(ABMultiValueRef multiValue) { Stop(__func__); }
bool ABMultiValueRemove(ABMutableMultiValueRef multiValue, CFIndex index) { Stop(__func__); }
bool ABMultiValueReplaceLabel(ABMutableMultiValueRef multiValue, CFStringRef label, CFIndex index) { Stop(__func__); }
bool ABMultiValueReplaceValue(ABMutableMultiValueRef multiValue, CFTypeRef value, CFIndex index) { Stop(__func__); }
bool ABMultiValueSetPrimaryIdentifier(ABMutableMultiValueRef multiValue, CFStringRef identifier) { Stop(__func__); }
CFDataRef ABPersonCopyImageData(ABPersonRef person) { Stop(__func__); }
CFArrayRef ABPersonCopyParentGroups(ABPersonRef person) { Stop(__func__); }
CFDataRef ABPersonCopyVCardRepresentation(ABPersonRef person) { Stop(__func__); }
ABPersonRef ABPersonCreate(void) { Stop(__func__); }
ABSearchElementRef ABPersonCreateSearchElement(CFStringRef property, CFStringRef label, CFStringRef key, CFTypeRef value, ABSearchComparison comparison) { Stop(__func__); }
ABPersonRef ABPersonCreateWithVCardRepresentation(CFDataRef vCard) { Stop(__func__); }
bool ABPersonSetImageData(ABPersonRef person, CFDataRef imageData) { Stop(__func__); }
void ABPickerAddProperty(ABPickerRef inPicker, CFStringRef inProperty) { Stop(__func__); }
void ABPickerChangeAttributes(ABPickerRef inPicker, ABPickerAttributes inAttributesToSet, ABPickerAttributes inAttributesToClear) { Stop(__func__); }
void ABPickerClearSearchField(ABPickerRef inPicker) { Stop(__func__); }
CFStringRef ABPickerCopyColumnTitle(ABPickerRef inPicker, CFStringRef inProperty) { Stop(__func__); }
CFStringRef ABPickerCopyDisplayedProperty(ABPickerRef inPicker) { Stop(__func__); }
CFArrayRef ABPickerCopyProperties(ABPickerRef inPicker) { Stop(__func__); }
CFArrayRef ABPickerCopySelectedGroups(ABPickerRef inPicker) { Stop(__func__); }
CFArrayRef ABPickerCopySelectedIdentifiers(ABPickerRef inPicker, ABPersonRef inPerson) { Stop(__func__); }
CFArrayRef ABPickerCopySelectedRecords(ABPickerRef inPicker) { Stop(__func__); }
CFArrayRef ABPickerCopySelectedValues(ABPickerRef inPicker) { Stop(__func__); }
ABPickerRef ABPickerCreate(void) { Stop(__func__); }
void ABPickerDeselectAll(ABPickerRef inPicker) { Stop(__func__); }
void ABPickerDeselectGroup(ABPickerRef inPicker, ABGroupRef inGroup) { Stop(__func__); }
void ABPickerDeselectIdentifier(ABPickerRef inPicker, ABPersonRef inPerson, CFStringRef inIdentifier) { Stop(__func__); }
void ABPickerDeselectRecord(ABPickerRef inPicker, ABRecordRef inRecord) { Stop(__func__); }
void ABPickerEditInAddressBook(ABPickerRef inPicker) { Stop(__func__); }
ABPickerAttributes ABPickerGetAttributes(ABPickerRef inPicker) { Stop(__func__); }
EventTargetRef ABPickerGetDelegate(ABPickerRef inPicker) { Stop(__func__); }
void ABPickerGetFrame(ABPickerRef inPicker, HIRect *outFrame) { Stop(__func__); }
bool ABPickerIsVisible(ABPickerRef inPicker) { Stop(__func__); }
void ABPickerRemoveProperty(ABPickerRef inPicker, CFStringRef inProperty) { Stop(__func__); }
void ABPickerSelectGroup(ABPickerRef inPicker, ABGroupRef inGroup, bool inExtendSelection) { Stop(__func__); }
void ABPickerSelectIdentifier(ABPickerRef inPicker, ABPersonRef inPerson, CFStringRef inIdentifier, bool inExtendSelection) { Stop(__func__); }
void ABPickerSelectInAddressBook(ABPickerRef inPicker) { Stop(__func__); }
void ABPickerSelectRecord(ABPickerRef inPicker, ABRecordRef inRecord, bool inExtendSelection) { Stop(__func__); }
void ABPickerSetColumnTitle(ABPickerRef inPicker, CFStringRef inTitle, CFStringRef inProperty) { Stop(__func__); }
void ABPickerSetDelegate(ABPickerRef inPicker, EventTargetRef inDelegate) { Stop(__func__); }
void ABPickerSetDisplayedProperty(ABPickerRef inPicker, CFStringRef inProperty) { Stop(__func__); }
void ABPickerSetFrame(ABPickerRef inPicker, const HIRect *inFrame) { Stop(__func__); }
void ABPickerSetVisibility(ABPickerRef inPicker, bool visible) { Stop(__func__); }
CFStringRef ABRecordCopyRecordType(ABRecordRef record) { Stop(__func__); }
CFStringRef ABRecordCopyUniqueId(ABRecordRef record) { Stop(__func__); }
CFTypeRef ABRecordCopyValue(ABRecordRef record, CFStringRef property) { Stop(__func__); }
ABRecordRef ABRecordCreateCopy(ABRecordRef record) { Stop(__func__); }
bool ABRecordIsReadOnly(ABRecordRef record) { Stop(__func__); }
bool ABRecordRemoveValue(ABRecordRef record, CFStringRef property) { Stop(__func__); }
bool ABRecordSetValue(ABRecordRef record, CFStringRef property, CFTypeRef value) { Stop(__func__); }
CFIndex ABRemoveProperties(ABAddressBookRef addressBook, CFStringRef recordType, CFArrayRef properties) { Stop(__func__); }
bool ABRemoveRecord(ABAddressBookRef addressBook, ABRecordRef record) { Stop(__func__); }
bool ABSave(ABAddressBookRef addressBook) { Stop(__func__); }
ABSearchElementRef ABSearchElementCreateWithConjunction(ABSearchConjunction conjunction, CFArrayRef childrenSearchElement) { Stop(__func__); }
bool ABSearchElementMatchesRecord(ABSearchElementRef searchElement, ABRecordRef record) { Stop(__func__); }
void ABSetMe(ABAddressBookRef addressBook, ABPersonRef moi) { Stop(__func__); }
ABPropertyType ABTypeOfProperty(ABAddressBookRef addressBook, CFStringRef recordType, CFStringRef property) { Stop(__func__); }

@implementation ABAddressBook
+ (ABAddressBook *)sharedAddressBook { Stop(__func__); }
+ (ABAddressBook *)addressBook { Stop(__func__); }
- (NSArray *)recordsMatchingSearchElement:(ABSearchElement *)search { Stop(__func__); }
- (BOOL)save { Stop(__func__); }
- (BOOL)saveAndReturnError:(NSError * *)error { Stop(__func__); }
- (BOOL)hasUnsavedChanges { Stop(__func__); }
- (ABPerson *)me { Stop(__func__); }
- (void)setMe:(ABPerson *)moi { Stop(__func__); }
- (ABRecord *)recordForUniqueId:(NSString *)uniqueId { Stop(__func__); }
- (BOOL)addRecord:(ABRecord *)record error:(NSError * *)error { Stop(__func__); }
- (BOOL)addRecord:(ABRecord *)record { Stop(__func__); }
- (BOOL)removeRecord:(ABRecord *)record error:(NSError * *)error { Stop(__func__); }
- (BOOL)removeRecord:(ABRecord *)record { Stop(__func__); }
- (NSArray *)people { Stop(__func__); }
- (NSArray *)groups { Stop(__func__); }
- (NSString *)recordClassFromUniqueId:(NSString *)uniqueId { Stop(__func__); }
- (NSAttributedString *)formattedAddressFromDictionary:(NSDictionary *)address { Stop(__func__); }
- (NSString *)defaultCountryCode { Stop(__func__); }
- (NSInteger)defaultNameOrdering { Stop(__func__); }
@end

@implementation ABGroup
- (NSArray *)members { Stop(__func__); }
- (BOOL)addMember:(ABPerson *)person { Stop(__func__); }
- (BOOL)removeMember:(ABPerson *)person { Stop(__func__); }
- (NSArray *)subgroups { Stop(__func__); }
- (BOOL)addSubgroup:(ABGroup *)group { Stop(__func__); }
- (BOOL)removeSubgroup:(ABGroup *)group { Stop(__func__); }
- (NSArray *)parentGroups { Stop(__func__); }
- (BOOL)setDistributionIdentifier:(NSString *)identifier forProperty:(NSString *)property person:(ABPerson *)person { Stop(__func__); }
- (NSString *)distributionIdentifierForProperty:(NSString *)property person:(ABPerson *)person { Stop(__func__); }
+ (NSInteger)addPropertiesAndTypes:(NSDictionary *)properties { Stop(__func__); }
+ (NSInteger)removeProperties:(NSArray *)properties { Stop(__func__); }
+ (NSArray *)properties { Stop(__func__); }
+ (ABPropertyType)typeOfProperty:(NSString *)property { Stop(__func__); }
+ (ABSearchElement *)searchElementForProperty:(NSString *)property label:(NSString *)label key:(NSString *)key value:(id)value comparison:(ABSearchComparison)comparison { Stop(__func__); }
@end

@implementation ABMultiValue
- (NSUInteger)count { Stop(__func__); }
- (id)valueAtIndex:(NSUInteger)index { Stop(__func__); }
- (NSString *)labelAtIndex:(NSUInteger)index { Stop(__func__); }
- (NSString *)identifierAtIndex:(NSUInteger)index { Stop(__func__); }
- (NSUInteger)indexForIdentifier:(NSString *)identifier { Stop(__func__); }
- (NSString *)primaryIdentifier { Stop(__func__); }
- (ABPropertyType)propertyType { Stop(__func__); }
- (id)valueForIdentifier:(NSString *)identifier { Stop(__func__); }
- (id)labelForIdentifier:(NSString *)identifier { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (nonnull id)mutableCopyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (NSUInteger)countByEnumeratingWithState:(nonnull NSFastEnumerationState *)state objects:(__unsafe_unretained id _Nullable * _Nonnull)buffer count:(NSUInteger)len { Stop(__func__); }
@end

@implementation ABMutableMultiValue
- (NSString *)addValue:(id)value withLabel:(NSString *)label { Stop(__func__); }
- (NSString *)insertValue:(id)value withLabel:(NSString *)label atIndex:(NSUInteger)index { Stop(__func__); }
- (BOOL)removeValueAndLabelAtIndex:(NSUInteger)index { Stop(__func__); }
- (BOOL)replaceValueAtIndex:(NSUInteger)index withValue:(id)value { Stop(__func__); }
- (BOOL)replaceLabelAtIndex:(NSUInteger)index withLabel:(NSString *)label { Stop(__func__); }
- (BOOL)setPrimaryIdentifier:(NSString *)identifier { Stop(__func__); }
@end

@implementation ABPeoplePickerView
- (NSView *)accessoryView { Stop(__func__); }
- (void)setAccessoryView:(NSView *)value { Stop(__func__); }
- (ABPeoplePickerSelectionBehavior)valueSelectionBehavior { Stop(__func__); }
- (void)setValueSelectionBehavior:(ABPeoplePickerSelectionBehavior)value { Stop(__func__); }
- (BOOL)allowsGroupSelection { Stop(__func__); }
- (void)setAllowsGroupSelection:(BOOL)value { Stop(__func__); }
- (BOOL)allowsMultipleSelection { Stop(__func__); }
- (void)setAllowsMultipleSelection:(BOOL)value { Stop(__func__); }
- (void)addProperty:(NSString *)property { Stop(__func__); }
- (void)removeProperty:(NSString *)property { Stop(__func__); }
- (NSArray *)properties { Stop(__func__); }
- (void)setColumnTitle:(NSString *)title forProperty:(NSString *)property { Stop(__func__); }
- (NSString *)columnTitleForProperty:(NSString *)property { Stop(__func__); }
- (NSString *)displayedProperty { Stop(__func__); }
- (void)setDisplayedProperty:(NSString *)value { Stop(__func__); }
- (NSString *)autosaveName { Stop(__func__); }
- (void)setAutosaveName:(NSString *)value { Stop(__func__); }
- (NSArray *)selectedGroups { Stop(__func__); }
- (NSArray *)selectedRecords { Stop(__func__); }
- (NSArray *)selectedIdentifiersForPerson:(ABPerson *)person { Stop(__func__); }
- (void)selectGroup:(ABGroup *)group byExtendingSelection:(BOOL)extend { Stop(__func__); }
- (void)selectRecord:(ABRecord *)record byExtendingSelection:(BOOL)extend { Stop(__func__); }
- (void)selectIdentifier:(NSString *)identifier forPerson:(ABPerson *)person byExtendingSelection:(BOOL)extend { Stop(__func__); }
- (void)deselectGroup:(ABGroup *)group { Stop(__func__); }
- (void)deselectRecord:(ABRecord *)record { Stop(__func__); }
- (void)deselectIdentifier:(NSString *)identifier forPerson:(ABPerson *)person { Stop(__func__); }
- (void)deselectAll:(id)sender { Stop(__func__); }
- (void)clearSearchField:(id)sender { Stop(__func__); }
- (id)target { Stop(__func__); }
- (void)setTarget:(id)value { Stop(__func__); }
- (SEL)groupDoubleAction { Stop(__func__); }
- (void)setGroupDoubleAction:(SEL)value { Stop(__func__); }
- (SEL)nameDoubleAction { Stop(__func__); }
- (void)setNameDoubleAction:(SEL)value { Stop(__func__); }
- (NSArray *)selectedValues { Stop(__func__); }
- (void)editInAddressBook:(id)sender { Stop(__func__); }
- (void)selectInAddressBook:(id)sender { Stop(__func__); }
@end

@implementation ABPerson
- (NSArray *)parentGroups { Stop(__func__); }
- (NSArray *)linkedPeople { Stop(__func__); }
- (BOOL)setImageData:(NSData *)data { Stop(__func__); }
- (NSData *)imageData { Stop(__func__); }
- (NSInteger)beginLoadingImageDataForClient:(id<ABImageClient>)client { Stop(__func__); }
+ (void)cancelLoadingImageDataForTag:(NSInteger)tag { Stop(__func__); }
+ (NSInteger)addPropertiesAndTypes:(NSDictionary *)properties { Stop(__func__); }
+ (NSInteger)removeProperties:(NSArray *)properties { Stop(__func__); }
+ (NSArray *)properties { Stop(__func__); }
+ (ABPropertyType)typeOfProperty:(NSString *)property { Stop(__func__); }
+ (ABSearchElement *)searchElementForProperty:(NSString *)property label:(NSString *)label key:(NSString *)key value:(id)value comparison:(ABSearchComparison)comparison { Stop(__func__); }
- (id)initWithVCardRepresentation:(NSData *)vCardData { Stop(__func__); }
- (NSData *)vCardRepresentation { Stop(__func__); }
@end

@implementation ABPersonPicker
- (NSArray *)properties { Stop(__func__); }
- (void)setProperties:(NSArray *)value { Stop(__func__); }
- (id<ABPersonPickerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<ABPersonPickerDelegate>)value { Stop(__func__); }
- (void)showRelativeToRect:(NSRect)positioningRect ofView:(NSView *)positioningView preferredEdge:(NSRectEdge)preferredEdge { Stop(__func__); }
- (void)close { Stop(__func__); }
@end

@implementation ABPersonView
- (BOOL)editing { Stop(__func__); }
- (void)setEditing:(BOOL)value { Stop(__func__); }
- (ABPerson *)person { Stop(__func__); }
- (void)setPerson:(ABPerson *)value { Stop(__func__); }
- (BOOL)shouldShowLinkedPeople { Stop(__func__); }
- (void)setShouldShowLinkedPeople:(BOOL)value { Stop(__func__); }
@end

@implementation ABRecord
- (id)init { Stop(__func__); }
- (id)initWithAddressBook:(ABAddressBook *)addressBook { Stop(__func__); }
- (id)valueForProperty:(NSString *)property { Stop(__func__); }
- (BOOL)setValue:(id)value forProperty:(NSString *)property error:(NSError * *)error { Stop(__func__); }
- (BOOL)setValue:(id)value forProperty:(NSString *)property { Stop(__func__); }
- (BOOL)removeValueForProperty:(NSString *)property { Stop(__func__); }
- (BOOL)isReadOnly { Stop(__func__); }
- (NSString *)uniqueId { Stop(__func__); }
- (NSString *)displayName { Stop(__func__); }
@end

@implementation ABSearchElement
+ (ABSearchElement *)searchElementForConjunction:(ABSearchConjunction)conjuction children:(NSArray *)children { Stop(__func__); }
- (BOOL)matchesRecord:(ABRecord *)record { Stop(__func__); }
@end
