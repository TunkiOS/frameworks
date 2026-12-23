#import "Internal.h"

/// Calls a program's handler on its queue, unless updates stopped in the meantime.
static void (^deliver(id stream, NSOperationQueue *queue, void (^handler)(id, NSError *), Class type))(const double *) {
    __weak id weakStream = stream;
    handler = [handler copy];
    return ^(const double *reading) {
        id data = [[type alloc] initWithReading:reading];
        [queue addOperationWithBlock:^{
            if (weakStream && CMStreamIsActive(weakStream)) handler(data, nil);
        }];
    };
}

@implementation CMMotionManager {
    id _accelerometer, _gyroscope, _magnetometer, _motion;
    CMAttitudeReferenceFrame _frame;
}
@synthesize deviceMotionBody = _deviceMotionBody, showsDeviceMovementDisplay = _showsDeviceMovementDisplay;

- (instancetype)init {
    if ((self = [super init])) {
        _accelerometer = CMStreamCreate(CMStreamAccelerometer);
        _gyroscope = CMStreamCreate(CMStreamGyroscope);
        _magnetometer = CMStreamCreate(CMStreamMagnetometer);
        _motion = CMStreamCreate(CMStreamDeviceMotion);
        _frame = CMAttitudeReferenceFrameXArbitraryZVertical;
    }
    return self;
}
- (void)dealloc {
    for (id stream in @[_accelerometer, _gyroscope, _magnetometer, _motion]) CMStreamStop(stream);
}
/// The sensors need no permission.
+ (CMAuthorizationStatus)authorizationStatus { return CMAuthorizationStatusAuthorized; }

static id latest(id stream, Class type) {
    double reading[CMReadingLength];
    return CMStreamCopyLatest(stream, reading) ? [[type alloc] initWithReading:reading] : nil;
}
/// Without a queue or a handler nothing starts.
static void start(id stream, CMAttitudeReferenceFrame frame, NSOperationQueue *queue, void (^handler)(id, NSError *), Class type) {
    if (queue && handler) CMStreamStart(stream, frame, deliver(stream, queue, handler, type));
}

#pragma mark Accelerometer

- (NSTimeInterval)accelerometerUpdateInterval { return CMStreamGetInterval(_accelerometer); }
- (void)setAccelerometerUpdateInterval:(NSTimeInterval)interval { CMStreamSetInterval(_accelerometer, interval); }
- (BOOL)isAccelerometerAvailable { return CMStreamIsAvailable(CMStreamAccelerometer); }
- (BOOL)isAccelerometerActive { return CMStreamIsActive(_accelerometer); }
- (CMAccelerometerData *)accelerometerData { return latest(_accelerometer, CMAccelerometerData.class); }
- (void)startAccelerometerUpdates { CMStreamStart(_accelerometer, CMAttitudeReferenceFrameXArbitraryZVertical, nil); }
- (void)startAccelerometerUpdatesToQueue:(NSOperationQueue *)queue withHandler:(CMAccelerometerHandler)handler {
    start(_accelerometer, CMAttitudeReferenceFrameXArbitraryZVertical, queue, (id)handler, CMAccelerometerData.class);
}
- (void)stopAccelerometerUpdates { CMStreamStop(_accelerometer); }

#pragma mark Gyroscope

- (NSTimeInterval)gyroUpdateInterval { return CMStreamGetInterval(_gyroscope); }
- (void)setGyroUpdateInterval:(NSTimeInterval)interval { CMStreamSetInterval(_gyroscope, interval); }
- (BOOL)isGyroAvailable { return CMStreamIsAvailable(CMStreamGyroscope); }
- (BOOL)isGyroActive { return CMStreamIsActive(_gyroscope); }
- (CMGyroData *)gyroData { return latest(_gyroscope, CMGyroData.class); }
- (void)startGyroUpdates { CMStreamStart(_gyroscope, CMAttitudeReferenceFrameXArbitraryZVertical, nil); }
- (void)startGyroUpdatesToQueue:(NSOperationQueue *)queue withHandler:(CMGyroHandler)handler {
    start(_gyroscope, CMAttitudeReferenceFrameXArbitraryZVertical, queue, (id)handler, CMGyroData.class);
}
- (void)stopGyroUpdates { CMStreamStop(_gyroscope); }

#pragma mark Magnetometer

- (NSTimeInterval)magnetometerUpdateInterval { return CMStreamGetInterval(_magnetometer); }
- (void)setMagnetometerUpdateInterval:(NSTimeInterval)interval { CMStreamSetInterval(_magnetometer, interval); }
- (BOOL)isMagnetometerAvailable { return CMStreamIsAvailable(CMStreamMagnetometer); }
- (BOOL)isMagnetometerActive { return CMStreamIsActive(_magnetometer); }
- (CMMagnetometerData *)magnetometerData { return latest(_magnetometer, CMMagnetometerData.class); }
- (void)startMagnetometerUpdates { CMStreamStart(_magnetometer, CMAttitudeReferenceFrameXArbitraryZVertical, nil); }
- (void)startMagnetometerUpdatesToQueue:(NSOperationQueue *)queue withHandler:(CMMagnetometerHandler)handler {
    start(_magnetometer, CMAttitudeReferenceFrameXArbitraryZVertical, queue, (id)handler, CMMagnetometerData.class);
}
- (void)stopMagnetometerUpdates { CMStreamStop(_magnetometer); }

#pragma mark Device motion

