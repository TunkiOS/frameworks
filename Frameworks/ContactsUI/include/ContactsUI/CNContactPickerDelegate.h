#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>

@class CNContactPicker;
@class CNContact;
@class CNContactProperty;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.11))
@protocol CNContactPickerDelegate <NSObject>
@optional
- (void)contactPicker:(nonnull CNContactPicker *)picker didSelectContact:(nonnull CNContact *)contact;
- (void)contactPicker:(nonnull CNContactPicker *)picker didSelectContactProperty:(nonnull CNContactProperty *)contactProperty;
- (void)contactPickerWillClose:(nonnull CNContactPicker *)picker;
- (void)contactPickerDidClose:(nonnull CNContactPicker *)picker;
@end

#ifdef __cplusplus
}
#endif
