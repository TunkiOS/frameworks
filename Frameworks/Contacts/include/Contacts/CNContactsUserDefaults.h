#pragma once
#include <os/availability.h>
#import <Contacts/CNContactFetchRequest.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface CNContactsUserDefaults : NSObject
+ (nonnull instancetype)sharedDefaults;
@property (readonly, atomic) CNContactSortOrder sortOrder;
@property (readonly, copy, atomic) NSString * _Nonnull countryCode;
@end

#ifdef __cplusplus
}
#endif
