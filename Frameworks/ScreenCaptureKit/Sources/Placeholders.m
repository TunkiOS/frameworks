// Placeholder bodies for what ScreenCaptureKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <ScreenCaptureKit/ScreenCaptureKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AVFoundation\"");
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"CoreMedia\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"UniformTypeIdentifiers\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "ScreenCaptureKit: %s is not implemented\n", name);
    abort();
}


@implementation SCClipBufferingOutput
- (nonnull instancetype)initWithDelegate:(nullable id<SCClipBufferingOutputDelegate>)delegate { Stop(__func__); }
- (void)exportClipToURL:(nonnull NSURL *)url duration:(NSTimeInterval)duration completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation SCContentFilter
- (SCStreamType)streamType { Stop(__func__); }
- (SCShareableContentStyle)style { Stop(__func__); }
- (float)pointPixelScale { Stop(__func__); }
- (CGRect)contentRect { Stop(__func__); }
- (BOOL)includeMenuBar { Stop(__func__); }
- (void)setIncludeMenuBar:(BOOL)value { Stop(__func__); }
- (NSArray<SCDisplay *> *)includedDisplays { Stop(__func__); }
- (NSArray<SCRunningApplication *> *)includedApplications { Stop(__func__); }
- (NSArray<SCWindow *> *)includedWindows { Stop(__func__); }
- (nonnull instancetype)initWithDesktopIndependentWindow:(nonnull SCWindow *)window { Stop(__func__); }
- (nonnull instancetype)initWithDisplay:(nonnull SCDisplay *)display excludingWindows:(nonnull NSArray<SCWindow *> *)excluded { Stop(__func__); }
- (nonnull instancetype)initWithDisplay:(nonnull SCDisplay *)display includingWindows:(nonnull NSArray<SCWindow *> *)includedWindows { Stop(__func__); }
- (nonnull instancetype)initWithDisplay:(nonnull SCDisplay *)display includingApplications:(nonnull NSArray<SCRunningApplication *> *)applications exceptingWindows:(nonnull NSArray<SCWindow *> *)exceptingWindows { Stop(__func__); }
- (nonnull instancetype)initWithDisplay:(nonnull SCDisplay *)display excludingApplications:(nonnull NSArray<SCRunningApplication *> *)applications exceptingWindows:(nonnull NSArray<SCWindow *> *)exceptingWindows { Stop(__func__); }
- (BOOL)isMicrophoneEnabled { Stop(__func__); }
@end

@implementation SCContentSharingPicker
+ (SCContentSharingPicker *)sharedPicker { Stop(__func__); }
- (SCContentSharingPickerConfiguration *)defaultConfiguration { Stop(__func__); }
- (void)setDefaultConfiguration:(SCContentSharingPickerConfiguration *)value { Stop(__func__); }
- (NSNumber *)maximumStreamCount { Stop(__func__); }
- (void)setMaximumStreamCount:(NSNumber *)value { Stop(__func__); }
- (BOOL)isActive { Stop(__func__); }
- (void)setActive:(BOOL)value { Stop(__func__); }
- (BOOL)isAvailable { Stop(__func__); }
- (void)addObserver:(nonnull id<SCContentSharingPickerObserver>)observer { Stop(__func__); }
- (void)removeObserver:(nonnull id<SCContentSharingPickerObserver>)observer { Stop(__func__); }
- (void)setConfiguration:(nullable SCContentSharingPickerConfiguration *)pickerConfig forStream:(nonnull SCStream *)stream { Stop(__func__); }
- (void)present { Stop(__func__); }
- (void)presentPickerUsingContentStyle:(SCShareableContentStyle)contentStyle { Stop(__func__); }
- (void)presentPickerForStream:(nonnull SCStream *)stream { Stop(__func__); }
- (void)presentPickerForStream:(nonnull SCStream *)stream usingContentStyle:(SCShareableContentStyle)contentStyle { Stop(__func__); }
@end

@implementation SCContentSharingPickerConfiguration
- (SCContentSharingPickerMode)allowedPickerModes { Stop(__func__); }
- (void)setAllowedPickerModes:(SCContentSharingPickerMode)value { Stop(__func__); }
- (NSArray<NSNumber *> *)excludedWindowIDs { Stop(__func__); }
- (void)setExcludedWindowIDs:(NSArray<NSNumber *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)excludedBundleIDs { Stop(__func__); }
- (void)setExcludedBundleIDs:(NSArray<NSString *> *)value { Stop(__func__); }
- (BOOL)allowsChangingSelectedContent { Stop(__func__); }
- (void)setAllowsChangingSelectedContent:(BOOL)value { Stop(__func__); }
@end

