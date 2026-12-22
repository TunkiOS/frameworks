#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class ABPersonPicker;
@class ABPerson;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(macCatalyst)
@protocol ABPersonPickerDelegate <NSObject>
- (void)personPicker:(ABPersonPicker *)picker didChoosePerson:(ABPerson *)person property:(NSString *)property identifier:(NSString *)identifier;
@optional
- (void)personPickerDidClose:(ABPersonPicker *)picker;
@end

#ifdef __cplusplus
}
#endif
