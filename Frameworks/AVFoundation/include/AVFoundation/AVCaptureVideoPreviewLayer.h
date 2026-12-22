#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <QuartzCore/QuartzCore.h>
#import <AVFoundation/AVCaptureSession.h>
#import <AVFoundation/AVAnimation.h>

@class AVMetadataObject;
@class AVCaptureVideoPreviewLayerInternal;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVCaptureVideoPreviewLayer : CALayer {
@private
    AVCaptureVideoPreviewLayerInternal *_internal;
}
+ (nonnull instancetype)layerWithSession:(nonnull AVCaptureSession *)session;
- (nonnull instancetype)initWithSession:(nonnull AVCaptureSession *)session;
+ (nonnull instancetype)layerWithSessionWithNoConnection:(nonnull AVCaptureSession *)session API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
- (nonnull instancetype)initWithSessionWithNoConnection:(nonnull AVCaptureSession *)session API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
@property (retain, nonatomic, nullable) AVCaptureSession *session;
- (void)setSessionWithNoConnection:(nonnull AVCaptureSession *)session API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
@property (readonly, nonatomic, nullable) AVCaptureConnection *connection API_AVAILABLE(ios(6.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
@property (copy) AVLayerVideoGravity _Nonnull videoGravity;
@property (readonly, getter=isPreviewing, nonatomic) BOOL previewing API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
- (CGPoint)captureDevicePointOfInterestForPoint:(CGPoint)pointInLayer API_AVAILABLE(macos(10.15), ios(6.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
- (CGPoint)pointForCaptureDevicePointOfInterest:(CGPoint)captureDevicePointOfInterest API_AVAILABLE(macos(10.15), ios(6.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
- (CGRect)metadataOutputRectOfInterestForRect:(CGRect)rectInLayerCoordinates API_AVAILABLE(macos(10.15), ios(7.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
- (CGRect)rectForMetadataOutputRectOfInterest:(CGRect)rectInMetadataOutputCoordinates API_AVAILABLE(macos(10.15), ios(7.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
- (nullable AVMetadataObject *)transformedMetadataObjectForMetadataObject:(nonnull AVMetadataObject *)metadataObject API_AVAILABLE(macos(10.15), ios(6.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
@property (readonly, getter=isOrientationSupported, nonatomic) BOOL orientationSupported API_DEPRECATED("No longer supported.", ios(4.0, 6.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (nonatomic) AVCaptureVideoOrientation orientation API_DEPRECATED("No longer supported.", ios(4.0, 6.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (readonly, getter=isMirroringSupported, nonatomic) BOOL mirroringSupported API_DEPRECATED("No longer supported.", ios(4.0, 6.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (nonatomic) BOOL automaticallyAdjustsMirroring API_DEPRECATED("No longer supported.", ios(4.0, 6.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (getter=isMirrored, nonatomic) BOOL mirrored API_DEPRECATED("No longer supported.", ios(4.0, 6.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (readonly, getter=isDeferredStartSupported, nonatomic) BOOL deferredStartSupported API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@property (getter=isDeferredStartEnabled, nonatomic) BOOL deferredStartEnabled API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
