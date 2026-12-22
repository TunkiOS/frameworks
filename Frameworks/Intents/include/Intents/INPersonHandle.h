#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INPersonHandleLabel.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INPersonHandleType : NSInteger;
typedef enum INPersonHandleType INPersonHandleType;

enum API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2)) API_UNAVAILABLE(tvos) INPersonHandleType : NSInteger {
    INPersonHandleTypeUnknown = 0,
    INPersonHandleTypeEmailAddress,
    INPersonHandleTypePhoneNumber
};

API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2)) API_UNAVAILABLE(tvos)
@interface INPersonHandle : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, atomic, nullable) NSString *value;
@property (readonly, atomic) INPersonHandleType type;
@property (readonly, atomic, nullable) INPersonHandleLabel label API_AVAILABLE(ios(10.2));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithValue:(nullable NSString *)value type:(INPersonHandleType)type label:(nullable INPersonHandleLabel)label __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(10.2));
- (nonnull instancetype)initWithValue:(nullable NSString *)value type:(INPersonHandleType)type;
@end

#ifdef __cplusplus
}
#endif
