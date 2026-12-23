#import "Internal.h"

// Headphones with sensors, recordings and batches of readings: there are none here.

@implementation CMHeadphoneMotionManager
@synthesize delegate = _delegate;
+ (CMAuthorizationStatus)authorizationStatus { return CMAuthorizationStatusNotDetermined; }
- (BOOL)isDeviceMotionAvailable { return NO; }
- (BOOL)isDeviceMotionActive { return NO; }
- (BOOL)isConnectionStatusActive { return NO; }
- (CMDeviceMotion *)deviceMotion { return nil; }
- (void)startDeviceMotionUpdates {}
- (void)startDeviceMotionUpdatesToQueue:(NSOperationQueue *)queue withHandler:(CMHeadphoneDeviceMotionHandler)handler {
    [queue addOperationWithBlock:^{ handler(nil, CMUnavailable(CMErrorNotAvailable)); }];
}
- (void)stopDeviceMotionUpdates {}
- (void)startConnectionStatusUpdates {}
- (void)stopConnectionStatusUpdates {}
@end

@implementation CMHeadphoneActivityManager
+ (CMAuthorizationStatus)authorizationStatus { return CMAuthorizationStatusNotDetermined; }
- (BOOL)isActivityAvailable { return NO; }
- (BOOL)isActivityActive { return NO; }
- (BOOL)isStatusAvailable { return NO; }
- (BOOL)isStatusActive { return NO; }
- (void)startActivityUpdatesToQueue:(NSOperationQueue *)queue withHandler:(CMHeadphoneActivityHandler)handler {
    [queue addOperationWithBlock:^{ handler(nil, CMUnavailable(CMErrorNotAvailable)); }];
}
- (void)stopActivityUpdates {}
- (void)startStatusUpdatesToQueue:(NSOperationQueue *)queue withHandler:(CMHeadphoneActivityStatusHandler)handler {
    [queue addOperationWithBlock:^{ handler(CMHeadphoneActivityStatusDisconnected, CMUnavailable(CMErrorNotAvailable)); }];
}
- (void)stopStatusUpdates {}
@end

@implementation CMSensorDataList
- (NSUInteger)countByEnumeratingWithState:(NSFastEnumerationState *)state objects:(id __unsafe_unretained _Nullable [])buffer count:(NSUInteger)length { return 0; }
@end

@implementation CMSensorRecorder
+ (BOOL)isAccelerometerRecordingAvailable { return NO; }
+ (CMAuthorizationStatus)authorizationStatus { return CMAuthorizationStatusNotDetermined; }
+ (BOOL)isAuthorizedForRecording { return NO; }
- (CMSensorDataList *)accelerometerDataFromDate:(NSDate *)fromDate toDate:(NSDate *)toDate { return nil; }
- (void)recordAccelerometerForDuration:(NSTimeInterval)duration {}
@end

@implementation CMBatchedSensorManager
+ (CMAuthorizationStatus)authorizationStatus { return CMAuthorizationStatusNotDetermined; }
+ (BOOL)isAccelerometerSupported { return NO; }
+ (BOOL)isDeviceMotionSupported { return NO; }
- (BOOL)isAccelerometerActive { return NO; }
- (BOOL)isDeviceMotionActive { return NO; }
- (NSInteger)accelerometerDataFrequency { return 0; }
- (NSInteger)deviceMotionDataFrequency { return 0; }
- (NSArray<CMAccelerometerData *> *)accelerometerBatch { return nil; }
- (NSArray<CMDeviceMotion *> *)deviceMotionBatch { return nil; }
- (void)startAccelerometerUpdates {}
- (void)startAccelerometerUpdatesWithHandler:(void (^)(NSArray<CMAccelerometerData *> *, NSError *))handler { [self refuse:(id)handler]; }
- (void)stopAccelerometerUpdates {}
- (void)startDeviceMotionUpdates {}
- (void)startDeviceMotionUpdatesWithHandler:(void (^)(NSArray<CMDeviceMotion *> *, NSError *))handler { [self refuse:(id)handler]; }
- (void)stopDeviceMotionUpdates {}
- (void)refuse:(void (^)(NSArray *, NSError *))handler {
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), ^{ handler(nil, CMUnavailable(CMErrorNotAvailable)); });
}
@end