@implementation SCDisplay
- (CGDirectDisplayID)displayID { Stop(__func__); }
- (NSInteger)width { Stop(__func__); }
- (NSInteger)height { Stop(__func__); }
- (CGRect)frame { Stop(__func__); }
@end

@implementation SCRecordingEditor
- (nonnull instancetype)initWithURL:(nonnull NSURL *)url { Stop(__func__); }
- (id<SCRecordingEditorDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<SCRecordingEditorDelegate>)value { Stop(__func__); }
- (void)presentFromWindow:(nonnull NSWindow *)window completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation SCRecordingOutput
- (CMTime)recordedDuration { Stop(__func__); }
- (NSInteger)recordedFileSize { Stop(__func__); }
- (nonnull instancetype)initWithConfiguration:(nonnull SCRecordingOutputConfiguration *)recordingOutputConfiguration delegate:(nonnull id<SCRecordingOutputDelegate>)delegate { Stop(__func__); }
@end

@implementation SCRecordingOutputConfiguration
- (NSURL *)outputURL { Stop(__func__); }
- (void)setOutputURL:(NSURL *)value { Stop(__func__); }
- (AVVideoCodecType)videoCodecType { Stop(__func__); }
- (void)setVideoCodecType:(AVVideoCodecType)value { Stop(__func__); }
- (AVFileType)outputFileType { Stop(__func__); }
- (void)setOutputFileType:(AVFileType)value { Stop(__func__); }
- (NSArray<AVVideoCodecType> *)availableVideoCodecTypes { Stop(__func__); }
- (NSArray<AVFileType> *)availableOutputFileTypes { Stop(__func__); }
- (BOOL)mixesAudioWithMicrophone { Stop(__func__); }
- (void)setMixesAudioWithMicrophone:(BOOL)value { Stop(__func__); }
@end

@implementation SCRunningApplication
- (NSString *)bundleIdentifier { Stop(__func__); }
- (NSString *)applicationName { Stop(__func__); }
- (pid_t)processID { Stop(__func__); }
@end

@implementation SCScreenshotConfiguration
- (NSInteger)width { Stop(__func__); }
- (void)setWidth:(NSInteger)value { Stop(__func__); }
- (NSInteger)height { Stop(__func__); }
- (void)setHeight:(NSInteger)value { Stop(__func__); }
- (BOOL)showsCursor { Stop(__func__); }
- (void)setShowsCursor:(BOOL)value { Stop(__func__); }
- (CGRect)sourceRect { Stop(__func__); }
- (void)setSourceRect:(CGRect)value { Stop(__func__); }
- (CGRect)destinationRect { Stop(__func__); }
- (void)setDestinationRect:(CGRect)value { Stop(__func__); }
- (BOOL)ignoreShadows { Stop(__func__); }
- (void)setIgnoreShadows:(BOOL)value { Stop(__func__); }
- (BOOL)ignoreClipping { Stop(__func__); }
- (void)setIgnoreClipping:(BOOL)value { Stop(__func__); }
- (BOOL)includeChildWindows { Stop(__func__); }
- (void)setIncludeChildWindows:(BOOL)value { Stop(__func__); }
- (SCScreenshotDisplayIntent)displayIntent { Stop(__func__); }
- (void)setDisplayIntent:(SCScreenshotDisplayIntent)value { Stop(__func__); }
- (SCScreenshotDynamicRange)dynamicRange { Stop(__func__); }
- (void)setDynamicRange:(SCScreenshotDynamicRange)value { Stop(__func__); }
- (UTType *)contentType { Stop(__func__); }
- (void)setContentType:(UTType *)value { Stop(__func__); }
- (NSURL *)fileURL { Stop(__func__); }
- (void)setFileURL:(NSURL *)value { Stop(__func__); }
+ (NSArray<UTType *> *)supportedContentTypes { Stop(__func__); }
@end

