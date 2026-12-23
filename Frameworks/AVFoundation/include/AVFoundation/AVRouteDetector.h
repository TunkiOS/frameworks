#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>

@class AVRouteDetectorInternal;
@class AVRouteDetector;

#ifdef __cplusplus
extern "C" {
#endif

/// Sent when it changes whether there are other devices.
extern const NSNotificationName _Nonnull AVRouteDetectorMultipleRoutesDetectedDidChangeNotification API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);

/// Looks for other devices that could play. Finds none here.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVRouteDetector : NSObject {
@private
    AVRouteDetectorInternal *_routeDetectorInternal;
}
/// Whether it looks.
@property (getter=isRouteDetectionEnabled) BOOL routeDetectionEnabled;
/// Whether there is more than one device. Never here.
@property (readonly) BOOL multipleRoutesDetected;
/// Whether it also looks for devices of other makers.
@property (nonatomic) BOOL detectsCustomRoutes API_DEPRECATED("No longer supported.", ios(16.0, 27.0), visionos(1.0, 27.0)) API_UNAVAILABLE(macos, tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
