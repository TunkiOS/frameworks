#pragma once
#include <os/availability.h>
#import <AVFoundation/AVCaptureOutputBase.h>
#import <AVFoundation/AVMetadataObject.h>

@class AVCaptureMetadataOutputInternal;
@protocol AVCaptureMetadataOutputObjectsDelegate;

#ifdef __cplusplus
extern "C" {
#endif

/// An output of a session, for this: metadata output. Nothing comes to it here.
API_AVAILABLE(macos(13.0), ios(6.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVCaptureMetadataOutput : AVCaptureOutput {
@private
    AVCaptureMetadataOutputInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init;
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new;
/// Sets who is told what was found, and the queue for it.
- (void)setMetadataObjectsDelegate:(nullable id<AVCaptureMetadataOutputObjectsDelegate>)objectsDelegate queue:(nullable dispatch_queue_t)objectsCallbackQueue;
/// Who is told what was found. Not kept alive.
@property (readonly, nonatomic, nullable) id<AVCaptureMetadataOutputObjectsDelegate> metadataObjectsDelegate;
/// The queue for that.
@property (readonly, nonatomic, nullable) dispatch_queue_t metadataObjectsCallbackQueue;
/// What can be looked for. Nothing without a camera.
@property (readonly, nonatomic) NSArray<AVMetadataObjectType> * _Nonnull availableMetadataObjectTypes;
/// What is looked for. One that isn't available throws.
@property (copy, nonatomic, null_resettable) NSArray<AVMetadataObjectType> *metadataObjectTypes;
/// The part of the picture that is looked at, from 0 to 1.
@property (nonatomic) CGRect rectOfInterest API_AVAILABLE(ios(7.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
/// What has to be looked for to keep the focus. Nothing here.
@property (readonly, nonatomic, nonnull) NSArray<AVMetadataObjectType> *requiredMetadataObjectTypesForCinematicVideoCapture API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@end

/// Is told what was found in pictures.
API_AVAILABLE(ios(6.0), macCatalyst(14.0), macos(13.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@protocol AVCaptureMetadataOutputObjectsDelegate <NSObject>
@optional
/// Something was found.
- (void)captureOutput:(nonnull AVCaptureOutput *)output didOutputMetadataObjects:(nonnull NSArray<__kindof AVMetadataObject *> *)metadataObjects fromConnection:(nonnull AVCaptureConnection *)connection;
@end

#ifdef __cplusplus
}
#endif
