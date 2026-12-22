#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const kABUIDProperty;
extern NSString *const kABCreationDateProperty;
extern NSString *const kABModificationDateProperty;
extern NSString *const kABFirstNameProperty;
extern NSString *const kABLastNameProperty;
extern NSString *const kABFirstNamePhoneticProperty;
extern NSString *const kABLastNamePhoneticProperty;
extern NSString *const kABNicknameProperty;
extern NSString *const kABMaidenNameProperty;
extern NSString *const kABBirthdayProperty;
extern NSString *const kABBirthdayComponentsProperty API_AVAILABLE(macos(10.7));
extern NSString *const kABAlternateBirthdayComponentsProperty;
extern NSString *const kABOrganizationProperty;
extern NSString *const kABOrganizationPhoneticProperty;
extern NSString *const kABJobTitleProperty;
extern NSString *const kABHomePageProperty;
extern NSString *const kABURLsProperty API_AVAILABLE(macos(10.4));
extern NSString *const kABHomePageLabel API_AVAILABLE(macos(10.4));
extern NSString *const kABCalendarURIsProperty API_AVAILABLE(macos(10.5));
extern NSString *const kABEmailProperty;
extern NSString *const kABEmailWorkLabel;
extern NSString *const kABEmailHomeLabel;
extern NSString *const kABEmailMobileMeLabel;
extern NSString *const kABAddressProperty;
extern NSString *const kABAddressStreetKey;
extern NSString *const kABAddressCityKey;
extern NSString *const kABAddressStateKey;
extern NSString *const kABAddressZIPKey;
extern NSString *const kABAddressCountryKey;
extern NSString *const kABAddressCountryCodeKey;
extern NSString *const kABAddressHomeLabel;
extern NSString *const kABAddressWorkLabel;
extern NSString *const kABOtherDatesProperty API_AVAILABLE(macos(10.3));
extern NSString *const kABOtherDateComponentsProperty API_AVAILABLE(macos(10.7));
extern NSString *const kABAnniversaryLabel API_AVAILABLE(macos(10.3));
extern NSString *const kABRelatedNamesProperty API_AVAILABLE(macos(10.3));
extern NSString *const kABFatherLabel API_AVAILABLE(macos(10.3));
extern NSString *const kABMotherLabel API_AVAILABLE(macos(10.3));
extern NSString *const kABParentLabel API_AVAILABLE(macos(10.3));
extern NSString *const kABBrotherLabel API_AVAILABLE(macos(10.3));
extern NSString *const kABSisterLabel API_AVAILABLE(macos(10.3));
extern NSString *const kABChildLabel API_AVAILABLE(macos(10.3));
extern NSString *const kABFriendLabel API_AVAILABLE(macos(10.3));
extern NSString *const kABSpouseLabel API_AVAILABLE(macos(10.3));
extern NSString *const kABPartnerLabel API_AVAILABLE(macos(10.3));
extern NSString *const kABAssistantLabel API_AVAILABLE(macos(10.3));
extern NSString *const kABManagerLabel API_AVAILABLE(macos(10.3));
extern NSString *const kABDepartmentProperty API_AVAILABLE(macos(10.3));
extern NSString *const kABPersonFlags API_AVAILABLE(macos(10.3));

#define kABShowAsMask 000007
#define kABShowAsPerson 000000
#define kABShowAsCompany 000001
#define kABShowAsResource 000002
#define kABShowAsRoom 000003
#define kABNameOrderingMask 000070
#define kABDefaultNameOrdering 000000
#define kABFirstNameFirst 000040
#define kABLastNameFirst 000020

