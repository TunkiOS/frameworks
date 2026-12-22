#import "Internal.h"

// QUIRK: the archives' keys were found by decoding each class with a coder that records what it is asked for, on macOS 27.0, where
// copies aren't equal to what they were copied from. Pinned by the public tests ("archives", "copies").

@implementation CMLogItem {
    NSTimeInterval _timestamp;
    /// The time on a clock that also runs while the machine sleeps.
    NSTimeInterval _continuousTimestamp;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)initWithTimestamp:(NSTimeInterval)timestamp {
    if ((self = [super init])) _timestamp = _continuousTimestamp = timestamp;
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super init])) {
        _timestamp = [coder decodeDoubleForKey:@"kCMLogItemCodingKeyTimestamp"];
        _continuousTimestamp = [coder decodeDoubleForKey:@"kCMLogItemCodingKeyContinuousTimestamp"];
    }
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeDouble:_timestamp forKey:@"kCMLogItemCodingKeyTimestamp"];
    [coder encodeDouble:_continuousTimestamp forKey:@"kCMLogItemCodingKeyContinuousTimestamp"];
}
- (id)copyWithZone:(NSZone *)zone {
    CMLogItem *copy = [[self.class allocWithZone:zone] init];
    copy->_timestamp = _timestamp;
    copy->_continuousTimestamp = _continuousTimestamp;
    return copy;
}
- (NSTimeInterval)timestamp { return _timestamp; }
@end

/// The methods of a class with three values, which its archives have under these keys.
#define VALUES(Type, ValueType, name, prefix) \
@implementation Type { ValueType _value; } \
+ (BOOL)supportsSecureCoding { return YES; } \
- (instancetype)initWithReading:(const double *)reading { \
    if ((self = [super initWithTimestamp:reading[0]])) _value = (ValueType){reading[1], reading[2], reading[3]}; \
    return self; \
} \
- (instancetype)initWithCoder:(NSCoder *)coder { \
    if ((self = [super initWithCoder:coder])) \
        _value = (ValueType){[coder decodeDoubleForKey:prefix "X"], [coder decodeDoubleForKey:prefix "Y"], [coder decodeDoubleForKey:prefix "Z"]}; \
    return self; \
} \
- (void)encodeWithCoder:(NSCoder *)coder { \
    [super encodeWithCoder:coder]; \
    [coder encodeDouble:_value.x forKey:prefix "X"]; \
    [coder encodeDouble:_value.y forKey:prefix "Y"]; \
    [coder encodeDouble:_value.z forKey:prefix "Z"]; \
} \
- (id)copyWithZone:(NSZone *)zone { \
    Type *copy = [super copyWithZone:zone]; \
    copy->_value = _value; \
    return copy; \
} \
- (ValueType)name { return _value; } \
- (NSString *)description { return [NSString stringWithFormat:@"x %f y %f z %f @ %f", _value.x, _value.y, _value.z, self.timestamp]; } \
@end

VALUES(CMAccelerometerData, CMAcceleration, acceleration, @"kCMAccelerationCodingKey")
VALUES(CMGyroData, CMRotationRate, rotationRate, @"kCMRotationRateCodingKey")
VALUES(CMMagnetometerData, CMMagneticField, magneticField, @"kCMMagneticFieldCodingKey")

@implementation CMRotationRateData {
    @package
    CMRotationRate _value;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder]))
        _value = (CMRotationRate){[coder decodeDoubleForKey:@"rotation_x"], [coder decodeDoubleForKey:@"rotation_y"], [coder decodeDoubleForKey:@"rotation_z"]};
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeDouble:_value.x forKey:@"rotation_x"];
    [coder encodeDouble:_value.y forKey:@"rotation_y"];
    [coder encodeDouble:_value.z forKey:@"rotation_z"];
}
- (id)copyWithZone:(NSZone *)zone {
    CMRotationRateData *copy = [super copyWithZone:zone];
    copy->_value = _value;
    return copy;
}
- (CMRotationRate)rotationRate { return _value; }
- (NSString *)description { return [NSString stringWithFormat:@"x %f y %f z %f @ %f", _value.x, _value.y, _value.z, self.timestamp]; }
@end

