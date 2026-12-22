// The constants AddressBook exports, with the values the installed library holds.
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

NSString *ABAddressBookErrorDomain = @"ABAddressBookErrorDomain";
NSString *ABMultiValueIdentifiersErrorKey = @"ABMultiValueIdentifiersErrorKey";
NSString *const ABPeoplePickerDisplayedPropertyDidChangeNotification = @"ABPeoplePickerDisplayedPropertyDidChangeNotification";
NSString *const ABPeoplePickerGroupSelectionDidChangeNotification = @"ABPeoplePickerGroupSelectionDidChangeNotification";
NSString *const ABPeoplePickerNameSelectionDidChangeNotification = @"ABPeoplePickerNameSelectionDidChangeNotification";
NSString *const ABPeoplePickerValueSelectionDidChangeNotification = @"ABPeoplePickerValueSelectionDidChangeNotification";
NSString *const kABAIMHomeLabel = @"_$!<Home>!$_";
NSString *const kABAIMInstantProperty = @"AIMInstant";
NSString *const kABAIMMobileMeLabel = @"MobileMe";
NSString *const kABAIMWorkLabel = @"_$!<Work>!$_";
NSString *const kABAddressCityKey = @"City";
NSString *const kABAddressCountryCodeKey = @"CountryCode";
NSString *const kABAddressCountryKey = @"Country";
NSString *const kABAddressHomeLabel = @"_$!<Home>!$_";
NSString *const kABAddressProperty = @"Address";
NSString *const kABAddressStateKey = @"State";
NSString *const kABAddressStreetKey = @"Street";
NSString *const kABAddressWorkLabel = @"_$!<Work>!$_";
NSString *const kABAddressZIPKey = @"ZIP";
NSString *const kABAlternateBirthdayComponentsProperty = @"AlternateBirthdayComponents";
NSString *const kABAnniversaryLabel = @"_$!<Anniversary>!$_";
NSString *const kABAssistantLabel = @"_$!<Assistant>!$_";
NSString *const kABBirthdayComponentsProperty = @"BirthdayComponents";
NSString *const kABBirthdayProperty = @"Birthday";
NSString *const kABBrotherLabel = @"_$!<Brother>!$_";
NSString *const kABCalendarURIsProperty = @"calendarURIs";
NSString *const kABChildLabel = @"_$!<Child>!$_";
NSString *const kABCreationDateProperty = @"Creation";
NSString *const kABDatabaseChangedExternallyNotification = @"ABDatabaseChangedExternallyNotification";
NSString *const kABDatabaseChangedNotification = @"ABDatabaseChangedNotification";
NSString *const kABDeletedRecords = @"ABDeletedRecords";
NSString *const kABDepartmentProperty = @"ABDepartment";
NSString *const kABEmailHomeLabel = @"_$!<Home>!$_";
NSString *const kABEmailMobileMeLabel = @"MobileMe";
NSString *const kABEmailProperty = @"Email";
NSString *const kABEmailWorkLabel = @"_$!<Work>!$_";
NSString *const kABFatherLabel = @"_$!<Father>!$_";
NSString *const kABFirstNamePhoneticProperty = @"FirstPhonetic";
NSString *const kABFirstNameProperty = @"First";
NSString *const kABFriendLabel = @"_$!<Friend>!$_";
NSString *const kABGroupNameProperty = @"GroupName";
NSString *const kABHomeLabel = @"_$!<Home>!$_";
NSString *const kABHomePageLabel = @"_$!<HomePage>!$_";
NSString *const kABHomePageProperty = @"HomePage";
NSString *const kABICQHomeLabel = @"_$!<Home>!$_";
NSString *const kABICQInstantProperty = @"ICQInstant";
NSString *const kABICQWorkLabel = @"_$!<Work>!$_";
NSString *const kABInsertedRecords = @"ABInsertedRecords";
NSString *const kABInstantMessageProperty = @"InstantMessage";
NSString *const kABInstantMessageServiceAIM = @"AIMInstant";
NSString *const kABInstantMessageServiceFacebook = @"FacebookInstant";
NSString *const kABInstantMessageServiceGaduGadu = @"GaduGaduInstant";
NSString *const kABInstantMessageServiceGoogleTalk = @"GoogleTalkInstant";
NSString *const kABInstantMessageServiceICQ = @"ICQInstant";
NSString *const kABInstantMessageServiceJabber = @"JabberInstant";
NSString *const kABInstantMessageServiceKey = @"InstantMessageService";
NSString *const kABInstantMessageServiceMSN = @"MSNInstant";
NSString *const kABInstantMessageServiceQQ = @"QQInstant";
NSString *const kABInstantMessageServiceSkype = @"SkypeInstant";
NSString *const kABInstantMessageServiceYahoo = @"YahooInstant";
NSString *const kABInstantMessageUsernameKey = @"InstantMessageUsername";
NSString *const kABJabberHomeLabel = @"_$!<Home>!$_";
NSString *const kABJabberInstantProperty = @"JabberInstant";
NSString *const kABJabberWorkLabel = @"_$!<Work>!$_";
NSString *const kABJobTitleProperty = @"JobTitle";
NSString *const kABLastNamePhoneticProperty = @"LastPhonetic";
NSString *const kABLastNameProperty = @"Last";
NSString *const kABMSNHomeLabel = @"_$!<Home>!$_";
NSString *const kABMSNInstantProperty = @"MSNInstant";
NSString *const kABMSNWorkLabel = @"_$!<Work>!$_";
NSString *const kABMaidenNameProperty = @"MaidenName";
NSString *const kABManagerLabel = @"_$!<Manager>!$_";
NSString *const kABMiddleNamePhoneticProperty = @"MiddlePhonetic";
NSString *const kABMiddleNameProperty = @"Middle";
NSString *const kABMobileMeLabel = @"MobileMe";
NSString *const kABModificationDateProperty = @"Modification";
NSString *const kABMotherLabel = @"_$!<Mother>!$_";
NSString *const kABNicknameProperty = @"Nickname";
NSString *const kABNoteProperty = @"Note";
NSString *const kABOrganizationPhoneticProperty = @"OrganizationPhonetic";
NSString *const kABOrganizationProperty = @"Organization";
NSString *const kABOtherDateComponentsProperty = @"ABDateComponents";
NSString *const kABOtherDatesProperty = @"ABDate";
NSString *const kABOtherLabel = @"_$!<Other>!$_";
NSString *const kABParentLabel = @"_$!<Parent>!$_";
NSString *const kABPartnerLabel = @"_$!<Partner>!$_";
NSString *const kABPersonFlags = @"ABPersonFlags";
NSString *const kABPhoneHomeFAXLabel = @"_$!<HomeFAX>!$_";
NSString *const kABPhoneHomeLabel = @"_$!<Home>!$_";
NSString *const kABPhoneMainLabel = @"_$!<Main>!$_";
NSString *const kABPhoneMobileLabel = @"_$!<Mobile>!$_";
NSString *const kABPhonePagerLabel = @"_$!<Pager>!$_";
NSString *const kABPhoneProperty = @"Phone";
NSString *const kABPhoneWorkFAXLabel = @"_$!<WorkFAX>!$_";
NSString *const kABPhoneWorkLabel = @"_$!<Work>!$_";
NSString *const kABPhoneiPhoneLabel = @"iPhone";
NSString *const kABRelatedNamesProperty = @"ABRelatedNames";
NSString *const kABSisterLabel = @"_$!<Sister>!$_";
NSString *const kABSocialProfileProperty = @"SocialProfile";
NSString *const kABSocialProfileServiceFacebook = @"Facebook";
NSString *const kABSocialProfileServiceFlickr = @"Flickr";
NSString *const kABSocialProfileServiceKey = @"serviceName";
NSString *const kABSocialProfileServiceLinkedIn = @"LinkedIn";
NSString *const kABSocialProfileServiceMySpace = @"MySpace";
NSString *const kABSocialProfileServiceSinaWeibo = @"SinaWeibo";
NSString *const kABSocialProfileServiceTencentWeibo = @"TencentWeibo";
NSString *const kABSocialProfileServiceTwitter = @"Twitter";
NSString *const kABSocialProfileServiceYelp = @"Yelp";
NSString *const kABSocialProfileURLKey = @"url";
NSString *const kABSocialProfileUserIdentifierKey = @"userIdentifier";
NSString *const kABSocialProfileUsernameKey = @"username";
NSString *const kABSpouseLabel = @"_$!<Spouse>!$_";
NSString *const kABSuffixProperty = @"Suffix";
NSString *const kABTitleProperty = @"Title";
NSString *const kABUIDProperty = @"UID";
NSString *const kABURLsProperty = @"URLs";
NSString *const kABUpdatedRecords = @"ABUpdatedRecords";
NSString *const kABWorkLabel = @"_$!<Work>!$_";
NSString *const kABYahooHomeLabel = @"_$!<Home>!$_";
NSString *const kABYahooInstantProperty = @"YahooInstant";
NSString *const kABYahooWorkLabel = @"_$!<Work>!$_";