extern NSString *const kABPhoneProperty;
extern NSString *const kABPhoneWorkLabel;
extern NSString *const kABPhoneHomeLabel;
extern NSString *const kABPhoneiPhoneLabel;
extern NSString *const kABPhoneMobileLabel;
extern NSString *const kABPhoneMainLabel;
extern NSString *const kABPhoneHomeFAXLabel;
extern NSString *const kABPhoneWorkFAXLabel;
extern NSString *const kABPhonePagerLabel;
extern NSString *const kABAIMInstantProperty API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern NSString *const kABAIMWorkLabel API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern NSString *const kABAIMHomeLabel API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern NSString *const kABAIMMobileMeLabel API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern NSString *const kABJabberInstantProperty API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern NSString *const kABJabberWorkLabel API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern NSString *const kABJabberHomeLabel API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern NSString *const kABMSNInstantProperty API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern NSString *const kABMSNWorkLabel API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern NSString *const kABMSNHomeLabel API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern NSString *const kABYahooInstantProperty API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern NSString *const kABYahooWorkLabel API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern NSString *const kABYahooHomeLabel API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern NSString *const kABICQInstantProperty API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern NSString *const kABICQWorkLabel API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern NSString *const kABICQHomeLabel API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern NSString *const kABInstantMessageProperty API_AVAILABLE(macos(10.7));
extern NSString *const kABInstantMessageUsernameKey API_AVAILABLE(macos(10.7));
extern NSString *const kABInstantMessageServiceKey API_AVAILABLE(macos(10.7));
extern NSString *const kABInstantMessageServiceAIM API_AVAILABLE(macos(10.7));
extern NSString *const kABInstantMessageServiceFacebook API_AVAILABLE(macos(10.7));
extern NSString *const kABInstantMessageServiceGaduGadu API_AVAILABLE(macos(10.7));
extern NSString *const kABInstantMessageServiceGoogleTalk API_AVAILABLE(macos(10.7));
extern NSString *const kABInstantMessageServiceICQ API_AVAILABLE(macos(10.7));
extern NSString *const kABInstantMessageServiceJabber API_AVAILABLE(macos(10.7));
extern NSString *const kABInstantMessageServiceMSN API_AVAILABLE(macos(10.7));
extern NSString *const kABInstantMessageServiceQQ API_AVAILABLE(macos(10.7));
extern NSString *const kABInstantMessageServiceSkype API_AVAILABLE(macos(10.7));
extern NSString *const kABInstantMessageServiceYahoo API_AVAILABLE(macos(10.7));
extern NSString *const kABSocialProfileProperty API_AVAILABLE(macos(10.7));
extern NSString *const kABSocialProfileURLKey API_AVAILABLE(macos(10.7));
extern NSString *const kABSocialProfileUsernameKey API_AVAILABLE(macos(10.7));
extern NSString *const kABSocialProfileUserIdentifierKey API_AVAILABLE(macos(10.7));
extern NSString *const kABSocialProfileServiceKey API_AVAILABLE(macos(10.7));
extern NSString *const kABSocialProfileServiceTwitter API_AVAILABLE(macos(10.7));
extern NSString *const kABSocialProfileServiceFacebook API_AVAILABLE(macos(10.7));
extern NSString *const kABSocialProfileServiceLinkedIn API_AVAILABLE(macos(10.7));
extern NSString *const kABSocialProfileServiceFlickr API_AVAILABLE(macos(10.7));
extern NSString *const kABSocialProfileServiceMySpace API_AVAILABLE(macos(10.7));
extern NSString *const kABSocialProfileServiceSinaWeibo API_AVAILABLE(macos(10.8));
extern NSString *const kABSocialProfileServiceTencentWeibo API_AVAILABLE(macos(10.9));
extern NSString *const kABSocialProfileServiceYelp API_AVAILABLE(macos(10.9));
extern NSString *const kABNoteProperty;
extern NSString *const kABMiddleNameProperty;
extern NSString *const kABMiddleNamePhoneticProperty;
extern NSString *const kABTitleProperty;
extern NSString *const kABSuffixProperty;
extern NSString *const kABGroupNameProperty;
extern NSString *const kABWorkLabel;
extern NSString *const kABHomeLabel;
extern NSString *const kABOtherLabel;
extern NSString *const kABMobileMeLabel API_AVAILABLE(macos(10.7));
extern NSString *const kABDatabaseChangedNotification;
extern NSString *const kABDatabaseChangedExternallyNotification;
extern NSString *const kABInsertedRecords API_AVAILABLE(macos(10.3));
extern NSString *const kABUpdatedRecords API_AVAILABLE(macos(10.3));
extern NSString *const kABDeletedRecords API_AVAILABLE(macos(10.3));
NSString *ABLocalizedPropertyOrLabel(NSString *propertyOrLabel);

#ifdef __cplusplus
}
#endif