/// The recorded items have their time and values under other keys than the ones they inherit from.
@implementation CMRecordedRotationRateData { NSTimeInterval _start; }
+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithTimestamp:[coder decodeDoubleForKey:@"timestamp"]])) {
        _start = [coder decodeDoubleForKey:@"startDate"];
        _value = (CMRotationRate){[coder decodeFloatForKey:@"rotation_x"], [coder decodeFloatForKey:@"rotation_y"], [coder decodeFloatForKey:@"rotation_z"]};
    }
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeDouble:self.timestamp forKey:@"timestamp"];
    [coder encodeDouble:_start forKey:@"startDate"];
    [coder encodeFloat:_value.x forKey:@"rotation_x"];
    [coder encodeFloat:_value.y forKey:@"rotation_y"];
    [coder encodeFloat:_value.z forKey:@"rotation_z"];
}
- (id)copyWithZone:(NSZone *)zone {
    CMRecordedRotationRateData *copy = [super copyWithZone:zone];
    copy->_start = _start;
    return copy;
}
- (NSDate *)startDate { return [NSDate dateWithTimeIntervalSinceReferenceDate:_start]; }
@end

@implementation CMRecordedAccelerometerData {
    NSTimeInterval _start;
    uint64_t _identifier;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)initWithCoder:(NSCoder *)coder {
    double reading[] = {[coder decodeDoubleForKey:@"timestamp"], [coder decodeFloatForKey:@"accel_x"], [coder decodeFloatForKey:@"accel_y"], [coder decodeFloatForKey:@"accel_z"]};
    if ((self = [super initWithReading:reading])) _start = [coder decodeDoubleForKey:@"startDate"];
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    CMAcceleration value = self.acceleration;
    [coder encodeDouble:self.timestamp forKey:@"timestamp"];
    [coder encodeDouble:_start forKey:@"startDate"];
    [coder encodeFloat:value.x forKey:@"accel_x"];
    [coder encodeFloat:value.y forKey:@"accel_y"];
    [coder encodeFloat:value.z forKey:@"accel_z"];
}
- (id)copyWithZone:(NSZone *)zone {
    CMRecordedAccelerometerData *copy = [super copyWithZone:zone];
    copy->_start = _start;
    copy->_identifier = _identifier;
    return copy;
}
- (uint64_t)identifier { return _identifier; }
- (NSDate *)startDate { return [NSDate dateWithTimeIntervalSinceReferenceDate:_start]; }
@end

@implementation CMAmbientPressureData {
    NSMeasurement *_pressureValue, *_temperatureValue;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) {
        _pressureValue = [coder decodeObjectOfClass:NSMeasurement.class forKey:@"kCMAmbientPressureCodingKeyPressure"];
        _temperatureValue = [coder decodeObjectOfClass:NSMeasurement.class forKey:@"kCMAmbientPressureCodingKeyTemperature"];
    }
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeObject:_pressureValue forKey:@"kCMAmbientPressureCodingKeyPressure"];
    [coder encodeObject:_temperatureValue forKey:@"kCMAmbientPressureCodingKeyTemperature"];
}
- (id)copyWithZone:(NSZone *)zone {
    CMAmbientPressureData *copy = [super copyWithZone:zone];
    copy->_pressureValue = _pressureValue;
    copy->_temperatureValue = _temperatureValue;
    return copy;
}
- (NSMeasurement *)pressure { return _pressureValue; }
- (NSMeasurement *)temperature { return _temperatureValue; }
@end

@implementation CMRecordedPressureData {
    NSTimeInterval _start;
    uint64_t _identifier;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) _start = [coder decodeDoubleForKey:@"startDate"];
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeDouble:_start forKey:@"startDate"];
}
- (id)copyWithZone:(NSZone *)zone {
    CMRecordedPressureData *copy = [super copyWithZone:zone];
    copy->_start = _start;
    copy->_identifier = _identifier;
    return copy;
}
- (uint64_t)identifier { return _identifier; }
- (NSDate *)startDate { return [NSDate dateWithTimeIntervalSinceReferenceDate:_start]; }
@end

@implementation CMHighFrequencyHeartRateData
/// Nothing measures a heart rate here.
- (double)heartRate { return 0; }
- (CMHighFrequencyHeartRateDataConfidence)confidence { return CMHighFrequencyHeartRateDataConfidenceLow; }
- (NSDate *)date { return nil; }
@end
