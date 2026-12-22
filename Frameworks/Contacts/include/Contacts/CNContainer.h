#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Contacts/ContactsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CNContainerType : NSInteger;
typedef enum CNContainerType CNContainerType;

enum API_AVAILABLE(macos(10.11)) CNContainerType : NSInteger {
    CNContainerTypeUnassigned = 0,
    CNContainerTypeLocal,
    CNContainerTypeExchange,
    CNContainerTypeCardDAV
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface CNContainer : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, atomic) NSString * _Nonnull identifier;
@property (readonly, copy, atomic) NSString * _Nonnull name;
@property (readonly, atomic) CNContainerType type;
@end

__attribute__((visibility("default"))) extern NSString *const CNContainerIdentifierKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNContainerNameKey API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNContainerTypeKey API_AVAILABLE(macos(10.11));

#ifdef __cplusplus
}
#endif
