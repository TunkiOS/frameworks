#import "Internal.h"

// Nothing here makes these; they are read from archives, whose keys were found as LogItems.m says.

/// A number that may not be known.
static double number(NSNumber *value, double other) { return value ? value.doubleValue : other; }

@implementation CMOdometerData {
    NSDate *_startDateValue;
    NSDate *_endDateValue;
    NSNumber *_distanceValue;
    NSNumber *_accuracyValue;
    NSNumber *_speedValue;
    NSNumber *_speedAccuracyValue;
    NSNumber *_gpsTimeValue;
    NSNumber *_deltaAltitudeValue;
    NSNumber *_verticalAccuracyValue;
    NSNumber *_slopeValue;
    NSNumber *_maxAbsSlopeValue;
    CMOdometerOriginDevice _origin;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super init])) {
        _startDateValue = [coder decodeObjectOfClass:NSDate.class forKey:@"kCMOdometerDataCodingKeyStartDate"];
        _endDateValue = [coder decodeObjectOfClass:NSDate.class forKey:@"kCMOdometerDataCodingKeyEndDate"];
        _distanceValue = [coder decodeObjectOfClass:NSNumber.class forKey:@"kCMOdometerDataCodingKeyDistance"];
        _accuracyValue = [coder decodeObjectOfClass:NSNumber.class forKey:@"kCMOdometerDataCodingKeyAccuracy"];
        _speedValue = [coder decodeObjectOfClass:NSNumber.class forKey:@"kCMOdometerDataCodingKeyRawSpeed"];
        _speedAccuracyValue = [coder decodeObjectOfClass:NSNumber.class forKey:@"kCMOdometerDataCodingKeyGPSSpeedAccuracy"];
        _gpsTimeValue = [coder decodeObjectOfClass:NSNumber.class forKey:@"kCMOdometerDataCodingKeyTimestampGPS"];
        _deltaAltitudeValue = [coder decodeObjectOfClass:NSNumber.class forKey:@"kCMOdometerDataCodingKeyDeltaGroundAltitude"];
        _verticalAccuracyValue = [coder decodeObjectOfClass:NSNumber.class forKey:@"kCMOdometerDataCodingKeyGroundAltitudeUncertainty"];
        _slopeValue = [coder decodeObjectOfClass:NSNumber.class forKey:@"kCMOdometerDataCodingKeySlope"];
        _maxAbsSlopeValue = [coder decodeObjectOfClass:NSNumber.class forKey:@"kCMOdometerDataCodingKeyMaxAbsSlope"];
        _origin = [coder decodeIntegerForKey:@"kCMOdometerDataCodingKeyOriginDevice"];
    }
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_startDateValue forKey:@"kCMOdometerDataCodingKeyStartDate"];
    [coder encodeObject:_endDateValue forKey:@"kCMOdometerDataCodingKeyEndDate"];
    [coder encodeObject:_distanceValue forKey:@"kCMOdometerDataCodingKeyDistance"];
    [coder encodeObject:_accuracyValue forKey:@"kCMOdometerDataCodingKeyAccuracy"];
    [coder encodeObject:_speedValue forKey:@"kCMOdometerDataCodingKeyRawSpeed"];
    [coder encodeObject:_speedAccuracyValue forKey:@"kCMOdometerDataCodingKeyGPSSpeedAccuracy"];
    [coder encodeObject:_gpsTimeValue forKey:@"kCMOdometerDataCodingKeyTimestampGPS"];
    [coder encodeObject:_deltaAltitudeValue forKey:@"kCMOdometerDataCodingKeyDeltaGroundAltitude"];
    [coder encodeObject:_verticalAccuracyValue forKey:@"kCMOdometerDataCodingKeyGroundAltitudeUncertainty"];
    [coder encodeObject:_slopeValue forKey:@"kCMOdometerDataCodingKeySlope"];
    [coder encodeObject:_maxAbsSlopeValue forKey:@"kCMOdometerDataCodingKeyMaxAbsSlope"];
    [coder encodeInteger:_origin forKey:@"kCMOdometerDataCodingKeyOriginDevice"];
}
- (id)copyWithZone:(NSZone *)zone {
    CMOdometerData *copy = [[self.class allocWithZone:zone] init];
    copy->_startDateValue = _startDateValue;
    copy->_endDateValue = _endDateValue;
    copy->_distanceValue = _distanceValue;
    copy->_accuracyValue = _accuracyValue;
    copy->_speedValue = _speedValue;
    copy->_speedAccuracyValue = _speedAccuracyValue;
    copy->_gpsTimeValue = _gpsTimeValue;
    copy->_deltaAltitudeValue = _deltaAltitudeValue;
    copy->_verticalAccuracyValue = _verticalAccuracyValue;
    copy->_slopeValue = _slopeValue;
    copy->_maxAbsSlopeValue = _maxAbsSlopeValue;
    copy->_origin = _origin;
    return copy;
}
- (NSDate *)startDate { return _startDateValue; }
- (NSDate *)endDate { return _endDateValue; }
- (CLLocationDistance)deltaDistance { return number(_distanceValue, 0); }
- (CLLocationAccuracy)deltaDistanceAccuracy { return number(_accuracyValue, -1); }
- (CLLocationSpeed)speed { return number(_speedValue, -1); }
- (CLLocationSpeedAccuracy)speedAccuracy { return number(_speedAccuracyValue, -1); }
/// Now, if the time isn't known.
- (NSDate *)gpsDate { return _gpsTimeValue ? [NSDate dateWithTimeIntervalSinceReferenceDate:_gpsTimeValue.doubleValue] : [NSDate date]; }
- (CLLocationDistance)deltaAltitude { return number(_deltaAltitudeValue, 0); }
- (CLLocationAccuracy)verticalAccuracy { return number(_verticalAccuracyValue, -1); }
- (CMOdometerOriginDevice)originDevice { return _origin; }
- (NSNumber *)slope { return _slopeValue; }
- (NSNumber *)maxAbsSlope { return _maxAbsSlopeValue; }
@end

