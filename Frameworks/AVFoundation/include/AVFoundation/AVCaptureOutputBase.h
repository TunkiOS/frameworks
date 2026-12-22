#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVMediaFormat.h>
#import <Foundation/Foundation.h>
#import <AVFoundation/AVCaptureSession.h>

@class AVMetadataObject;
@class AVCaptureOutputInternal;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVCaptureOutput : NSObject {
@private
    AVCaptureOutputInternal *_outputInternal;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) NSArray<AVCaptureConnection *> *connections API_UNAVAILABLE(visionos);
- (nullable AVCaptureConnection *)connectionWithMediaType:(nonnull AVMediaType)mediaType API_AVAILABLE(ios(5.0), macCatalyst(14.0), tvos(17.0), visionos(1.0));
- (nullable AVMetadataObject *)transformedMetadataObjectForMetadataObject:(nonnull AVMetadataObject *)metadataObject connection:(nonnull AVCaptureConnection *)connection API_AVAILABLE(macos(10.15), ios(6.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
- (CGRect)metadataOutputRectOfInterestForRect:(CGRect)rectInOutputCoordinates API_AVAILABLE(macos(10.15), ios(7.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
- (CGRect)rectForMetadataOutputRectOfInterest:(CGRect)rectInMetadataOutputCoordinates API_AVAILABLE(macos(10.15), ios(7.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
@property (readonly, getter=isDeferredStartSupported, nonatomic) BOOL deferredStartSupported API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@property (getter=isDeferredStartEnabled, nonatomic) BOOL deferredStartEnabled API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@end

enum __attribute__((enum_extensibility(open))) AVCaptureOutputDataDroppedReason : NSInteger;
typedef enum AVCaptureOutputDataDroppedReason AVCaptureOutputDataDroppedReason;

enum API_AVAILABLE(macos(10.15), ios(11.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos) AVCaptureOutputDataDroppedReason : NSInteger {
    AVCaptureOutputDataDroppedReasonNone = 0,
    AVCaptureOutputDataDroppedReasonLateData = 1,
    AVCaptureOutputDataDroppedReasonOutOfBuffers = 2,
    AVCaptureOutputDataDroppedReasonDiscontinuity = 3
};

#ifdef __cplusplus
}
#endif
