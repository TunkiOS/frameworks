#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Contacts/ContactsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface CNPhoneNumber : NSObject <NSCopying, NSSecureCoding>
+ (nullable instancetype)phoneNumberWithStringValue:(nonnull NSString *)stringValue;
- (nullable instancetype)initWithStringValue:(nonnull NSString *)string;
- (null_unspecified instancetype)init API_DEPRECATED("No longer supported.", macos(10.11, 10.13));
+ (null_unspecified instancetype)new API_DEPRECATED("No longer supported.", macos(10.11, 10.13));
@property (readonly, copy, atomic) NSString * _Nonnull stringValue;
@end

__attribute__((visibility("default"))) extern NSString *const CNLabelPhoneNumberiPhone API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const _Nonnull CNLabelPhoneNumberAppleWatch API_AVAILABLE(macos(11.1), ios(14.3), watchos(7.2));
__attribute__((visibility("default"))) extern NSString *const CNLabelPhoneNumberMobile API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNLabelPhoneNumberMain API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNLabelPhoneNumberHomeFax API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNLabelPhoneNumberWorkFax API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNLabelPhoneNumberOtherFax API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNLabelPhoneNumberPager API_AVAILABLE(macos(10.11));

#ifdef __cplusplus
}
#endif
