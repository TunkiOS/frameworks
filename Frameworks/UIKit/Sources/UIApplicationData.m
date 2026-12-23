// The data the application, scene, device and trait headers declare, the
// image encoding functions and UIApplicationMain. The values of the data
// were read from the system's Mac Catalyst UIKit (see Constants.tsv).

#import <UIKit/UIKit.h>

const UIBackgroundTaskIdentifier UIBackgroundTaskInvalid = 0;
const NSTimeInterval UIApplicationBackgroundFetchIntervalMinimum = 0;
const NSTimeInterval UIApplicationBackgroundFetchIntervalNever = DBL_MAX;

NSNotificationName const UIApplicationDidFinishLaunchingNotification = @"UIApplicationDidFinishLaunchingNotification";
NSNotificationName const UIApplicationDidBecomeActiveNotification = @"UIApplicationDidBecomeActiveNotification";
NSNotificationName const UIApplicationWillResignActiveNotification = @"UIApplicationWillResignActiveNotification";
NSNotificationName const UIApplicationDidEnterBackgroundNotification = @"UIApplicationDidEnterBackgroundNotification";
NSNotificationName const UIApplicationWillEnterForegroundNotification = @"UIApplicationWillEnterForegroundNotification";
NSNotificationName const UIApplicationWillTerminateNotification = @"UIApplicationWillTerminateNotification";
NSNotificationName const UIApplicationDidReceiveMemoryWarningNotification = @"UIApplicationDidReceiveMemoryWarningNotification";

NSNotificationName const UISceneWillConnectNotification = @"UISceneWillConnectNotification";
NSNotificationName const UISceneDidDisconnectNotification = @"UISceneDidDisconnectNotification";
NSNotificationName const UISceneDidActivateNotification = @"UISceneDidActivateNotification";
NSNotificationName const UISceneWillDeactivateNotification = @"UISceneWillDeactivateNotification";
NSNotificationName const UISceneWillEnterForegroundNotification = @"UISceneWillEnterForegroundNotification";
NSNotificationName const UISceneDidEnterBackgroundNotification = @"UISceneDidEnterBackgroundNotification";

NSNotificationName const UIDeviceOrientationDidChangeNotification = @"UIDeviceOrientationDidChangeNotification";
NSNotificationName const UIDeviceBatteryStateDidChangeNotification = @"UIDeviceBatteryStateDidChangeNotification";
NSNotificationName const UIDeviceBatteryLevelDidChangeNotification = @"UIDeviceBatteryLevelDidChangeNotification";
NSNotificationName const UIDeviceProximityStateDidChangeNotification = @"UIDeviceProximityStateDidChangeNotification";

UISceneSessionRole const UIWindowSceneSessionRoleApplication = @"UIWindowSceneSessionRoleApplication";
UISceneSessionRole const UIWindowSceneSessionRoleExternalDisplayNonInteractive = @"UIWindowSceneSessionRoleExternalDisplayNonInteractive";

UIContentSizeCategory const UIContentSizeCategoryUnspecified = @"_UICTContentSizeCategoryUnspecified";
UIContentSizeCategory const UIContentSizeCategoryExtraSmall = @"UICTContentSizeCategoryXS";
UIContentSizeCategory const UIContentSizeCategorySmall = @"UICTContentSizeCategoryS";
UIContentSizeCategory const UIContentSizeCategoryMedium = @"UICTContentSizeCategoryM";
UIContentSizeCategory const UIContentSizeCategoryLarge = @"UICTContentSizeCategoryL";
UIContentSizeCategory const UIContentSizeCategoryExtraLarge = @"UICTContentSizeCategoryXL";
UIContentSizeCategory const UIContentSizeCategoryExtraExtraLarge = @"UICTContentSizeCategoryXXL";
UIContentSizeCategory const UIContentSizeCategoryExtraExtraExtraLarge = @"UICTContentSizeCategoryXXXL";
UIContentSizeCategory const UIContentSizeCategoryAccessibilityMedium = @"UICTContentSizeCategoryAccessibilityM";
UIContentSizeCategory const UIContentSizeCategoryAccessibilityLarge = @"UICTContentSizeCategoryAccessibilityL";
UIContentSizeCategory const UIContentSizeCategoryAccessibilityExtraLarge = @"UICTContentSizeCategoryAccessibilityXL";
UIContentSizeCategory const UIContentSizeCategoryAccessibilityExtraExtraLarge = @"UICTContentSizeCategoryAccessibilityXXL";
UIContentSizeCategory const UIContentSizeCategoryAccessibilityExtraExtraExtraLarge = @"UICTContentSizeCategoryAccessibilityXXXL";

