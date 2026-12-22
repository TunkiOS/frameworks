#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Contacts/ContactsDefines.h>
#import <Contacts/CNContact.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CNContactFormatterStyle : NSInteger;
typedef enum CNContactFormatterStyle CNContactFormatterStyle;

enum API_AVAILABLE(macos(10.11)) CNContactFormatterStyle : NSInteger {
    CNContactFormatterStyleFullName,
    CNContactFormatterStylePhoneticFullName
};
enum __attribute__((enum_extensibility(open))) CNContactDisplayNameOrder : NSInteger;
typedef enum CNContactDisplayNameOrder CNContactDisplayNameOrder;

enum API_AVAILABLE(macos(10.11)) CNContactDisplayNameOrder : NSInteger {
    CNContactDisplayNameOrderUserDefault,
    CNContactDisplayNameOrderGivenNameFirst,
    CNContactDisplayNameOrderFamilyNameFirst
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface CNContactFormatter : NSFormatter <NSSecureCoding>
+ (nonnull id<CNKeyDescriptor>)descriptorForRequiredKeysForStyle:(CNContactFormatterStyle)style;
@property (readonly, class) id<CNKeyDescriptor> _Nonnull descriptorForRequiredKeysForNameOrder;
@property (readonly, class) id<CNKeyDescriptor> _Nonnull descriptorForRequiredKeysForDelimiter;
+ (nullable NSString *)stringFromContact:(nonnull CNContact *)contact style:(CNContactFormatterStyle)style;
+ (nullable NSAttributedString *)attributedStringFromContact:(nonnull CNContact *)contact style:(CNContactFormatterStyle)style defaultAttributes:(nullable NSDictionary *)attributes;
+ (CNContactDisplayNameOrder)nameOrderForContact:(nonnull CNContact *)contact;
+ (nonnull NSString *)delimiterForContact:(nonnull CNContact *)contact;
@property (atomic) CNContactFormatterStyle style;
- (nullable NSString *)stringFromContact:(nonnull CNContact *)contact;
- (nullable NSAttributedString *)attributedStringFromContact:(nonnull CNContact *)contact defaultAttributes:(nullable NSDictionary *)attributes;
@end

__attribute__((visibility("default"))) extern NSString *const _Nonnull CNContactPropertyAttribute;

#ifdef __cplusplus
}
#endif