+ (CMAttitudeReferenceFrame)availableAttitudeReferenceFrames { return CMStreamReferenceFrames(); }
- (CMAttitudeReferenceFrame)attitudeReferenceFrame { return _frame; }
- (NSTimeInterval)deviceMotionUpdateInterval { return CMStreamGetInterval(_motion); }
- (void)setDeviceMotionUpdateInterval:(NSTimeInterval)interval { CMStreamSetInterval(_motion, interval); }
- (BOOL)isDeviceMotionAvailable { return CMStreamIsAvailable(CMStreamDeviceMotion); }
- (BOOL)isDeviceMotionActive { return CMStreamIsActive(_motion); }
- (CMDeviceMotion *)deviceMotion { return latest(_motion, CMDeviceMotion.class); }
- (void)startDeviceMotionUpdates { [self startDeviceMotionUpdatesUsingReferenceFrame:CMAttitudeReferenceFrameXArbitraryZVertical]; }
- (void)startDeviceMotionUpdatesUsingReferenceFrame:(CMAttitudeReferenceFrame)frame {
    if (CMStreamStart(_motion, frame, nil)) _frame = frame;
}
- (void)startDeviceMotionUpdatesToQueue:(NSOperationQueue *)queue withHandler:(CMDeviceMotionHandler)handler {
    [self startDeviceMotionUpdatesUsingReferenceFrame:CMAttitudeReferenceFrameXArbitraryZVertical toQueue:queue withHandler:handler];
}
- (void)startDeviceMotionUpdatesUsingReferenceFrame:(CMAttitudeReferenceFrame)frame toQueue:(NSOperationQueue *)queue withHandler:(CMDeviceMotionHandler)handler {
    if (queue && handler && CMStreamStart(_motion, frame, deliver(_motion, queue, (id)handler, CMDeviceMotion.class))) _frame = frame;
}
- (void)stopDeviceMotionUpdates { CMStreamStop(_motion); }
@end

#pragma mark - Altitude

@implementation CMAltitudeData {
    float _meters, _pascals;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)initWithReading:(const double *)reading {
    if ((self = [super initWithTimestamp:reading[0]])) {
        _meters = reading[1];
        _pascals = reading[2] * 1000;
    }
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) {
        _meters = [coder decodeDoubleForKey:@"kCMAltitudeCodingKeyAltitude"];
        _pascals = [coder decodeDoubleForKey:@"kCMAltitudeCodingKeyPressure"];
    }
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeDouble:_meters forKey:@"kCMAltitudeCodingKeyAltitude"];
    [coder encodeDouble:_pascals forKey:@"kCMAltitudeCodingKeyPressure"];
}
- (id)copyWithZone:(NSZone *)zone {
    CMAltitudeData *copy = [super copyWithZone:zone];
    copy->_meters = _meters;
    copy->_pascals = _pascals;
    return copy;
}
- (NSNumber *)relativeAltitude { return @(_meters); }
/// In kilopascal. The archive has pascal.
- (NSNumber *)pressure { return @(_pascals / 1000); }
- (NSString *)description { return [NSString stringWithFormat:@"Altitude %f Pressure %f @ %f", _meters, _pascals, self.timestamp]; }
@end

@implementation CMAbsoluteAltitudeData {
    double _altitudeValue, _accuracyValue, _precisionValue;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) {
        _altitudeValue = [coder decodeDoubleForKey:@"kCMAbsoluteAltitudeCodingKeyAltitude"];
        _accuracyValue = [coder decodeDoubleForKey:@"kCMAbsoluteAltitudeCodingKeyAccuracy"];
        _precisionValue = [coder decodeDoubleForKey:@"kCMAbsoluteAltitudeCodingKeyPrecision"];
    }
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeDouble:_altitudeValue forKey:@"kCMAbsoluteAltitudeCodingKeyAltitude"];
    [coder encodeDouble:_accuracyValue forKey:@"kCMAbsoluteAltitudeCodingKeyAccuracy"];
    [coder encodeDouble:_precisionValue forKey:@"kCMAbsoluteAltitudeCodingKeyPrecision"];
}
- (id)copyWithZone:(NSZone *)zone {
    CMAbsoluteAltitudeData *copy = [super copyWithZone:zone];
    copy->_altitudeValue = _altitudeValue;
    copy->_accuracyValue = _accuracyValue;
    copy->_precisionValue = _precisionValue;
    return copy;
}
- (double)altitude { return _altitudeValue; }
- (double)accuracy { return _accuracyValue; }
- (double)precision { return _precisionValue; }
@end

@implementation CMAltimeter { id _stream; }
- (instancetype)init {
    if ((self = [super init])) _stream = CMStreamCreate(CMStreamAltitude);
    return self;
}
- (void)dealloc { CMStreamStop(_stream); }
+ (BOOL)isRelativeAltitudeAvailable { return CMStreamIsAvailable(CMStreamAltitude); }
+ (CMAuthorizationStatus)authorizationStatus { return CMAuthorizationStatusAuthorized; }
- (void)startRelativeAltitudeUpdatesToQueue:(NSOperationQueue *)queue withHandler:(CMAltitudeHandler)handler { start(_stream, 0, queue, (id)handler, CMAltitudeData.class); }
- (void)stopRelativeAltitudeUpdates { CMStreamStop(_stream); }
/// It takes the height of the place that the device is at, which isn't known.
+ (BOOL)isAbsoluteAltitudeAvailable { return NO; }
- (void)startAbsoluteAltitudeUpdatesToQueue:(NSOperationQueue *)queue withHandler:(CMAbsoluteAltitudeHandler)handler {
    [queue addOperationWithBlock:^{ handler(nil, CMUnavailable(CMErrorNotAvailable)); }];
}
- (void)stopAbsoluteAltitudeUpdates {}
@end