// Two members the SDK marks deprecated in the version that introduced them
// on Mac Catalyst, which Swift therefore cannot implement.
@implementation UIApplication (UIApplicationEarliestMembers)

- (void)setStatusBarHidden:(BOOL)hidden animated:(BOOL)animated {
    self.statusBarHidden = hidden;
}

/// The proximity sensor is never turned on here.
- (BOOL)isProximitySensingEnabled {
    return NO;
}

- (void)setProximitySensingEnabled:(BOOL)enabled {
}

@end

NSData *_Nullable UIImagePNGRepresentation(UIImage *image) {
    return [image _compatPNGData];
}

NSData *_Nullable UIImageJPEGRepresentation(UIImage *image, CGFloat compressionQuality) {
    return [image _compatJPEGDataWithCompressionQuality:compressionQuality];
}

// In Objective-C because Swift's @c cannot take the two NSString parameters.
int UIApplicationMain(int argc, char *_Nullable argv[_Nonnull], NSString *_Nullable principalClassName, NSString *_Nullable delegateClassName) {
    @autoreleasepool {
        NSDictionary<NSString *, id> *info = NSBundle.mainBundle.infoDictionary ?: @{};
        NSString *principal = principalClassName ?: info[@"NSPrincipalClass"];
        UIApplication *application = [UIApplication _compatApplicationOfClassNamed:principal];
        [application _compatLaunchWithDelegateClassName:delegateClassName info:info];
    }
    for (;;) {
        @autoreleasepool {
            [NSRunLoop.mainRunLoop runMode:NSDefaultRunLoopMode beforeDate:NSDate.distantFuture];
        }
    }
}

NSString *const UILocalNotificationDefaultSoundName = @"UILocalNotificationDefaultSoundName";
UIApplicationOpenURLOptionsKey const UIApplicationOpenURLOptionsSourceApplicationKey = @"UIApplicationOpenURLOptionsSourceApplicationKey";
UIApplicationOpenURLOptionsKey const UIApplicationOpenURLOptionsAnnotationKey = @"UIApplicationOpenURLOptionsAnnotationKey";
UIApplicationOpenURLOptionsKey const UIApplicationOpenURLOptionsOpenInPlaceKey = @"UIApplicationOpenURLOptionsOpenInPlaceKey";
UIApplicationOpenURLOptionsKey const UIApplicationOpenURLOptionsEventAttributionKey = @"UIApplicationOpenURLOptionsEventAttributionKey";
NSString *const UIUserNotificationTextInputActionButtonTitleKey = @"UIUserNotificationTextInputActionButtonTitleKey";
NSString *const UIUserNotificationActionResponseTypedTextKey = @"UIUserNotificationActionResponseTypedTextKey";

#import <objc/runtime.h>

static const char UILocalNotificationRegionKey;

@implementation UILocalNotification (UILocalNotificationRegion)
- (CLRegion *)region { return objc_getAssociatedObject(self, &UILocalNotificationRegionKey); }
- (void)setRegion:(CLRegion *)region { objc_setAssociatedObject(self, &UILocalNotificationRegionKey, [(id)region copy], OBJC_ASSOCIATION_RETAIN_NONATOMIC); }
@end

NSNotificationName const UISceneSystemProtectionDidChangeNotification = @"UISceneSystemProtectionDidChangeNotification";

NSString *const UIApplicationCategoryDefaultErrorDomain = @"UIApplicationCategoryDefaultErrorDomain";
NSString *const UIApplicationCategoryDefaultRetryAvailabilityDateErrorKey = @"UIApplicationCategoryDefaultRetryAvailabilityDateErrorKey";
NSString *const UIApplicationCategoryDefaultStatusLastProvidedDateErrorKey = @"UIApplicationCategoryDefaultStatusLastProvidedDateErrorKey";

// Observed on Mac Catalyst 27 through the runtime: the status is
// unavailable and no error is given.
@implementation UIApplication (UIApplicationCategoryDefault)
- (UIApplicationCategoryDefaultStatus)defaultStatusForCategory:(UIApplicationCategory)category error:(NSError **)error {
    if (error) *error = nil;
    return UIApplicationCategoryDefaultStatusUnavailable;
}
@end
