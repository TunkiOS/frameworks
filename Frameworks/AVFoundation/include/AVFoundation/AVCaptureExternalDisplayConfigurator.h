#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <QuartzCore/QuartzCore.h>
#import <AVFoundation/AVCaptureDevice.h>
#import <CoreMedia/CMFormatDescription.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVCaptureExternalDisplayConfiguration : NSObject
@property (assign, nonatomic) BOOL shouldMatchFrameRate;
@property (assign, nonatomic) BOOL bypassColorSpaceConversion;
@property (assign, nonatomic) CMVideoDimensions preferredResolution;
@end

API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVCaptureExternalDisplayConfigurator : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(nonnull AVCaptureDevice *)device previewLayer:(nonnull CALayer *)previewLayer configuration:(nonnull AVCaptureExternalDisplayConfiguration *)configuration;
@property (readonly, nonatomic, weak, nullable) AVCaptureDevice *device;
@property (readonly, nonatomic, weak, nullable) CALayer *previewLayer;
@property (readonly, getter=isActive, nonatomic) BOOL active;
- (void)stop;
@property (readonly, nonatomic) double activeExternalDisplayFrameRate;
@property (readonly, getter=isMatchingFrameRateSupported, class) BOOL shouldMatchFrameRateSupported;
@property (readonly, getter=isBypassingColorSpaceConversionSupported, class) BOOL supportsBypassingColorSpaceConversion;
@property (readonly, getter=isPreferredResolutionSupported, class) BOOL supportsPreferredResolution;
@end

#ifdef __cplusplus
}
#endif
