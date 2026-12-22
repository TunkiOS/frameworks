#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <Intents/INCarChargingConnectorType.h>

@class INCarHeadUnit;

#ifdef __cplusplus
extern "C" {
#endif

/// A car.
API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos)
@interface INCar : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nonnull instancetype)initWithCarIdentifier:(nonnull NSString *)carIdentifier displayName:(nullable NSString *)displayName year:(nullable NSString *)year make:(nullable NSString *)make model:(nullable NSString *)model color:(nullable CGColorRef)color headUnit:(nullable INCarHeadUnit *)headUnit supportedChargingConnectors:(nonnull NSArray<INCarChargingConnectorType> *)supportedChargingConnectors __attribute__((objc_designated_initializer));
/// The car identifier.
@property (readonly, copy, atomic) NSString * _Nonnull carIdentifier;
/// The display name.
@property (readonly, copy, atomic, nullable) NSString *displayName;
/// The year.
@property (readonly, copy, atomic, nullable) NSString *year;
/// The make.
@property (readonly, copy, atomic, nullable) NSString *make;
/// The model.
@property (readonly, copy, atomic, nullable) NSString *model;
/// The color.
@property (readonly, atomic, nullable) CGColorRef color;
/// The head unit.
@property (readonly, copy, atomic, nullable) INCarHeadUnit *headUnit;
/// The supported charging connectors.
@property (readonly, copy, atomic) NSArray<INCarChargingConnectorType> * _Nonnull supportedChargingConnectors;
/// Sets how fast a plug charges at most.
- (void)setMaximumPower:(nonnull NSMeasurement<NSUnitPower *> *)power forChargingConnectorType:(nonnull INCarChargingConnectorType)chargingConnectorType __attribute__((swift_name("setMaximumPower(_:for:)")));
/// How fast a plug charges at most.
- (nullable NSMeasurement<NSUnitPower *> *)maximumPowerForChargingConnectorType:(nonnull INCarChargingConnectorType)chargingConnectorType __attribute__((swift_name("maximumPower(for:)")));
@end

#ifdef __cplusplus
}
#endif
