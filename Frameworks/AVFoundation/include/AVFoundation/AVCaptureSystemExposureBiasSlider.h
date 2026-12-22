#pragma once
#include <os/availability.h>
#import <AVFoundation/AVCaptureControl.h>
#import <AVFoundation/AVCaptureDevice.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVCaptureSystemExposureBiasSlider : AVCaptureControl
- (nonnull instancetype)initWithDevice:(nonnull AVCaptureDevice *)device;
- (nonnull instancetype)initWithDevice:(nonnull AVCaptureDevice *)device action:(nonnull void (^)(float))action;
@end

#ifdef __cplusplus
}
#endif