@implementation CMDyskineticSymptomResult {
    NSDate *_startDateValue;
    NSDate *_endDateValue;
    float _percentUnlikelyValue, _percentLikelyValue;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super init])) {
        _startDateValue = [coder decodeObjectOfClass:NSDate.class forKey:@"kCMMovementDisorderResultCodingKeyStartDate"];
        _endDateValue = [coder decodeObjectOfClass:NSDate.class forKey:@"kCMMovementDisorderResultCodingKeyEndDate"];
        _percentUnlikelyValue = [coder decodeFloatForKey:@"kCMMovementDisorderResultCodingKeyNoObservation"];
        _percentLikelyValue = [coder decodeFloatForKey:@"kCMMovementDisorderResultCodingKeyDyskinesiaLikely"];
    }
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_startDateValue forKey:@"kCMMovementDisorderResultCodingKeyStartDate"];
    [coder encodeObject:_endDateValue forKey:@"kCMMovementDisorderResultCodingKeyEndDate"];
    [coder encodeFloat:_percentUnlikelyValue forKey:@"kCMMovementDisorderResultCodingKeyNoObservation"];
    [coder encodeFloat:_percentLikelyValue forKey:@"kCMMovementDisorderResultCodingKeyDyskinesiaLikely"];
}
- (id)copyWithZone:(NSZone *)zone {
    CMDyskineticSymptomResult *copy = [[self.class allocWithZone:zone] init];
    copy->_startDateValue = _startDateValue;
    copy->_endDateValue = _endDateValue;
    copy->_percentUnlikelyValue = _percentUnlikelyValue;
    copy->_percentLikelyValue = _percentLikelyValue;
    return copy;
}
- (NSDate *)startDate { return _startDateValue; }
- (NSDate *)endDate { return _endDateValue; }
- (float)percentUnlikely { return _percentUnlikelyValue; }
- (float)percentLikely { return _percentLikelyValue; }
@end

@implementation CMTremorResult {
    NSDate *_startDateValue;
    NSDate *_endDateValue;
    float _percentUnknownValue, _percentNoneValue, _percentSlightValue, _percentMildValue, _percentModerateValue, _percentStrongValue;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super init])) {
        _startDateValue = [coder decodeObjectOfClass:NSDate.class forKey:@"kCMMovementDisorderResultCodingKeyStartDate"];
        _endDateValue = [coder decodeObjectOfClass:NSDate.class forKey:@"kCMMovementDisorderResultCodingKeyEndDate"];
        _percentUnknownValue = [coder decodeFloatForKey:@"kCMMovementDisorderResultCodingKeyNoObservation"];
        _percentNoneValue = [coder decodeFloatForKey:@"kCMMovementDisorderResultCodingKeyPercTremorAbsent"];
        _percentSlightValue = [coder decodeFloatForKey:@"kCMMovementDisorderResultCodingKeyPercTremorSlight"];
        _percentMildValue = [coder decodeFloatForKey:@"kCMMovementDisorderResultCodingKeyPercTremorMild"];
        _percentModerateValue = [coder decodeFloatForKey:@"kCMMovementDisorderResultCodingKeyPercTremorModerate"];
        _percentStrongValue = [coder decodeFloatForKey:@"kCMMovementDisorderResultCodingKeyPercTremorStrong"];
    }
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_startDateValue forKey:@"kCMMovementDisorderResultCodingKeyStartDate"];
    [coder encodeObject:_endDateValue forKey:@"kCMMovementDisorderResultCodingKeyEndDate"];
    [coder encodeFloat:_percentUnknownValue forKey:@"kCMMovementDisorderResultCodingKeyNoObservation"];
    [coder encodeFloat:_percentNoneValue forKey:@"kCMMovementDisorderResultCodingKeyPercTremorAbsent"];
    [coder encodeFloat:_percentSlightValue forKey:@"kCMMovementDisorderResultCodingKeyPercTremorSlight"];
    [coder encodeFloat:_percentMildValue forKey:@"kCMMovementDisorderResultCodingKeyPercTremorMild"];
    [coder encodeFloat:_percentModerateValue forKey:@"kCMMovementDisorderResultCodingKeyPercTremorModerate"];
    [coder encodeFloat:_percentStrongValue forKey:@"kCMMovementDisorderResultCodingKeyPercTremorStrong"];
}
- (id)copyWithZone:(NSZone *)zone {
    CMTremorResult *copy = [[self.class allocWithZone:zone] init];
    copy->_startDateValue = _startDateValue;
    copy->_endDateValue = _endDateValue;
    copy->_percentUnknownValue = _percentUnknownValue;
    copy->_percentNoneValue = _percentNoneValue;
    copy->_percentSlightValue = _percentSlightValue;
    copy->_percentMildValue = _percentMildValue;
    copy->_percentModerateValue = _percentModerateValue;
    copy->_percentStrongValue = _percentStrongValue;
    return copy;
}
- (NSDate *)startDate { return _startDateValue; }
- (NSDate *)endDate { return _endDateValue; }
- (float)percentUnknown { return _percentUnknownValue; }
- (float)percentNone { return _percentNoneValue; }
- (float)percentSlight { return _percentSlightValue; }
- (float)percentMild { return _percentMildValue; }
- (float)percentModerate { return _percentModerateValue; }
- (float)percentStrong { return _percentStrongValue; }
@end
