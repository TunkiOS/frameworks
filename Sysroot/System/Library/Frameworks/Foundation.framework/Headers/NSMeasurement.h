/* A number of some unit. See NSMeasurement in Apple's Foundation
 * documentation. */
#ifndef _SYSROOT_NS_MEASUREMENT_H
#define _SYSROOT_NS_MEASUREMENT_H

#include <Foundation/NSObject.h>
#include <Foundation/NSUnit.h>

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT NS_SWIFT_NONSENDABLE __attribute__((__swift_bridge__("Measurement")))
@interface NSMeasurement<UnitType : NSUnit *> : NSObject <NSCopying, NSSecureCoding>

- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithDoubleValue:(double)value unit:(UnitType)unit NS_DESIGNATED_INITIALIZER;
@property (readonly, copy) UnitType unit;
@property (readonly) double doubleValue;

/* Only between units of one dimension. */
- (BOOL)canBeConvertedToUnit:(NSUnit *)unit;
- (NSMeasurement *)measurementByConvertingToUnit:(NSUnit *)unit;

- (NSMeasurement<UnitType> *)measurementByAddingMeasurement:(NSMeasurement<UnitType> *)other;
- (NSMeasurement<UnitType> *)measurementBySubtractingMeasurement:(NSMeasurement<UnitType> *)other;

@end

NS_ASSUME_NONNULL_END

#endif
