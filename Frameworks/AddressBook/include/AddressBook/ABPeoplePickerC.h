#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <AddressBook/ABAddressBookC.h>
#include <Carbon/Carbon.h>

#ifdef __cplusplus
extern "C" {
#endif

struct OpaqueABPicker;
typedef struct OpaqueABPicker *ABPickerRef;
extern ABPickerRef ABPickerCreate(void) API_AVAILABLE(macos(10.3));
extern void ABPickerSetFrame(ABPickerRef inPicker, const HIRect *inFrame) API_AVAILABLE(macos(10.3));
extern void ABPickerGetFrame(ABPickerRef inPicker, HIRect *outFrame) API_AVAILABLE(macos(10.3));
extern void ABPickerSetVisibility(ABPickerRef inPicker, bool visible) API_AVAILABLE(macos(10.3));
extern bool ABPickerIsVisible(ABPickerRef inPicker) API_AVAILABLE(macos(10.3));

enum {
    kABPickerSingleValueSelection = 1 << 0,
    kABPickerMultipleValueSelection = 1 << 1,
    kABPickerAllowGroupSelection = 1 << 2,
    kABPickerAllowMultipleSelection = 1 << 3
};
typedef OptionBits ABPickerAttributes;
extern ABPickerAttributes ABPickerGetAttributes(ABPickerRef inPicker) API_AVAILABLE(macos(10.3));
extern void ABPickerChangeAttributes(ABPickerRef inPicker, ABPickerAttributes inAttributesToSet, ABPickerAttributes inAttributesToClear) API_AVAILABLE(macos(10.3));
extern void ABPickerAddProperty(ABPickerRef inPicker, CFStringRef inProperty) API_AVAILABLE(macos(10.3));
extern void ABPickerRemoveProperty(ABPickerRef inPicker, CFStringRef inProperty) API_AVAILABLE(macos(10.3));
extern CFArrayRef ABPickerCopyProperties(ABPickerRef inPicker) API_AVAILABLE(macos(10.3));
extern void ABPickerSetColumnTitle(ABPickerRef inPicker, CFStringRef inTitle, CFStringRef inProperty) API_AVAILABLE(macos(10.3));
extern CFStringRef ABPickerCopyColumnTitle(ABPickerRef inPicker, CFStringRef inProperty) API_AVAILABLE(macos(10.3));
extern void ABPickerSetDisplayedProperty(ABPickerRef inPicker, CFStringRef inProperty) API_AVAILABLE(macos(10.3));
extern CFStringRef ABPickerCopyDisplayedProperty(ABPickerRef inPicker) API_AVAILABLE(macos(10.3));
extern CFArrayRef ABPickerCopySelectedGroups(ABPickerRef inPicker) API_AVAILABLE(macos(10.3));
extern CFArrayRef ABPickerCopySelectedRecords(ABPickerRef inPicker) API_AVAILABLE(macos(10.3));
extern CFArrayRef ABPickerCopySelectedIdentifiers(ABPickerRef inPicker, ABPersonRef inPerson) API_AVAILABLE(macos(10.3));
extern CFArrayRef ABPickerCopySelectedValues(ABPickerRef inPicker) API_AVAILABLE(macos(10.3));
extern void ABPickerSelectGroup(ABPickerRef inPicker, ABGroupRef inGroup, bool inExtendSelection) API_AVAILABLE(macos(10.3));
extern void ABPickerSelectRecord(ABPickerRef inPicker, ABRecordRef inRecord, bool inExtendSelection) API_AVAILABLE(macos(10.3));
extern void ABPickerSelectIdentifier(ABPickerRef inPicker, ABPersonRef inPerson, CFStringRef inIdentifier, bool inExtendSelection) API_AVAILABLE(macos(10.3));
extern void ABPickerDeselectGroup(ABPickerRef inPicker, ABGroupRef inGroup) API_AVAILABLE(macos(10.3));
extern void ABPickerDeselectRecord(ABPickerRef inPicker, ABRecordRef inRecord) API_AVAILABLE(macos(10.3));
extern void ABPickerDeselectIdentifier(ABPickerRef inPicker, ABPersonRef inPerson, CFStringRef inIdentifier) API_AVAILABLE(macos(10.3));
extern void ABPickerDeselectAll(ABPickerRef inPicker) API_AVAILABLE(macos(10.3));

enum {
    kEventClassABPeoplePicker = 'abpp'
};

enum {
    kEventABPeoplePickerGroupSelectionChanged = 1,
    kEventABPeoplePickerNameSelectionChanged = 2,
    kEventABPeoplePickerValueSelectionChanged = 3,
    kEventABPeoplePickerDisplayedPropertyChanged = 4,
    kEventABPeoplePickerGroupDoubleClicked = 5,
    kEventABPeoplePickerNameDoubleClicked = 6
};

enum {
    kEventParamABPickerRef = 'abpp'
};
extern void ABPickerSetDelegate(ABPickerRef inPicker, EventTargetRef inDelegate) API_AVAILABLE(macos(10.3));
extern EventTargetRef ABPickerGetDelegate(ABPickerRef inPicker) API_AVAILABLE(macos(10.3));
extern void ABPickerClearSearchField(ABPickerRef inPicker) API_AVAILABLE(macos(10.3));
extern void ABPickerEditInAddressBook(ABPickerRef inPicker) API_AVAILABLE(macos(10.3));
extern void ABPickerSelectInAddressBook(ABPickerRef inPicker) API_AVAILABLE(macos(10.3));

#ifdef __cplusplus
}
#endif
