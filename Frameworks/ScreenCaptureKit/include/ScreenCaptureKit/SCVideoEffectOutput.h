#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class AVCaptureDevice;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macos, macCatalyst, visionos, tvos)
@interface SCVideoEffectOutput : NSObject
- (nonnull instancetype)initWithCameraDevice:(nonnull AVCaptureDevice *)device;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (nonatomic, strong) AVCaptureDevice * _Nonnull cameraDevice;
@end

#ifdef __cplusplus
}
#endif
