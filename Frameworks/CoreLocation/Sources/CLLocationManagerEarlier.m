#import <CoreLocation/CoreLocation.h>
#import <TargetConditionals.h>
#import <objc/runtime.h>

// Members Swift can't see on every platform this is built for: the ones Apple replaced before iOS 7, and the ones
// that are only on iOS or only on newer systems.

#define HIDDEN __attribute__((visibility("hidden")))
extern HIDDEN BOOL CLLocationManagerIsEnabled(void);
extern HIDDEN NSString *CLLocationManagerPurpose(CLLocationManager *manager);
extern HIDDEN void CLLocationManagerSetPurpose(CLLocationManager *manager, NSString *purpose);

@implementation CLLocationManager (Earlier)

+ (BOOL)regionMonitoringAvailable { return CLLocationManagerIsEnabled(); }
+ (BOOL)regionMonitoringEnabled { return CLLocationManagerIsEnabled(); }
- (BOOL)locationServicesEnabled { return CLLocationManagerIsEnabled(); }
- (BOOL)headingAvailable { return NO; }
- (NSString *)purpose { return CLLocationManagerPurpose(self); }
- (void)setPurpose:(NSString *)purpose { CLLocationManagerSetPurpose(self, purpose); }

- (void)startMonitoringForRegion:(CLRegion *)region desiredAccuracy:(CLLocationAccuracy)accuracy {
    [self startMonitoringForRegion:region];
}

@end

// Not in the headers; the names and types are those the Objective-C runtime lists on macOS 27.0.
@implementation CLLocationManager (Hidden)

// Location is allowed or not for the running program only, so another one's name changes nothing, and messages come to the
// thread the manager is made on.
- (instancetype)initWithEffectiveBundleIdentifier:(NSString *)identifier delegate:(id<CLLocationManagerDelegate>)delegate onQueue:(dispatch_queue_t)queue {
    if ((self = [self init])) self.delegate = delegate;
    return self;
}

// QUIRK: programs that aren't known haven't been asked about, and neither has nil. Observed on macOS 27.0; the public test
// pins it.
+ (CLAuthorizationStatus)authorizationStatusForBundleIdentifier:(NSString *)identifier {
    BOOL isThis = identifier && [NSBundle.mainBundle.bundleIdentifier isEqual:identifier];
    return isThis ? [CLLocationManager authorizationStatus] : kCLAuthorizationStatusNotDetermined;
}

- (BOOL)_limitsPrecision { return self.accuracyAuthorization != CLAccuracyAuthorizationFullAccuracy; }

@end

@implementation CLLocationManager (Later)

- (id<CLBodyIdentifiable>)headingBody { return objc_getAssociatedObject(self, @selector(headingBody)); }

- (void)setHeadingBody:(id<CLBodyIdentifiable>)body {
    objc_setAssociatedObject(self, @selector(headingBody), body, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

#if TARGET_OS_IPHONE

- (void)stopUpdatingHeading {}

- (BOOL)showsBackgroundLocationIndicator {
    return [objc_getAssociatedObject(self, @selector(showsBackgroundLocationIndicator)) boolValue];
}

- (void)setShowsBackgroundLocationIndicator:(BOOL)shows {
    objc_setAssociatedObject(self, @selector(showsBackgroundLocationIndicator), @(shows), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

#if !TARGET_OS_MACCATALYST

// No server sends any here.
- (void)startMonitoringLocationPushesWithCompletion:(void (^)(NSData *, NSError *))completion {
    if (!completion) return;
    dispatch_async(dispatch_get_main_queue(), ^{
        completion(nil, [NSError errorWithDomain:CLLocationPushServiceErrorDomain
                                            code:CLLocationPushServiceErrorUnsupportedPlatform
                                        userInfo:nil]);
    });
}

- (void)stopMonitoringLocationPushes {}

#endif
#endif

@end
