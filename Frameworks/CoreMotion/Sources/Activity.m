#import "Internal.h"

// Nothing counts steps or tells kinds of motion apart here: the services say that they aren't available, and queries have an error.
// The data classes read archives. Their keys were found as LogItems.m says.

@implementation CMMotionActivity {
    NSInteger _type, _confidenceValue;
    NSTimeInterval _start;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) {
        _type = [coder decodeIntegerForKey:@"kCMMotionActivityCodingKeyType"];
        _confidenceValue = [coder decodeIntegerForKey:@"kCMMotionActivityCodingKeyConfidence"];
        _start = [coder decodeDoubleForKey:@"kCMMotionActivityCodingKeyStartTime"];
    }
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeInteger:_type forKey:@"kCMMotionActivityCodingKeyType"];
    [coder encodeInteger:_confidenceValue forKey:@"kCMMotionActivityCodingKeyConfidence"];
    [coder encodeDouble:_start forKey:@"kCMMotionActivityCodingKeyStartTime"];
}
- (id)copyWithZone:(NSZone *)zone {
    CMMotionActivity *copy = [super copyWithZone:zone];
    copy->_type = _type;
    copy->_confidenceValue = _confidenceValue;
    copy->_start = _start;
    return copy;
}
- (CMMotionActivityConfidence)confidence { return _confidenceValue; }
- (NSDate *)startDate { return [NSDate dateWithTimeIntervalSinceReferenceDate:_start]; }
- (BOOL)unknown { return (CMActivityKindsOfNumber(_type) & CMActivityUnknown) != 0; }
- (BOOL)stationary { return (CMActivityKindsOfNumber(_type) & CMActivityStationary) != 0; }
- (BOOL)walking { return (CMActivityKindsOfNumber(_type) & CMActivityWalking) != 0; }
- (BOOL)running { return (CMActivityKindsOfNumber(_type) & CMActivityRunning) != 0; }
- (BOOL)automotive { return (CMActivityKindsOfNumber(_type) & CMActivityAutomotive) != 0; }
- (BOOL)cycling { return (CMActivityKindsOfNumber(_type) & CMActivityCycling) != 0; }
- (NSString *)description {
    BOOL cycling = (CMActivityKindsOfNumber(_type) & CMActivityCycling) != 0;
    return [NSString stringWithFormat:@"CMMotionActivity @ %f,<startDate,%@,confidence,%ld,unknown,%d,stationary,%d,walking,%d,running,%d,cycling,%d,automotive,%d>",
            self.timestamp, self.startDate, (long)self.confidence, self.unknown, self.stationary, self.walking, self.running, cycling, self.automotive];
}
@end

@implementation CMMotionActivityManager
+ (BOOL)isActivityAvailable { return NO; }
+ (CMAuthorizationStatus)authorizationStatus { return CMAuthorizationStatusNotDetermined; }
- (void)queryActivityStartingFromDate:(NSDate *)start toDate:(NSDate *)end toQueue:(NSOperationQueue *)queue withHandler:(CMMotionActivityQueryHandler)handler {
    [queue addOperationWithBlock:^{ handler(nil, CMUnavailable(CMErrorMotionActivityNotAvailable)); }];
}
- (void)startActivityUpdatesToQueue:(NSOperationQueue *)queue withHandler:(CMMotionActivityHandler)handler {}
- (void)stopActivityUpdates {}
@end

#pragma mark - Steps

