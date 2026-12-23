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

/// A layer that shows what a camera sees. It stays empty here.
API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVCaptureVideoPreviewLayer : CALayer {
@private
    AVCaptureVideoPreviewLayerInternal *_internal;
}
/// One for a session.
+ (nonnull instancetype)layerWithSession:(nonnull AVCaptureSession *)session;
/// Makes one for a session.
- (nonnull instancetype)initWithSession:(nonnull AVCaptureSession *)session;
/// One for a session, connected to nothing.
+ (nonnull instancetype)layerWithSessionWithNoConnection:(nonnull AVCaptureSession *)session API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
/// Makes one for a session, connected to nothing.
- (nonnull instancetype)initWithSessionWithNoConnection:(nonnull AVCaptureSession *)session API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
/// The session.
@property (retain, nonatomic, nullable) AVCaptureSession *session;
/// Sets the session, and connects it to nothing.
- (void)setSessionWithNoConnection:(nonnull AVCaptureSession *)session API_AVAILABLE(ios(8.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
/// What it is connected to. Nil here.
@property (readonly, nonatomic, nullable) AVCaptureConnection *connection API_AVAILABLE(ios(6.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
/// How a picture fits the layer, if they have different shapes.
@property (copy) AVLayerVideoGravity _Nonnull videoGravity;
@property (readonly, getter=isPreviewing, nonatomic) BOOL previewing API_AVAILABLE(ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos);
/// Where a point of the layer is in the camera's picture. Zero without one.
- (CGPoint)captureDevicePointOfInterestForPoint:(CGPoint)pointInLayer API_AVAILABLE(macos(10.15), ios(6.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
/// Where a point of the camera's picture is in the layer. Zero without one.
- (CGPoint)pointForCaptureDevicePointOfInterest:(CGPoint)captureDevicePointOfInterest API_AVAILABLE(macos(10.15), ios(6.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
/// Where a rectangle of the layer is in the camera's picture. Empty without one.
- (CGRect)metadataOutputRectOfInterestForRect:(CGRect)rectInLayerCoordinates API_AVAILABLE(macos(10.15), ios(7.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
/// Where a rectangle of the camera's picture is in the layer. Empty without one.
- (CGRect)rectForMetadataOutputRectOfInterest:(CGRect)rectInMetadataOutputCoordinates API_AVAILABLE(macos(10.15), ios(7.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
/// What was found, with its place in the layer. Nil here.
- (nullable AVMetadataObject *)transformedMetadataObjectForMetadataObject:(nonnull AVMetadataObject *)metadataObject API_AVAILABLE(macos(10.15), ios(6.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
@property (readonly, getter=isOrientationSupported, nonatomic) BOOL orientationSupported API_DEPRECATED("No longer supported.", ios(4.0, 6.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (nonatomic) AVCaptureVideoOrientation orientation API_DEPRECATED("No longer supported.", ios(4.0, 6.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (readonly, getter=isMirroringSupported, nonatomic) BOOL mirroringSupported API_DEPRECATED("No longer supported.", ios(4.0, 6.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (nonatomic) BOOL automaticallyAdjustsMirroring API_DEPRECATED("No longer supported.", ios(4.0, 6.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (getter=isMirrored, nonatomic) BOOL mirrored API_DEPRECATED("No longer supported.", ios(4.0, 6.0)) API_UNAVAILABLE(macos, tvos, visionos);
/// Whether it can start later than its session. Never here.
@property (readonly, getter=isDeferredStartSupported, nonatomic) BOOL deferredStartSupported API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
/// Whether it starts later than its session. Can only be set to NO.
@property (getter=isDeferredStartEnabled, nonatomic) BOOL deferredStartEnabled API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
