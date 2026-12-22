#pragma once
#include <os/availability.h>
#import <AVFoundation/AVCaptureOutputBase.h>
#import <AVFoundation/AVMetadataObject.h>

@class AVCaptureMetadataOutputInternal;
@protocol AVCaptureMetadataOutputObjectsDelegate;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(13.0), ios(6.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVCaptureMetadataOutput : AVCaptureOutput {
@private
    AVCaptureMetadataOutputInternal *_internal;
}
- (nonnull instancetype)init;
+ (nonnull instancetype)new;
- (void)setMetadataObjectsDelegate:(nullable id<AVCaptureMetadataOutputObjectsDelegate>)objectsDelegate queue:(nullable dispatch_queue_t)objectsCallbackQueue;
@property (readonly, nonatomic, nullable) id<AVCaptureMetadataOutputObjectsDelegate> metadataObjectsDelegate;
@property (readonly, nonatomic, nullable) dispatch_queue_t metadataObjectsCallbackQueue;
@property (readonly, nonatomic) NSArray<AVMetadataObjectType> * _Nonnull availableMetadataObjectTypes;
@property (copy, nonatomic, null_resettable) NSArray<AVMetadataObjectType> *metadataObjectTypes;
@property (nonatomic) CGRect rectOfInterest API_AVAILABLE(ios(7.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
@property (readonly, nonatomic) NSArray<AVMetadataObjectType> *requiredMetadataObjectTypesForCinematicVideoCapture API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@end

API_AVAILABLE(ios(6.0), macCatalyst(14.0), macos(13.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@protocol AVCaptureMetadataOutputObjectsDelegate <NSObject>
@optional
- (void)captureOutput:(nonnull AVCaptureOutput *)output didOutputMetadataObjects:(nonnull NSArray<__kindof AVMetadataObject *> *)metadataObjects fromConnection:(nonnull AVCaptureConnection *)connection;
@end

#ifdef __cplusplus
}
#endif
