#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

// The accelerometer of older programs, written in Objective-C because Swift
// cannot use these obsoleted declarations. There is no accelerometer here,
// so the delegate hears, at each interval, of a device held still and upright
// in the interface's orientation: a program that hears nothing might take
// the device for lying flat or falling.

NS_ASSUME_NONNULL_BEGIN

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"

@implementation UIAcceleration {
    NSTimeInterval _timestamp;
    UIAccelerationValue _x, _y, _z;
}

- (instancetype)initWithCompatTimestamp:(NSTimeInterval)timestamp x:(UIAccelerationValue)x y:(UIAccelerationValue)y z:(UIAccelerationValue)z {
    if ((self = [super init])) {
        _timestamp = timestamp;
        _x = x;
        _y = y;
        _z = z;
    }
    return self;
}

- (NSTimeInterval)timestamp { return _timestamp; }
- (UIAccelerationValue)x { return _x; }
- (UIAccelerationValue)y { return _y; }
- (UIAccelerationValue)z { return _z; }

@end

/// Gravity in multiples of g, in the device's axes (x toward the right of the
/// portrait screen, y toward its top, z out of it), for a device held
/// upright in an interface orientation; anything unknown is portrait.
static void UIAccelerometerStillGravity(UIInterfaceOrientation orientation, double *x, double *y) {
    switch (orientation) {
    case UIInterfaceOrientationPortraitUpsideDown: *x = 0; *y = 1; break;
    case UIInterfaceOrientationLandscapeRight: *x = -1; *y = 0; break;
    case UIInterfaceOrientationLandscapeLeft: *x = 1; *y = 0; break;
    default: *x = 0; *y = -1; break;
    }
}

/// The seconds between readings: no less than a hundredth of a second and
/// no more than one.
static NSTimeInterval UIAccelerometerHeldInterval(NSTimeInterval requested) {
    if (!(requested >= 0.01)) return 0.01;
    return requested > 1 ? 1 : requested;
}

@implementation UIAccelerometer {
    NSTimeInterval _updateInterval;
    __weak id<UIAccelerometerDelegate> _delegate;
    BOOL _scheduled;
}

+ (UIAccelerometer *)sharedAccelerometer {
    static UIAccelerometer *shared;
    if (shared == nil) shared = [[UIAccelerometer alloc] init];
    return shared;
}

// QUIRK: the interval is 0 until set and keeps what it is set to, even past
// the range readings come at; observed on Mac Catalyst 27.0, pinned by
// runMotionTests.
- (NSTimeInterval)updateInterval { return _updateInterval; }
- (void)setUpdateInterval:(NSTimeInterval)updateInterval { _updateInterval = updateInterval; }

- (nullable id<UIAccelerometerDelegate>)delegate { return _delegate; }

- (void)setDelegate:(nullable id<UIAccelerometerDelegate>)delegate {
    _delegate = delegate;
    [self _compatSchedule];
}

/// Tells the delegate of a reading after the interval, on the main queue,
/// for as long as there is a delegate.
- (void)_compatSchedule {
    if (_scheduled || _delegate == nil) return;
    _scheduled = YES;
    __weak UIAccelerometer *weakSelf = self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(UIAccelerometerHeldInterval(_updateInterval) * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        UIAccelerometer *accelerometer = weakSelf;
        if (accelerometer == nil) return;
        accelerometer->_scheduled = NO;
        id<UIAccelerometerDelegate> delegate = accelerometer->_delegate;
        if (delegate == nil) return;
        double x, y;
        UIAccelerometerStillGravity(UIApplication.sharedApplication.statusBarOrientation, &x, &y);
        UIAcceleration *reading = [[UIAcceleration alloc] initWithCompatTimestamp:CACurrentMediaTime() x:x y:y z:0];
        if ([delegate respondsToSelector:@selector(accelerometer:didAccelerate:)]) {
            [delegate accelerometer:accelerometer didAccelerate:reading];
        }
        [accelerometer _compatSchedule];
    });
}

@end

#pragma clang diagnostic pop

NS_ASSUME_NONNULL_END