@implementation SCScreenshotManager
+ (void)captureSampleBufferWithFilter:(nonnull SCContentFilter *)contentFilter configuration:(nonnull SCStreamConfiguration *)config completionHandler:(nullable void (^)(CMSampleBufferRef _Nullable, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)captureImageWithFilter:(nonnull SCContentFilter *)contentFilter configuration:(nonnull SCStreamConfiguration *)config completionHandler:(nullable void (^)(CGImageRef _Nullable, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)captureImageInRect:(CGRect)rect completionHandler:(nullable void (^)(CGImageRef _Nullable, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)captureScreenshotWithFilter:(nonnull SCContentFilter *)contentFilter configuration:(nonnull SCScreenshotConfiguration *)config completionHandler:(nullable void (^)(SCScreenshotOutput * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)captureScreenshotWithRect:(CGRect)rect configuration:(nonnull SCScreenshotConfiguration *)config completionHandler:(nullable void (^)(SCScreenshotOutput * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation SCScreenshotOutput
- (CGImageRef)sdrImage { Stop(__func__); }
- (void)setSdrImage:(CGImageRef)value { Stop(__func__); }
- (CGImageRef)hdrImage { Stop(__func__); }
- (void)setHdrImage:(CGImageRef)value { Stop(__func__); }
- (NSURL *)fileURL { Stop(__func__); }
- (void)setFileURL:(NSURL *)value { Stop(__func__); }
@end

@implementation SCShareableContent
+ (void)getShareableContentWithCompletionHandler:(nonnull void (^)(SCShareableContent * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)getCurrentProcessShareableContentWithCompletionHandler:(nonnull void (^)(SCShareableContent * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)getShareableContentExcludingDesktopWindows:(BOOL)excludeDesktopWindows onScreenWindowsOnly:(BOOL)onScreenWindowsOnly completionHandler:(nonnull void (^)(SCShareableContent * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)getShareableContentExcludingDesktopWindows:(BOOL)excludeDesktopWindows onScreenWindowsOnlyBelowWindow:(nonnull SCWindow *)window completionHandler:(nonnull void (^)(SCShareableContent * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)getShareableContentExcludingDesktopWindows:(BOOL)excludeDesktopWindows onScreenWindowsOnlyAboveWindow:(nonnull SCWindow *)window completionHandler:(nonnull void (^)(SCShareableContent * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (nonnull SCShareableContentInfo *)infoForFilter:(nonnull SCContentFilter *)filter { Stop(__func__); }
- (NSArray<SCWindow *> *)windows { Stop(__func__); }
- (NSArray<SCDisplay *> *)displays { Stop(__func__); }
- (NSArray<SCRunningApplication *> *)applications { Stop(__func__); }
@end

@implementation SCShareableContentInfo
- (SCShareableContentStyle)style { Stop(__func__); }
- (float)pointPixelScale { Stop(__func__); }
- (CGRect)contentRect { Stop(__func__); }
@end

@implementation SCStream
- (CMClockRef)synchronizationClock { Stop(__func__); }
- (BOOL)isCapturing { Stop(__func__); }
- (nonnull instancetype)initWithFilter:(nonnull SCContentFilter *)contentFilter configuration:(nonnull SCStreamConfiguration *)streamConfig delegate:(id<SCStreamDelegate> _Nullable)delegate { Stop(__func__); }
- (BOOL)addStreamOutput:(nonnull id<SCStreamOutput>)output type:(SCStreamOutputType)type sampleHandlerQueue:(dispatch_queue_t _Nullable)sampleHandlerQueue error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)removeStreamOutput:(nonnull id<SCStreamOutput>)output type:(SCStreamOutputType)type error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)updateContentFilter:(nonnull SCContentFilter *)contentFilter completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)updateConfiguration:(nonnull SCStreamConfiguration *)streamConfig completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)startCaptureWithCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)stopCaptureWithCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (BOOL)addRecordingOutput:(nonnull SCRecordingOutput *)recordingOutput error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)removeRecordingOutput:(nonnull SCRecordingOutput *)recordingOutput error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)addClipBufferingOutput:(nonnull SCClipBufferingOutput *)clipBufferingOutput error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)removeClipBufferingOutput:(nonnull SCClipBufferingOutput *)clipBufferingOutput error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation SCStreamConfiguration
- (size_t)width { Stop(__func__); }
- (void)setWidth:(size_t)value { Stop(__func__); }
- (size_t)height { Stop(__func__); }
- (void)setHeight:(size_t)value { Stop(__func__); }
- (CMTime)minimumFrameInterval { Stop(__func__); }
- (void)setMinimumFrameInterval:(CMTime)value { Stop(__func__); }
- (OSType)pixelFormat { Stop(__func__); }
- (void)setPixelFormat:(OSType)value { Stop(__func__); }
- (BOOL)scalesToFit { Stop(__func__); }
- (void)setScalesToFit:(BOOL)value { Stop(__func__); }
- (BOOL)preservesAspectRatio { Stop(__func__); }
- (void)setPreservesAspectRatio:(BOOL)value { Stop(__func__); }
- (NSString *)streamName { Stop(__func__); }
- (void)setStreamName:(NSString *)value { Stop(__func__); }
- (BOOL)showsCursor { Stop(__func__); }
- (void)setShowsCursor:(BOOL)value { Stop(__func__); }
- (BOOL)showMouseClicks { Stop(__func__); }
- (void)setShowMouseClicks:(BOOL)value { Stop(__func__); }
- (CGColorRef)backgroundColor { Stop(__func__); }
- (void)setBackgroundColor:(CGColorRef)value { Stop(__func__); }
- (CGRect)sourceRect { Stop(__func__); }
- (void)setSourceRect:(CGRect)value { Stop(__func__); }
- (CGRect)destinationRect { Stop(__func__); }
- (void)setDestinationRect:(CGRect)value { Stop(__func__); }
- (NSInteger)queueDepth { Stop(__func__); }
- (void)setQueueDepth:(NSInteger)value { Stop(__func__); }
- (CFStringRef)colorMatrix { Stop(__func__); }
- (void)setColorMatrix:(CFStringRef)value { Stop(__func__); }
- (CFStringRef)colorSpaceName { Stop(__func__); }
- (void)setColorSpaceName:(CFStringRef)value { Stop(__func__); }
- (BOOL)capturesAudio { Stop(__func__); }
- (void)setCapturesAudio:(BOOL)value { Stop(__func__); }
- (NSInteger)sampleRate { Stop(__func__); }
- (void)setSampleRate:(NSInteger)value { Stop(__func__); }
- (NSInteger)channelCount { Stop(__func__); }
- (void)setChannelCount:(NSInteger)value { Stop(__func__); }
- (BOOL)excludesCurrentProcessAudio { Stop(__func__); }
- (void)setExcludesCurrentProcessAudio:(BOOL)value { Stop(__func__); }
- (BOOL)ignoreShadowsDisplay { Stop(__func__); }
- (void)setIgnoreShadowsDisplay:(BOOL)value { Stop(__func__); }
- (BOOL)ignoreShadowsSingleWindow { Stop(__func__); }
- (void)setIgnoreShadowsSingleWindow:(BOOL)value { Stop(__func__); }
- (SCCaptureResolutionType)captureResolution { Stop(__func__); }
- (void)setCaptureResolution:(SCCaptureResolutionType)value { Stop(__func__); }
- (BOOL)capturesShadowsOnly { Stop(__func__); }
- (void)setCapturesShadowsOnly:(BOOL)value { Stop(__func__); }
- (BOOL)shouldBeOpaque { Stop(__func__); }
- (void)setShouldBeOpaque:(BOOL)value { Stop(__func__); }
- (BOOL)ignoreGlobalClipDisplay { Stop(__func__); }
- (void)setIgnoreGlobalClipDisplay:(BOOL)value { Stop(__func__); }
- (BOOL)ignoreGlobalClipSingleWindow { Stop(__func__); }
- (void)setIgnoreGlobalClipSingleWindow:(BOOL)value { Stop(__func__); }
- (SCPresenterOverlayAlertSetting)presenterOverlayPrivacyAlertSetting { Stop(__func__); }
- (void)setPresenterOverlayPrivacyAlertSetting:(SCPresenterOverlayAlertSetting)value { Stop(__func__); }
- (BOOL)includeChildWindows { Stop(__func__); }
- (void)setIncludeChildWindows:(BOOL)value { Stop(__func__); }
- (BOOL)captureMicrophone { Stop(__func__); }
- (void)setCaptureMicrophone:(BOOL)value { Stop(__func__); }
- (NSString *)microphoneCaptureDeviceID { Stop(__func__); }
- (void)setMicrophoneCaptureDeviceID:(NSString *)value { Stop(__func__); }
- (SCCaptureDynamicRange)captureDynamicRange { Stop(__func__); }
- (void)setCaptureDynamicRange:(SCCaptureDynamicRange)value { Stop(__func__); }
+ (nonnull instancetype)streamConfigurationWithPreset:(SCStreamConfigurationPreset)preset { Stop(__func__); }
@end

@implementation SCWindow
- (CGWindowID)windowID { Stop(__func__); }
- (CGRect)frame { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (NSInteger)windowLayer { Stop(__func__); }
- (SCRunningApplication *)owningApplication { Stop(__func__); }
- (BOOL)isOnScreen { Stop(__func__); }
- (BOOL)isActive { Stop(__func__); }
@end
