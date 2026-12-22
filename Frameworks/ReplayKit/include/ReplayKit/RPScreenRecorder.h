#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>
#import <ReplayKit/RPBroadcastExtension.h>
#import <ReplayKit/RPPreviewViewController.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) RPCameraPosition : NSInteger;
typedef enum RPCameraPosition RPCameraPosition API_DEPRECATED("No longer supported.", ios(11.0, 27.0), macos(11.0, 27.0)) API_UNAVAILABLE(tvos);

enum RPCameraPosition : NSInteger {
    RPCameraPositionFront = 1,
    RPCameraPositionBack
};
@protocol RPScreenRecorderDelegate;
@class RPBroadcastActivityViewController;

API_DEPRECATED("No longer supported.", ios(9.0, 27.0), tvos(10.0, 27.0), macos(11.0, 27.0))
@interface RPScreenRecorder : NSObject
+ (nonnull RPScreenRecorder *)sharedRecorder API_DEPRECATED("No longer supported.", ios(9.0, 27.0), tvos(10.0, 27.0), macos(11.0, 27.0));
- (nonnull instancetype)init API_UNAVAILABLE(ios, tvos, macCatalyst, macos);
- (void)startRecordingWithMicrophoneEnabled:(BOOL)microphoneEnabled handler:(nullable void (^)(NSError * _Nullable))handler API_DEPRECATED("No longer supported.", ios(9.0, 10.0)) API_UNAVAILABLE(macos);
- (void)startRecordingWithHandler:(nullable void (^)(NSError * _Nullable))handler API_DEPRECATED("No longer supported.", ios(10.0, 27.0), tvos(10.0, 27.0), macos(11.0, 27.0));
- (void)stopRecordingWithHandler:(nullable void (^)(RPPreviewViewController * _Nullable __strong, NSError * _Nullable))handler API_DEPRECATED("No longer supported.", ios(9.0, 27.0), tvos(10.0, 27.0), macos(11.0, 27.0));
- (void)stopRecordingWithOutputURL:(nonnull NSURL *)url completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("stopRecording(withOutput:completionHandler:)"))) API_DEPRECATED("No longer supported.", ios(14.0, 27.0), tvos(14.0, 27.0), macCatalyst(14.0, 27.0), macos(11.0, 27.0));
- (void)discardRecordingWithHandler:(nonnull void (^)(void))handler API_DEPRECATED("No longer supported.", ios(9.0, 27.0), tvos(10.0, 27.0), macos(11.0, 27.0));
- (void)startCaptureWithHandler:(nullable void (^)(CMSampleBufferRef _Nonnull, RPSampleBufferType, NSError * _Nullable))captureHandler completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(11.0, 27.0), tvos(11.0, 27.0), macos(11.0, 27.0));
- (void)stopCaptureWithHandler:(nullable void (^)(NSError * _Nullable))handler API_DEPRECATED("No longer supported.", ios(11.0, 27.0), tvos(11.0, 27.0), macos(11.0, 27.0));
- (void)startClipBufferingWithCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(15.0, 27.0), macos(12.0, 27.0), tvos(15.2, 27.0));
- (void)stopClipBufferingWithCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(15.0, 27.0), macos(12.0, 27.0), tvos(15.2, 27.0));
- (void)exportClipToURL:(nonnull NSURL *)url duration:(NSTimeInterval)duration completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(15.0, 27.0), macos(12.0, 27.0), tvos(15.2, 27.0));
@property (nonatomic, weak, nullable) id<RPScreenRecorderDelegate> delegate API_DEPRECATED("No longer supported.", ios(9.0, 27.0), macos(11.0, 27.0), tvos(10.0, 27.0));
@property (readonly, getter=isAvailable, nonatomic) BOOL available API_DEPRECATED("No longer supported.", ios(9.0, 27.0), macos(11.0, 27.0), tvos(10.0, 27.0));
@property (readonly, getter=isRecording, nonatomic) BOOL recording API_DEPRECATED("No longer supported.", ios(9.0, 27.0), macos(11.0, 27.0), tvos(10.0, 27.0));
@property (getter=isMicrophoneEnabled, nonatomic) BOOL microphoneEnabled API_DEPRECATED("No longer supported.", ios(9.0, 27.0), macos(11.0, 27.0)) API_UNAVAILABLE(tvos);
@property (getter=isCameraEnabled, nonatomic) BOOL cameraEnabled API_DEPRECATED("No longer supported.", ios(10.0, 27.0), macos(11.0, 27.0)) API_UNAVAILABLE(tvos);
@property (nonatomic) RPCameraPosition cameraPosition API_DEPRECATED("No longer supported.", ios(11.0, 27.0), macos(11.0, 27.0)) API_UNAVAILABLE(tvos);
@property (readonly, nonatomic, nullable) NSView *cameraPreviewView API_DEPRECATED("No longer supported.", macos(11.0, 27.0)) API_UNAVAILABLE(tvos);
@end

API_DEPRECATED("No longer supported.", ios(9.0, 27.0), macos(11.0, 27.0), tvos(10.0, 27.0))
@protocol RPScreenRecorderDelegate <NSObject>
@optional
- (void)screenRecorder:(nonnull RPScreenRecorder *)screenRecorder didStopRecordingWithError:(nonnull NSError *)error previewViewController:(nullable RPPreviewViewController *)previewViewController API_DEPRECATED("No longer supported.", ios(9.0, 10.0), tvos(10.0, 10.0)) API_UNAVAILABLE(macos);
- (void)screenRecorder:(nonnull RPScreenRecorder *)screenRecorder didStopRecordingWithPreviewViewController:(nullable RPPreviewViewController *)previewViewController error:(nullable NSError *)error API_DEPRECATED("No longer supported.", ios(11.0, 27.0), tvos(11.0, 27.0), macos(11.0, 27.0));
- (void)screenRecorderDidChangeAvailability:(nonnull RPScreenRecorder *)screenRecorder API_DEPRECATED("No longer supported.", ios(9.0, 27.0), tvos(10.0, 27.0), macos(11.0, 27.0));
@end

#ifdef __cplusplus
}
#endif
