#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos)
@interface INCarHeadUnit : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithBluetoothIdentifier:(nullable NSString *)bluetoothIdentifier iAP2Identifier:(nullable NSString *)iAP2Identifier __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) NSString *bluetoothIdentifier;
@property (readonly, copy, atomic, nullable) NSString *iAP2Identifier;
@end

#ifdef __cplusplus
}
#endif
