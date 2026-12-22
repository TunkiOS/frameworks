// Placeholder bodies for what ReplayKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <ReplayKit/ReplayKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AVFoundation\"");
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "ReplayKit: %s is not implemented\n", name);
    abort();
}


@implementation RPBroadcastActivityController
+ (void)showBroadcastPickerAtPoint:(CGPoint)point fromWindow:(NSWindow * _Nullable)window preferredExtensionIdentifier:(NSString * _Nullable)preferredExtension completionHandler:(nonnull void (^)(RPBroadcastActivityController * _Nullable __strong, NSError * _Nullable))handler { Stop(__func__); }
- (id<RPBroadcastActivityControllerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<RPBroadcastActivityControllerDelegate>)value { Stop(__func__); }
@end

@implementation RPBroadcastController
- (BOOL)isBroadcasting { Stop(__func__); }
- (BOOL)isPaused { Stop(__func__); }
- (NSURL *)broadcastURL { Stop(__func__); }
- (NSDictionary<NSString *,NSObject<NSCoding> *> *)serviceInfo { Stop(__func__); }
- (id<RPBroadcastControllerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<RPBroadcastControllerDelegate>)value { Stop(__func__); }
- (void)startBroadcastWithHandler:(nonnull void (^)(NSError * _Nullable))handler { Stop(__func__); }
- (void)pauseBroadcast { Stop(__func__); }
- (void)resumeBroadcast { Stop(__func__); }
- (void)finishBroadcastWithHandler:(nonnull void (^)(NSError * _Nullable))handler { Stop(__func__); }
@end

@implementation RPBroadcastHandler
- (void)updateServiceInfo:(nonnull NSDictionary<NSString *,NSObject<NSCoding> *> *)serviceInfo { Stop(__func__); }
- (void)updateBroadcastURL:(nonnull NSURL *)broadcastURL { Stop(__func__); }
- (void)beginRequestWithExtensionContext:(nonnull NSExtensionContext *)context { Stop(__func__); }
@end

@implementation RPBroadcastSampleHandler
- (void)broadcastStartedWithSetupInfo:(nullable NSDictionary<NSString *,NSObject *> *)setupInfo { Stop(__func__); }
- (void)broadcastPaused { Stop(__func__); }
- (void)broadcastResumed { Stop(__func__); }
- (void)broadcastFinished { Stop(__func__); }
- (void)broadcastAnnotatedWithApplicationInfo:(nonnull NSDictionary *)applicationInfo { Stop(__func__); }
- (void)processSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer withType:(RPSampleBufferType)sampleBufferType { Stop(__func__); }
- (void)finishBroadcastWithError:(nonnull NSError *)error { Stop(__func__); }
@end

@implementation RPPreviewViewController
- (id<RPPreviewViewControllerDelegate>)previewControllerDelegate { Stop(__func__); }
- (void)setPreviewControllerDelegate:(id<RPPreviewViewControllerDelegate>)value { Stop(__func__); }
@end

@implementation RPScreenRecorder
+ (nonnull RPScreenRecorder *)sharedRecorder { Stop(__func__); }
- (void)startRecordingWithHandler:(nullable void (^)(NSError * _Nullable))handler { Stop(__func__); }
- (void)stopRecordingWithHandler:(nullable void (^)(RPPreviewViewController * _Nullable __strong, NSError * _Nullable))handler { Stop(__func__); }
- (void)stopRecordingWithOutputURL:(nonnull NSURL *)url completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)discardRecordingWithHandler:(nonnull void (^)(void))handler { Stop(__func__); }
- (void)startCaptureWithHandler:(nullable void (^)(CMSampleBufferRef _Nonnull, RPSampleBufferType, NSError * _Nullable))captureHandler completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)stopCaptureWithHandler:(nullable void (^)(NSError * _Nullable))handler { Stop(__func__); }
- (void)startClipBufferingWithCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)stopClipBufferingWithCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)exportClipToURL:(nonnull NSURL *)url duration:(NSTimeInterval)duration completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (id<RPScreenRecorderDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<RPScreenRecorderDelegate>)value { Stop(__func__); }
- (BOOL)isAvailable { Stop(__func__); }
- (BOOL)isRecording { Stop(__func__); }
- (BOOL)isMicrophoneEnabled { Stop(__func__); }
- (void)setMicrophoneEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isCameraEnabled { Stop(__func__); }
- (void)setCameraEnabled:(BOOL)value { Stop(__func__); }
- (RPCameraPosition)cameraPosition { Stop(__func__); }
- (void)setCameraPosition:(RPCameraPosition)value { Stop(__func__); }
- (NSView *)cameraPreviewView { Stop(__func__); }
@end

@implementation NSExtensionContext (ReplayKitPlaceholders)
- (void)loadBroadcastingApplicationInfoWithCompletion:(nonnull void (^)(NSString * _Nonnull __strong, NSString * _Nonnull __strong, NSImage * _Nullable))handler { Stop(__func__); }
- (void)completeRequestWithBroadcastURL:(nonnull NSURL *)broadcastURL setupInfo:(nullable NSDictionary<NSString *,NSObject<NSCoding> *> *)setupInfo { Stop(__func__); }
@end
