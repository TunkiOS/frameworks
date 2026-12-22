#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INPersonHandleLabel.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INPersonHandleType : NSInteger;
typedef enum INPersonHandleType INPersonHandleType;

/// The kinds of addresses of a person.
enum API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2)) API_UNAVAILABLE(tvos) INPersonHandleType : NSInteger {
    /// It isn't known.
    INPersonHandleTypeUnknown = 0,
    /// Email address.
    INPersonHandleTypeEmailAddress,
    /// Phone number.
    INPersonHandleTypePhoneNumber
};

/// An address of a person.
API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2)) API_UNAVAILABLE(tvos)
@interface INPersonHandle : NSObject <NSCopying, NSSecureCoding>
/// The value.
@property (readonly, copy, atomic, nullable) NSString *value;
/// What kind it is.
@property (readonly, atomic) INPersonHandleType type;
/// The label.
@property (readonly, atomic, nullable) INPersonHandleLabel label API_AVAILABLE(ios(10.2));
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nonnull instancetype)initWithValue:(nullable NSString *)value type:(INPersonHandleType)type label:(nullable INPersonHandleLabel)label __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(10.2));
/// Makes one from the given parts.
- (nonnull instancetype)initWithValue:(nullable NSString *)value type:(INPersonHandleType)type;
@end

#ifdef __cplusplus
}
#endif
