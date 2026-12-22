#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Contacts/ContactsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface CNLabeledValue<ValueType : id<NSCopying,NSSecureCoding>> : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, atomic) NSString * _Nonnull identifier;
@property (readonly, copy, atomic, nullable) NSString *label;
@property (readonly, copy, atomic) ValueType _Nonnull value;
+ (nonnull instancetype)labeledValueWithLabel:(nullable NSString *)label value:(nonnull ValueType)value;
- (nonnull instancetype)initWithLabel:(nullable NSString *)label value:(nonnull ValueType)value;
- (nonnull instancetype)labeledValueBySettingLabel:(nullable NSString *)label;
- (nonnull instancetype)labeledValueBySettingValue:(nonnull ValueType)value;
- (nonnull instancetype)labeledValueBySettingLabel:(nullable NSString *)label value:(nonnull ValueType)value;
+ (nonnull NSString *)localizedStringForLabel:(nonnull NSString *)label;
@end

__attribute__((visibility("default"))) extern NSString *const CNLabelHome API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNLabelWork API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNLabelSchool API_AVAILABLE(macos(10.15));
__attribute__((visibility("default"))) extern NSString *const CNLabelOther API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNLabelEmailiCloud API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNLabelURLAddressHomePage API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern NSString *const CNLabelDateAnniversary API_AVAILABLE(macos(10.11));

#ifdef __cplusplus
}
#endif
