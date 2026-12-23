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

/// Where media of a session goes.
API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVCaptureOutput : NSObject {
@private
    AVCaptureOutputInternal *_outputInternal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// What it is connected to. Empty here.
@property (readonly, nonatomic, nonnull) NSArray<AVCaptureConnection *> *connections API_UNAVAILABLE(visionos);
/// The connection for a type of media. Nil here.
- (nullable AVCaptureConnection *)connectionWithMediaType:(nonnull AVMediaType)mediaType API_AVAILABLE(ios(5.0), macCatalyst(14.0), tvos(17.0), visionos(1.0));
/// What was found, with its place in this output. Nil here.
- (nullable AVMetadataObject *)transformedMetadataObjectForMetadataObject:(nonnull AVMetadataObject *)metadataObject connection:(nonnull AVCaptureConnection *)connection API_AVAILABLE(macos(10.15), ios(6.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
/// Where a rectangle of this output is in the camera's picture. Empty here.
- (CGRect)metadataOutputRectOfInterestForRect:(CGRect)rectInOutputCoordinates API_AVAILABLE(macos(10.15), ios(7.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
/// Where a rectangle of the camera's picture is in this output. Empty here.
- (CGRect)rectForMetadataOutputRectOfInterest:(CGRect)rectInMetadataOutputCoordinates API_AVAILABLE(macos(10.15), ios(7.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
/// Whether it can start later than its session. Never here.
@property (readonly, getter=isDeferredStartSupported, nonatomic) BOOL deferredStartSupported API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
/// Whether it starts later than its session. Can only be set to NO.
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
