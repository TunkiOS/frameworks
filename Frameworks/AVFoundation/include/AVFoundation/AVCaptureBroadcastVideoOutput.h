#pragma once
#include <os/availability.h>
#import <AVFoundation/AVCaptureOutputBase.h>
#import <AVFoundation/AVCaptureTimecodeGenerator.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <AVFoundation/AVCaptureAncillaryDataEncoder.h>

@protocol AVCaptureBroadcastVideoOutputDelegate;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVCaptureBroadcastVideoOutputDroppedFrameReplacementPolicy : NSInteger;
typedef enum AVCaptureBroadcastVideoOutputDroppedFrameReplacementPolicy AVCaptureBroadcastVideoOutputDroppedFrameReplacementPolicy;

enum __attribute__((swift_name("AVCaptureBroadcastVideoOutput.DroppedFrameReplacementPolicy"))) API_AVAILABLE(macos(27.0), ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(visionos, watchos) AVCaptureBroadcastVideoOutputDroppedFrameReplacementPolicy : NSInteger {
    AVCaptureBroadcastVideoOutputDroppedFrameReplacementPolicyRepeatPreviousFrame = 0,
    AVCaptureBroadcastVideoOutputDroppedFrameReplacementPolicyBlackFrame = 1
};

API_AVAILABLE(macos(27.0), ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVCaptureBroadcastVideoOutput : AVCaptureOutput
/// Not for use: it needs more to start with.
- (nonnull instancetype)init;
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new;
/// Who is asked and told. Not kept alive.
@property (readonly, nonatomic, nullable) id<AVCaptureBroadcastVideoOutputDelegate> delegate;
/// The queue the delegate is called on.
@property (readonly, nonatomic, nullable) dispatch_queue_t delegateCallbackQueue;
/// Sets who is asked and told, and the queue for it.
- (void)setDelegate:(nullable id<AVCaptureBroadcastVideoOutputDelegate>)delegate queue:(nullable dispatch_queue_t)delegateCallbackQueue;
@property (readonly, nonatomic, nullable) NSDictionary<NSString *,id> *videoSettings;
@property (nonatomic) NSInteger maxBufferedFrameCount;
@property (readonly, nonatomic, class) NSInteger maxSupportedBufferedFrameCount;
- (void)resetFrameBuffer;
@property (readonly, nonatomic) AVCaptureAncillaryDataEncoder * _Nonnull ancillaryDataEncoder;
@property (nonatomic) AVCaptureBroadcastVideoOutputDroppedFrameReplacementPolicy droppedFrameReplacementPolicy;
@end

API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos, visionos)
@protocol AVCaptureBroadcastVideoOutputDelegate <NSObject>
@optional
- (void)broadcastVideoOutput:(nonnull AVCaptureBroadcastVideoOutput *)output didDropVideoFrameWithPresentationTimeStamp:(CMTime)presentationTimeStamp fromConnection:(nonnull AVCaptureConnection *)connection;
@end

#ifdef __cplusplus
}
#endif
