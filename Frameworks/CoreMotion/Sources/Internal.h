#import <CoreMotion/CoreMotion.h>

// Classes that only other platforms have are in the Mac's library too.
#pragma clang diagnostic ignored "-Wunguarded-availability"
#pragma clang diagnostic ignored "-Wunguarded-availability-new"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

#define HIDDEN __attribute__((visibility("hidden")))

extern HIDDEN CMRotationMatrix CMMatrixOfQuaternion(CMQuaternion quaternion);
/// Roll, pitch and yaw.
extern HIDDEN CMAcceleration CMAnglesOfQuaternion(CMQuaternion quaternion);
extern HIDDEN CMAcceleration CMGravityOfQuaternion(CMQuaternion quaternion);
/// What turned the device from another attitude to this one.
extern HIDDEN CMQuaternion CMQuaternionRelative(CMQuaternion quaternion, CMQuaternion other);

/// The kinds of motion for a number in an archive.
typedef NS_OPTIONS(NSUInteger, CMActivityKinds) {
    CMActivityUnknown = 1, CMActivityStationary = 2, CMActivityWalking = 4, CMActivityRunning = 8, CMActivityAutomotive = 16, CMActivityCycling = 32,
};
extern HIDDEN CMActivityKinds CMActivityKindsOfNumber(NSInteger number);

/// What a program asks for.
typedef NS_ENUM(NSInteger, CMStreamKind) { CMStreamAccelerometer, CMStreamGyroscope, CMStreamMagnetometer, CMStreamDeviceMotion, CMStreamAltitude };
/// The numbers of a reading of device motion. Other readings have a time and then one or three values.
enum { CMReadingTime, CMReadingQuaternion, CMReadingAcceleration = 5, CMReadingRotationRate = 8, CMReadingField = 11, CMReadingHasField = 14, CMReadingHeading, CMReadingLength };

extern HIDDEN BOOL CMStreamIsAvailable(CMStreamKind kind);
extern HIDDEN CMAttitudeReferenceFrame CMStreamReferenceFrames(void);
extern HIDDEN id CMStreamCreate(CMStreamKind kind) NS_RETURNS_RETAINED;
extern HIDDEN double CMStreamGetInterval(id stream);
extern HIDDEN void CMStreamSetInterval(id stream, double interval);
/// Whether the stream started, or was started before. The block is called on the main thread.
extern HIDDEN BOOL CMStreamStart(id stream, CMAttitudeReferenceFrame frame, void (^handler)(const double *reading));
extern HIDDEN void CMStreamStop(id stream);
extern HIDDEN BOOL CMStreamIsActive(id stream);
/// The latest reading, if there is one.
extern HIDDEN BOOL CMStreamCopyLatest(id stream, double *reading);

@interface CMLogItem ()
- (instancetype)initWithTimestamp:(NSTimeInterval)timestamp;
@end
@interface CMAttitude ()
- (instancetype)initWithQuaternion:(CMQuaternion)quaternion;
@end
@interface CMAccelerometerData ()
- (instancetype)initWithReading:(const double *)reading;
@end
@interface CMGyroData ()
- (instancetype)initWithReading:(const double *)reading;
@end
@interface CMMagnetometerData ()
- (instancetype)initWithReading:(const double *)reading;
@end
@interface CMDeviceMotion ()
- (instancetype)initWithReading:(const double *)reading;
@end
@interface CMAltitudeData ()
- (instancetype)initWithReading:(const double *)reading;
@end

/// The error for a service that isn't there.
static inline NSError *CMUnavailable(CMError code) { return [NSError errorWithDomain:CMErrorDomain code:code userInfo:nil]; }
