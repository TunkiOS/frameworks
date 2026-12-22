#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Contacts/ContactsDefines.h>

@class CNPostalAddress;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CNPostalAddressFormatterStyle : NSInteger;
typedef enum CNPostalAddressFormatterStyle CNPostalAddressFormatterStyle;

enum API_AVAILABLE(macos(10.11)) CNPostalAddressFormatterStyle : NSInteger {
    CNPostalAddressFormatterStyleMailingAddress
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface CNPostalAddressFormatter : NSFormatter
+ (nonnull NSString *)stringFromPostalAddress:(nonnull CNPostalAddress *)postalAddress style:(CNPostalAddressFormatterStyle)style;
+ (nonnull NSAttributedString *)attributedStringFromPostalAddress:(nonnull CNPostalAddress *)postalAddress style:(CNPostalAddressFormatterStyle)style withDefaultAttributes:(nonnull NSDictionary *)attributes;
@property (atomic) CNPostalAddressFormatterStyle style;
- (nonnull NSString *)stringFromPostalAddress:(nonnull CNPostalAddress *)postalAddress;
- (nonnull NSAttributedString *)attributedStringFromPostalAddress:(nonnull CNPostalAddress *)postalAddress withDefaultAttributes:(nonnull NSDictionary *)attributes;
@end

__attribute__((visibility("default"))) extern NSString *const _Nonnull CNPostalAddressPropertyAttribute;
__attribute__((visibility("default"))) extern NSString *const _Nonnull CNPostalAddressLocalizedPropertyNameAttribute;

#ifdef __cplusplus
}
#endif
