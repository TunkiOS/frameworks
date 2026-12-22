#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INRestaurantGuestDisplayPreferences : NSObject <NSSecureCoding, NSCopying>
@property (atomic) BOOL nameFieldFirstNameOptional;
@property (atomic) BOOL nameFieldLastNameOptional;
@property (atomic) BOOL nameFieldShouldBeDisplayed;
@property (atomic) BOOL emailAddressFieldShouldBeDisplayed;
@property (atomic) BOOL phoneNumberFieldShouldBeDisplayed;
@property (atomic) BOOL nameEditable;
@property (atomic) BOOL emailAddressEditable;
@property (atomic) BOOL phoneNumberEditable;
@end

#ifdef __cplusplus
}
#endif
