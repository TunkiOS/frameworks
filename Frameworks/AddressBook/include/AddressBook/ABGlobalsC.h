#pragma once
#include <os/availability.h>
#ifndef __OBJC__
#include <CoreFoundation/CoreFoundation.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__

extern const CFStringRef kABUIDProperty;
extern const CFStringRef kABCreationDateProperty;
extern const CFStringRef kABModificationDateProperty;
extern const CFStringRef kABFirstNameProperty;
extern const CFStringRef kABLastNameProperty;
extern const CFStringRef kABFirstNamePhoneticProperty;
extern const CFStringRef kABLastNamePhoneticProperty;
extern const CFStringRef kABNicknameProperty;
extern const CFStringRef kABMaidenNameProperty;
extern const CFStringRef kABBirthdayProperty;
extern const CFStringRef kABOrganizationProperty;
extern const CFStringRef kABJobTitleProperty;
extern const CFStringRef kABHomePageProperty;
extern const CFStringRef kABURLsProperty API_AVAILABLE(macos(10.4));
extern const CFStringRef kABHomePageLabel API_AVAILABLE(macos(10.4));
extern const CFStringRef kABCalendarURIsProperty API_AVAILABLE(macos(10.5));
extern const CFStringRef kABEmailProperty;
extern const CFStringRef kABEmailWorkLabel;
extern const CFStringRef kABEmailHomeLabel;
extern const CFStringRef kABAddressProperty;
extern const CFStringRef kABAddressStreetKey;
extern const CFStringRef kABAddressCityKey;
extern const CFStringRef kABAddressStateKey;
extern const CFStringRef kABAddressZIPKey;
extern const CFStringRef kABAddressCountryKey;
extern const CFStringRef kABAddressCountryCodeKey;
extern const CFStringRef kABAddressHomeLabel;
extern const CFStringRef kABAddressWorkLabel;
extern const CFStringRef kABOtherDatesProperty API_AVAILABLE(macos(10.3));
extern const CFStringRef kABAnniversaryLabel API_AVAILABLE(macos(10.3));
extern const CFStringRef kABRelatedNamesProperty API_AVAILABLE(macos(10.3));
extern const CFStringRef kABFatherLabel API_AVAILABLE(macos(10.3));
extern const CFStringRef kABMotherLabel API_AVAILABLE(macos(10.3));
extern const CFStringRef kABParentLabel API_AVAILABLE(macos(10.3));
extern const CFStringRef kABBrotherLabel API_AVAILABLE(macos(10.3));
extern const CFStringRef kABSisterLabel API_AVAILABLE(macos(10.3));
extern const CFStringRef kABChildLabel API_AVAILABLE(macos(10.3));
extern const CFStringRef kABFriendLabel API_AVAILABLE(macos(10.3));
extern const CFStringRef kABSpouseLabel API_AVAILABLE(macos(10.3));
extern const CFStringRef kABPartnerLabel API_AVAILABLE(macos(10.3));
extern const CFStringRef kABAssistantLabel API_AVAILABLE(macos(10.3));
extern const CFStringRef kABManagerLabel API_AVAILABLE(macos(10.3));
extern const CFStringRef kABDepartmentProperty API_AVAILABLE(macos(10.3));
extern const CFStringRef kABPersonFlags API_AVAILABLE(macos(10.3));

#define kABShowAsMask 000007
#define kABShowAsPerson 000000
#define kABShowAsCompany 000001
#define kABNameOrderingMask 000070
#define kABDefaultNameOrdering 000000
#define kABFirstNameFirst 000040
#define kABLastNameFirst 000020

extern const CFStringRef kABPhoneProperty;
extern const CFStringRef kABPhoneWorkLabel;
extern const CFStringRef kABPhoneHomeLabel;
extern const CFStringRef kABPhoneMobileLabel;
extern const CFStringRef kABPhoneMainLabel;
extern const CFStringRef kABPhoneHomeFAXLabel;
extern const CFStringRef kABPhoneWorkFAXLabel;
extern const CFStringRef kABPhonePagerLabel;
extern const CFStringRef kABAIMInstantProperty API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const CFStringRef kABAIMWorkLabel API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const CFStringRef kABAIMHomeLabel API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const CFStringRef kABJabberInstantProperty API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const CFStringRef kABJabberWorkLabel API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const CFStringRef kABJabberHomeLabel API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const CFStringRef kABMSNInstantProperty API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const CFStringRef kABMSNWorkLabel API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const CFStringRef kABMSNHomeLabel API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const CFStringRef kABYahooInstantProperty API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const CFStringRef kABYahooWorkLabel API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const CFStringRef kABYahooHomeLabel API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const CFStringRef kABICQInstantProperty API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const CFStringRef kABICQWorkLabel API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const CFStringRef kABICQHomeLabel API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern const CFStringRef kABInstantMessageProperty API_AVAILABLE(macos(10.7));
extern const CFStringRef kABInstantMessageUsernameKey API_AVAILABLE(macos(10.7));
extern const CFStringRef kABInstantMessageServiceKey API_AVAILABLE(macos(10.7));
extern const CFStringRef kABInstantMessageServiceAIM API_AVAILABLE(macos(10.7));
extern const CFStringRef kABInstantMessageServiceFacebook API_AVAILABLE(macos(10.7));
extern const CFStringRef kABInstantMessageServiceGaduGadu API_AVAILABLE(macos(10.7));
extern const CFStringRef kABInstantMessageServiceGoogleTalk API_AVAILABLE(macos(10.7));
extern const CFStringRef kABInstantMessageServiceICQ API_AVAILABLE(macos(10.7));
extern const CFStringRef kABInstantMessageServiceJabber API_AVAILABLE(macos(10.7));
extern const CFStringRef kABInstantMessageServiceMSN API_AVAILABLE(macos(10.7));
extern const CFStringRef kABInstantMessageServiceQQ API_AVAILABLE(macos(10.7));
extern const CFStringRef kABInstantMessageServiceSkype API_AVAILABLE(macos(10.7));
extern const CFStringRef kABInstantMessageServiceYahoo API_AVAILABLE(macos(10.7));
extern const CFStringRef kABNoteProperty;
extern const CFStringRef kABMiddleNameProperty;
extern const CFStringRef kABMiddleNamePhoneticProperty;
extern const CFStringRef kABTitleProperty;
extern const CFStringRef kABSuffixProperty;
extern const CFStringRef kABGroupNameProperty;
extern const CFStringRef kABWorkLabel;
extern const CFStringRef kABHomeLabel;
extern const CFStringRef kABOtherLabel;
extern const CFStringRef kABMobileMeLabel API_AVAILABLE(macos(10.7));
extern const CFStringRef kABPersonRecordType;
extern const CFStringRef kABGroupRecordType;
extern const CFStringRef kABDatabaseChangedNotification;
extern const CFStringRef kABDatabaseChangedExternallyNotification;
extern const CFStringRef kABInsertedRecords API_AVAILABLE(macos(10.3));
extern const CFStringRef kABUpdatedRecords API_AVAILABLE(macos(10.3));
extern const CFStringRef kABDeletedRecords API_AVAILABLE(macos(10.3));
#endif

#ifdef __cplusplus
}
#endif
