#import "Internal.h"

@implementation CMAttitude { CMQuaternion _value; }
+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)init { return [self initWithQuaternion:(CMQuaternion){0, 0, 0, 1}]; }
- (instancetype)initWithQuaternion:(CMQuaternion)quaternion {
    if ((self = [super init])) _value = quaternion;
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    return [self initWithQuaternion:(CMQuaternion){[coder decodeDoubleForKey:@"kCMAttitudeCodingKeyQX"], [coder decodeDoubleForKey:@"kCMAttitudeCodingKeyQY"],
                                                   [coder decodeDoubleForKey:@"kCMAttitudeCodingKeyQZ"], [coder decodeDoubleForKey:@"kCMAttitudeCodingKeyQW"]}];
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeDouble:_value.x forKey:@"kCMAttitudeCodingKeyQX"];
    [coder encodeDouble:_value.y forKey:@"kCMAttitudeCodingKeyQY"];
    [coder encodeDouble:_value.z forKey:@"kCMAttitudeCodingKeyQZ"];
    [coder encodeDouble:_value.w forKey:@"kCMAttitudeCodingKeyQW"];
}
- (id)copyWithZone:(NSZone *)zone { return [[self.class allocWithZone:zone] initWithQuaternion:_value]; }
- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:CMAttitude.class]) return NO;
    CMQuaternion other = [object quaternion];
    return _value.x == other.x && _value.y == other.y && _value.z == other.z && _value.w == other.w;
}
- (NSUInteger)hash { return @(_value.x).hash ^ @(_value.y).hash * 3 ^ @(_value.z).hash * 5 ^ @(_value.w).hash * 7; }
- (double)roll { return CMAnglesOfQuaternion(_value).x; }
- (double)pitch { return CMAnglesOfQuaternion(_value).y; }
- (double)yaw { return CMAnglesOfQuaternion(_value).z; }
- (CMRotationMatrix)rotationMatrix { return CMMatrixOfQuaternion(_value); }
- (CMQuaternion)quaternion { return _value; }
- (void)multiplyByInverseOfAttitude:(CMAttitude *)attitude {
    if (attitude) _value = CMQuaternionRelative(_value, attitude.quaternion);
}
- (NSString *)description {
    return [NSString stringWithFormat:@"CMAttitude Pitch: %f, Roll: %f, Yaw: %f\n", self.pitch * 180 / M_PI, self.roll * 180 / M_PI, self.yaw * 180 / M_PI];
}
@end

#define KEY(name) @"kCMDeviceMotionCodingKey" name

