#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Contacts/ContactsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface CNGroup : NSObject <NSCopying, NSMutableCopying, NSSecureCoding>
@property (readonly, copy, atomic) NSString * _Nonnull identifier;
@property (readonly, copy, atomic) NSString * _Nonnull name;
@end

__attribute__((visibility("default"))) extern NSString *const CNGroupIdentifierKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNGroupNameKey API_AVAILABLE(macos(10.11));

#ifdef __cplusplus
}
#endif
