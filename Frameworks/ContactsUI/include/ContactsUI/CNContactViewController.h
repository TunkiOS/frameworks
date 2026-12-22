#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>

@class CNContact;
@protocol CNKeyDescriptor;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.11))
@interface CNContactViewController : NSViewController
+ (nonnull id<CNKeyDescriptor>)descriptorForRequiredKeys;
@property (readwrite, copy, nullable) CNContact *contact;
@end

#ifdef __cplusplus
}
#endif