@implementation CMDeviceMotion {
    CMQuaternion _quaternion;
    CMAcceleration _userAccelerationValue;
    CMRotationRate _rotationRateValue;
    CMMagneticField _field;
    NSInteger _calibrationLevel;
    double _headingValue, _headingAccuracyValue;
    CMDeviceMotionSensorLocation _location;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)initWithReading:(const double *)reading {
    if ((self = [super initWithTimestamp:reading[CMReadingTime]])) {
        const double *value = reading + CMReadingQuaternion;
        _quaternion = (CMQuaternion){value[0], value[1], value[2], value[3]};
        value = reading + CMReadingAcceleration;
        _userAccelerationValue = (CMAcceleration){value[0], value[1], value[2]};
        value = reading + CMReadingRotationRate;
        _rotationRateValue = (CMRotationRate){value[0], value[1], value[2]};
        value = reading + CMReadingField;
        _field = (CMMagneticField){value[0], value[1], value[2]};
        _calibrationLevel = reading[CMReadingHasField] ? 1 : 0;
        _headingValue = reading[CMReadingHeading];
        _headingAccuracyValue = -1;
    }
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) {
        _quaternion = (CMQuaternion){[coder decodeDoubleForKey:KEY("QuaternionX")], [coder decodeDoubleForKey:KEY("QuaternionY")],
                                     [coder decodeDoubleForKey:KEY("QuaternionZ")], [coder decodeDoubleForKey:KEY("QuaternionW")]};
        _userAccelerationValue = (CMAcceleration){[coder decodeDoubleForKey:KEY("UserAccelerationX")], [coder decodeDoubleForKey:KEY("UserAccelerationY")],
                                                  [coder decodeDoubleForKey:KEY("UserAccelerationZ")]};
        _rotationRateValue = (CMRotationRate){[coder decodeDoubleForKey:KEY("RotationRateX")], [coder decodeDoubleForKey:KEY("RotationRateY")],
                                              [coder decodeDoubleForKey:KEY("RotationRateZ")]};
        _field = (CMMagneticField){[coder decodeDoubleForKey:KEY("MagneticFieldX")], [coder decodeDoubleForKey:KEY("MagneticFieldY")], [coder decodeDoubleForKey:KEY("MagneticFieldZ")]};
        _calibrationLevel = [coder decodeIntegerForKey:KEY("MagneticFieldCalibrationLevel")];
        _headingValue = [coder decodeDoubleForKey:KEY("Heading")];
        _headingAccuracyValue = [coder decodeDoubleForKey:KEY("HeadingAccuracy")];
        _location = [coder decodeIntegerForKey:KEY("SensorLocation")];
    }
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeDouble:_quaternion.x forKey:KEY("QuaternionX")];
    [coder encodeDouble:_quaternion.y forKey:KEY("QuaternionY")];
    [coder encodeDouble:_quaternion.z forKey:KEY("QuaternionZ")];
    [coder encodeDouble:_quaternion.w forKey:KEY("QuaternionW")];
    [coder encodeDouble:_userAccelerationValue.x forKey:KEY("UserAccelerationX")];
    [coder encodeDouble:_userAccelerationValue.y forKey:KEY("UserAccelerationY")];
    [coder encodeDouble:_userAccelerationValue.z forKey:KEY("UserAccelerationZ")];
    [coder encodeDouble:_rotationRateValue.x forKey:KEY("RotationRateX")];
    [coder encodeDouble:_rotationRateValue.y forKey:KEY("RotationRateY")];
    [coder encodeDouble:_rotationRateValue.z forKey:KEY("RotationRateZ")];
    [coder encodeDouble:_field.x forKey:KEY("MagneticFieldX")];
    [coder encodeDouble:_field.y forKey:KEY("MagneticFieldY")];
    [coder encodeDouble:_field.z forKey:KEY("MagneticFieldZ")];
    [coder encodeInteger:_calibrationLevel forKey:KEY("MagneticFieldCalibrationLevel")];
    [coder encodeBool:YES forKey:KEY("IsInitialized")];
    [coder encodeDouble:_headingValue forKey:KEY("Heading")];
    [coder encodeDouble:_headingAccuracyValue forKey:KEY("HeadingAccuracy")];
    [coder encodeInteger:_location forKey:KEY("SensorLocation")];
}
- (id)copyWithZone:(NSZone *)zone {
    CMDeviceMotion *copy = [super copyWithZone:zone];
    copy->_quaternion = _quaternion;
    copy->_userAccelerationValue = _userAccelerationValue;
    copy->_rotationRateValue = _rotationRateValue;
    copy->_field = _field;
    copy->_calibrationLevel = _calibrationLevel;
    copy->_headingValue = _headingValue;
    copy->_headingAccuracyValue = _headingAccuracyValue;
    copy->_location = _location;
    return copy;
}
- (CMAttitude *)attitude { return [[CMAttitude alloc] initWithQuaternion:_quaternion]; }
- (CMRotationRate)rotationRate { return _rotationRateValue; }
- (CMAcceleration)gravity { return CMGravityOfQuaternion(_quaternion); }
- (CMAcceleration)userAcceleration { return _userAccelerationValue; }
- (CMCalibratedMagneticField)magneticField {
    // QUIRK: the archived levels -1 and 0 are uncalibrated, 1 and 2 low, 3 and 4 medium, and the field is zero at level 0. Observed
    // on macOS 27.0, and pinned by the public tests ("calibration").
    CMMagneticFieldCalibrationAccuracy accuracy = _calibrationLevel <= 0 ? CMMagneticFieldCalibrationAccuracyUncalibrated
        : _calibrationLevel <= 2 ? CMMagneticFieldCalibrationAccuracyLow : CMMagneticFieldCalibrationAccuracyMedium;
    return (CMCalibratedMagneticField){_calibrationLevel == 0 ? (CMMagneticField){0, 0, 0} : _field, accuracy};
}
- (double)heading { return _headingValue; }
- (double)headingAccuracy { return _headingAccuracyValue; }
- (CMDeviceMotionSensorLocation)sensorLocation { return _location; }
/// Every value but the time.
- (NSArray *)values {
    return @[@(_quaternion.x), @(_quaternion.y), @(_quaternion.z), @(_quaternion.w), @(_userAccelerationValue.x), @(_userAccelerationValue.y), @(_userAccelerationValue.z),
             @(_rotationRateValue.x), @(_rotationRateValue.y), @(_rotationRateValue.z), @(_field.x), @(_field.y), @(_field.z), @(_calibrationLevel),
             @(_headingValue), @(_headingAccuracyValue), @(_location)];
}
- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:CMDeviceMotion.class]) return NO;
    CMDeviceMotion *other = object;
    return self.timestamp == other.timestamp && [[self values] isEqual:[other values]];
}
- (NSUInteger)hash { return @(self.timestamp).hash ^ [[self values].firstObject hash]; }
@end

@implementation CMRecordedDeviceMotion {
    NSTimeInterval _start;
    uint64_t _identifier;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)initWithCoder:(NSCoder *)coder {
    // The motion is only in an archive that says so.
    if ((self = [coder decodeBoolForKey:@"hasParentMotionData"] ? [super initWithCoder:coder] : [super initWithTimestamp:0])) {
        _start = [coder decodeDoubleForKey:@"startDate"];
        _identifier = [coder decodeInt64ForKey:@"identifier"];
    }
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeBool:YES forKey:@"hasParentMotionData"];
    [super encodeWithCoder:coder];
    [coder encodeDouble:_start forKey:@"startDate"];
    [coder encodeInt64:_identifier forKey:@"identifier"];
}
- (id)copyWithZone:(NSZone *)zone {
    CMRecordedDeviceMotion *copy = [super copyWithZone:zone];
    copy->_start = _start;
    copy->_identifier = _identifier;
    return copy;
}
- (uint64_t)identifier { return _identifier; }
- (NSDate *)startDate { return [NSDate dateWithTimeIntervalSinceReferenceDate:_start]; }
@end
