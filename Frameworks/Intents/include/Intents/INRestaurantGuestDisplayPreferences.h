#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What to ask of who reserves a table.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INRestaurantGuestDisplayPreferences : NSObject <NSSecureCoding, NSCopying>
/// Whether the first name can be left out.
@property (atomic) BOOL nameFieldFirstNameOptional;
/// Whether the last name can be left out.
@property (atomic) BOOL nameFieldLastNameOptional;
/// Whether to ask for the name.
@property (atomic) BOOL nameFieldShouldBeDisplayed;
/// Whether to ask for the email address.
@property (atomic) BOOL emailAddressFieldShouldBeDisplayed;
/// Whether to ask for the phone number.
@property (atomic) BOOL phoneNumberFieldShouldBeDisplayed;
/// Whether the user can change the name.
@property (atomic) BOOL nameEditable;
/// Whether the user can change the email address.
@property (atomic) BOOL emailAddressEditable;
/// Whether the user can change the phone number.
@property (atomic) BOOL phoneNumberEditable;
@end

#ifdef __cplusplus
}
#endif