@implementation CMPedometerData {
    NSDate *_startDateValue;
    NSDate *_endDateValue;
    NSNumber *_numberOfStepsValue;
    NSNumber *_distanceValue;
    NSNumber *_floorsAscendedValue;
    NSNumber *_floorsDescendedValue;
    NSNumber *_currentPaceValue;
    NSNumber *_currentCadenceValue;
    NSNumber *_activeTimeValue;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super init])) {
        _startDateValue = [coder decodeObjectOfClass:NSDate.class forKey:@"kCMPedometerDataCodingKeyStartDate"];
        _endDateValue = [coder decodeObjectOfClass:NSDate.class forKey:@"kCMPedometerDataCodingKeyEndDate"];
        _numberOfStepsValue = [coder decodeObjectOfClass:NSNumber.class forKey:@"kCMPedometerDataCodingKeyNumberOfSteps"];
        _distanceValue = [coder decodeObjectOfClass:NSNumber.class forKey:@"kCMPedometerDataCodingKeyDistance"];
        _floorsAscendedValue = [coder decodeObjectOfClass:NSNumber.class forKey:@"kCMPedometerDataCodingKeyFloorAscended"];
        _floorsDescendedValue = [coder decodeObjectOfClass:NSNumber.class forKey:@"kCMPedometerDataCodingKeyFloorDescended"];
        _currentPaceValue = [coder decodeObjectOfClass:NSNumber.class forKey:@"kCMPedometerDataCodingKeyPace"];
        _currentCadenceValue = [coder decodeObjectOfClass:NSNumber.class forKey:@"kCMPedometerDataCodingKeyCurrentCadence"];
        _activeTimeValue = [coder decodeObjectOfClass:NSNumber.class forKey:@"kCMPedometerDataCodingKeyActiveTime"];
    }
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_startDateValue forKey:@"kCMPedometerDataCodingKeyStartDate"];
    [coder encodeObject:_endDateValue forKey:@"kCMPedometerDataCodingKeyEndDate"];
    [coder encodeObject:_numberOfStepsValue forKey:@"kCMPedometerDataCodingKeyNumberOfSteps"];
    [coder encodeObject:_distanceValue forKey:@"kCMPedometerDataCodingKeyDistance"];
    [coder encodeObject:_floorsAscendedValue forKey:@"kCMPedometerDataCodingKeyFloorAscended"];
    [coder encodeObject:_floorsDescendedValue forKey:@"kCMPedometerDataCodingKeyFloorDescended"];
    [coder encodeObject:_currentPaceValue forKey:@"kCMPedometerDataCodingKeyPace"];
    [coder encodeObject:_currentCadenceValue forKey:@"kCMPedometerDataCodingKeyCurrentCadence"];
    [coder encodeObject:_activeTimeValue forKey:@"kCMPedometerDataCodingKeyActiveTime"];
}
- (id)copyWithZone:(NSZone *)zone {
    CMPedometerData *copy = [[self.class allocWithZone:zone] init];
    copy->_startDateValue = _startDateValue;
    copy->_endDateValue = _endDateValue;
    copy->_numberOfStepsValue = _numberOfStepsValue;
    copy->_distanceValue = _distanceValue;
    copy->_floorsAscendedValue = _floorsAscendedValue;
    copy->_floorsDescendedValue = _floorsDescendedValue;
    copy->_currentPaceValue = _currentPaceValue;
    copy->_currentCadenceValue = _currentCadenceValue;
    copy->_activeTimeValue = _activeTimeValue;
    return copy;
}
- (NSDate *)startDate { return _startDateValue; }
- (NSDate *)endDate { return _endDateValue; }
- (NSNumber *)numberOfSteps { return _numberOfStepsValue; }
- (NSNumber *)distance { return _distanceValue; }
- (NSNumber *)floorsAscended { return _floorsAscendedValue; }
- (NSNumber *)floorsDescended { return _floorsDescendedValue; }
- (NSNumber *)currentPace { return _currentPaceValue; }
- (NSNumber *)currentCadence { return _currentCadenceValue; }
/// The time that the steps took for each meter.
- (NSNumber *)averageActivePace {
    double meters = _distanceValue.doubleValue;
    return _activeTimeValue && meters > 0 ? @(_activeTimeValue.doubleValue / meters) : nil;
}
- (NSString *)description {
    return [NSString stringWithFormat:@"CMPedometerData,<startDate %@ endDate %@ steps %@ distance %@ floorsAscended %@ floorsDescended %@ currentPace %@ currentCadence %@ averageActivePace %@>",
            _startDateValue, _endDateValue, _numberOfStepsValue, _distanceValue, _floorsAscendedValue, _floorsDescendedValue, _currentPaceValue, _currentCadenceValue,
            self.averageActivePace];
}
@end

@implementation CMPedometerEvent {
    NSDate *_dateValue;
    CMPedometerEventType _typeValue;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super init])) {
        _dateValue = [coder decodeObjectOfClass:NSDate.class forKey:@"kCMPedometerEventKeyEventDate"];
        _typeValue = [coder decodeIntegerForKey:@"kCMPedometerEventKeyEventType"];
    }
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_dateValue forKey:@"kCMPedometerEventKeyEventDate"];
    [coder encodeInteger:_typeValue forKey:@"kCMPedometerEventKeyEventType"];
}
- (id)copyWithZone:(NSZone *)zone {
    CMPedometerEvent *copy = [[self.class allocWithZone:zone] init];
    copy->_dateValue = _dateValue;
    copy->_typeValue = _typeValue;
    return copy;
}
- (NSDate *)date { return _dateValue; }
- (CMPedometerEventType)type { return _typeValue; }
- (NSString *)description {
    return [NSString stringWithFormat:@"CMPedometerEvent,<eventDate, %@, eventType, %@>", _dateValue, _typeValue == CMPedometerEventTypePause ? @"Pause" : @"Resume"];
}
@end

/// Calls a handler that has no queue of its own.
static void later(void (^work)(void)) { dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), work); }

@implementation CMPedometer
+ (BOOL)isStepCountingAvailable { return NO; }
+ (BOOL)isDistanceAvailable { return NO; }
+ (BOOL)isFloorCountingAvailable { return NO; }
+ (BOOL)isPaceAvailable { return NO; }
+ (BOOL)isCadenceAvailable { return NO; }
+ (BOOL)isPedometerEventTrackingAvailable { return NO; }
+ (CMAuthorizationStatus)authorizationStatus { return CMAuthorizationStatusNotDetermined; }
- (void)queryPedometerDataFromDate:(NSDate *)start toDate:(NSDate *)end withHandler:(CMPedometerHandler)handler {
    later(^{ handler(nil, CMUnavailable(CMErrorMotionActivityNotAvailable)); });
}
- (void)startPedometerUpdatesFromDate:(NSDate *)start withHandler:(CMPedometerHandler)handler {
    later(^{ handler(nil, CMUnavailable(CMErrorMotionActivityNotAvailable)); });
}
- (void)stopPedometerUpdates {}
- (void)startPedometerEventUpdatesWithHandler:(CMPedometerEventHandler)handler {
    later(^{ handler(nil, CMUnavailable(CMErrorMotionActivityNotAvailable)); });
}
- (void)stopPedometerEventUpdates {}
@end

@implementation CMStepCounter
+ (BOOL)isStepCountingAvailable { return NO; }
- (void)queryStepCountStartingFrom:(NSDate *)start to:(NSDate *)end toQueue:(NSOperationQueue *)queue withHandler:(CMStepQueryHandler)handler {
    [queue addOperationWithBlock:^{ handler(0, CMUnavailable(CMErrorMotionActivityNotAvailable)); }];
}
- (void)startStepCountingUpdatesToQueue:(NSOperationQueue *)queue updateOn:(NSInteger)stepCounts withHandler:(CMStepUpdateHandler)handler {
    [queue addOperationWithBlock:^{ handler(0, [NSDate date], CMUnavailable(CMErrorMotionActivityNotAvailable)); }];
}
- (void)stopStepCountingUpdates {}
@end
