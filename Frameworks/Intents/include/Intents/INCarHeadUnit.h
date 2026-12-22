#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What a car is recognized by.
API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos)
@interface INCarHeadUnit : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nonnull instancetype)initWithBluetoothIdentifier:(nullable NSString *)bluetoothIdentifier iAP2Identifier:(nullable NSString *)iAP2Identifier __attribute__((objc_designated_initializer));
/// The bluetooth identifier.
@property (readonly, copy, atomic, nullable) NSString *bluetoothIdentifier;
/// The i AP2 identifier.
@property (readonly, copy, atomic, nullable) NSString *iAP2Identifier;
@end

#ifdef __cplusplus
}
#endif
