#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <Intents/INCarChargingConnectorType.h>

@class INCarHeadUnit;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos)
@interface INCar : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithCarIdentifier:(nonnull NSString *)carIdentifier displayName:(nullable NSString *)displayName year:(nullable NSString *)year make:(nullable NSString *)make model:(nullable NSString *)model color:(nullable CGColorRef)color headUnit:(nullable INCarHeadUnit *)headUnit supportedChargingConnectors:(nonnull NSArray<INCarChargingConnectorType> *)supportedChargingConnectors __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic) NSString * _Nonnull carIdentifier;
@property (readonly, copy, atomic, nullable) NSString *displayName;
@property (readonly, copy, atomic, nullable) NSString *year;
@property (readonly, copy, atomic, nullable) NSString *make;
@property (readonly, copy, atomic, nullable) NSString *model;
@property (readonly, atomic, nullable) CGColorRef color;
@property (readonly, copy, atomic, nullable) INCarHeadUnit *headUnit;
@property (readonly, copy, atomic) NSArray<INCarChargingConnectorType> * _Nonnull supportedChargingConnectors;
- (void)setMaximumPower:(nonnull NSMeasurement<NSUnitPower *> *)power forChargingConnectorType:(nonnull INCarChargingConnectorType)chargingConnectorType __attribute__((swift_name("setMaximumPower(_:for:)")));
- (nullable NSMeasurement<NSUnitPower *> *)maximumPowerForChargingConnectorType:(nonnull INCarChargingConnectorType)chargingConnectorType __attribute__((swift_name("maximumPower(for:)")));
@end

#ifdef __cplusplus
}
#endif
