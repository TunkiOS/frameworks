// The constants Intents exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <Intents/Intents.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"CoreLocation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"UserNotifications\"");

NSString *const INAnswerCallIntentIdentifier = @"INAnswerCallIntent";
NSString *const INHangUpCallIntentIdentifier = @"INHangUpCallIntent";
NSString *const INIntentErrorDomain = @"IntentsErrorDomain";
const INPersonHandleLabel INPersonHandleLabelHome = @"com.apple.intents.PersonHandleLabel.Home";
const INPersonHandleLabel INPersonHandleLabelHomeFax = @"com.apple.intents.PersonHandleLabel.Home_Fax";
const INPersonHandleLabel INPersonHandleLabelMain = @"com.apple.intents.PersonHandleLabel.Main";
const INPersonHandleLabel INPersonHandleLabelMobile = @"com.apple.intents.PersonHandleLabel.Mobile";
const INPersonHandleLabel INPersonHandleLabelOther = @"com.apple.intents.PersonHandleLabel.Other";
const INPersonHandleLabel INPersonHandleLabelPager = @"com.apple.intents.PersonHandleLabel.Pager";
const INPersonHandleLabel INPersonHandleLabelSchool = @"com.apple.intents.PersonHandleLabel.School";
const INPersonHandleLabel INPersonHandleLabelWork = @"com.apple.intents.PersonHandleLabel.Work";
const INPersonHandleLabel INPersonHandleLabelWorkFax = @"com.apple.intents.PersonHandleLabel.Work_Fax";
const INPersonHandleLabel INPersonHandleLabeliPhone = @"com.apple.intents.PersonHandleLabel.iPhone";
const INPersonRelationship INPersonRelationshipDaughter = @"com.apple.intents.PersonRelationship.Daughter";
const INPersonRelationship INPersonRelationshipSon = @"com.apple.intents.PersonRelationship.Son";
double IntentsVersionNumber = 1;
const unsigned char IntentsVersionString[];
