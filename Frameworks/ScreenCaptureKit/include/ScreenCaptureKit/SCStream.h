#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>
#import <ScreenCaptureKit/SCShareableContent.h>
#import <CoreMedia/CMSampleBuffer.h>
#import <CoreMedia/CMSync.h>
#import <ScreenCaptureKit/SCRecordingOutput.h>
#import <ScreenCaptureKit/SCClipBufferingOutput.h>
#import <ScreenCaptureKit/SCVideoEffectOutput.h>

@class SCVideoEffectOutput;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SCStreamOutputType : NSInteger;
typedef enum SCStreamOutputType SCStreamOutputType;

enum API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0)) SCStreamOutputType : NSInteger {
    SCStreamOutputTypeScreen,
    SCStreamOutputTypeAudio API_AVAILABLE(macos(13.0), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0)),
    SCStreamOutputTypeMicrophone API_AVAILABLE(macos(15.0), macCatalyst(18.2), ios(27.0), visionos(27.0)) API_UNAVAILABLE(tvos)
};
enum __attribute__((enum_extensibility(open))) SCFrameStatus : NSInteger;
typedef enum SCFrameStatus SCFrameStatus;

enum API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0)) SCFrameStatus : NSInteger {
    SCFrameStatusComplete,
    SCFrameStatusIdle,
    SCFrameStatusBlank,
    SCFrameStatusSuspended,
    SCFrameStatusStarted,
    SCFrameStatusStopped
};
enum __attribute__((enum_extensibility(open))) SCPresenterOverlayAlertSetting : NSInteger;
typedef enum SCPresenterOverlayAlertSetting SCPresenterOverlayAlertSetting;

enum API_AVAILABLE(macos(14.0), macCatalyst(18.2)) API_UNAVAILABLE(ios, visionos, tvos) SCPresenterOverlayAlertSetting : NSInteger {
    SCPresenterOverlayAlertSettingSystem,
    SCPresenterOverlayAlertSettingNever,
    SCPresenterOverlayAlertSettingAlways
};
enum __attribute__((enum_extensibility(open))) SCStreamType : NSInteger;
typedef enum SCStreamType SCStreamType;

enum API_DEPRECATED("No longer supported.", macos(14.0, 15.0), macCatalyst(18.2, 18.2)) API_UNAVAILABLE(ios, visionos, tvos) SCStreamType : NSInteger {
    SCStreamTypeWindow,
    SCStreamTypeDisplay
};
enum __attribute__((enum_extensibility(open))) SCCaptureResolutionType : NSInteger;
typedef enum SCCaptureResolutionType SCCaptureResolutionType;

enum API_AVAILABLE(macos(12.3), macCatalyst(18.2)) API_UNAVAILABLE(ios, visionos, tvos) SCCaptureResolutionType : NSInteger {
    SCCaptureResolutionAutomatic,
    SCCaptureResolutionBest,
    SCCaptureResolutionNominal
};
enum __attribute__((enum_extensibility(open))) SCCaptureDynamicRange : NSInteger;
typedef enum SCCaptureDynamicRange SCCaptureDynamicRange;

enum API_AVAILABLE(macos(15.0), macCatalyst(18.2), ios(27.0)) API_UNAVAILABLE(visionos, tvos) SCCaptureDynamicRange : NSInteger {
    SCCaptureDynamicRangeSDR,
    SCCaptureDynamicRangeHDRLocalDisplay API_AVAILABLE(macos(15.0), macCatalyst(18.2)) API_UNAVAILABLE(ios, visionos, tvos),
    SCCaptureDynamicRangeHDRCanonicalDisplay
};

API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0))
@interface SCContentFilter : NSObject
@property (readonly, nonatomic) SCStreamType streamType API_DEPRECATED("No longer supported.", macCatalyst(18.2, 18.2), macos(14.0, 14.2)) API_UNAVAILABLE(ios, tvos, visionos);
@property (readonly, nonatomic) SCShareableContentStyle style API_AVAILABLE(ios(27.0), macCatalyst(18.2), macos(14.0), tvos(27.0), visionos(27.0));
@property (readonly, nonatomic) float pointPixelScale API_AVAILABLE(ios(27.0), macCatalyst(18.2), macos(14.0), tvos(27.0), visionos(27.0));
@property (readonly, nonatomic) CGRect contentRect API_AVAILABLE(ios(27.0), macCatalyst(18.2), macos(14.0), tvos(27.0), visionos(27.0));
@property (assign, nonatomic) BOOL includeMenuBar API_AVAILABLE(macCatalyst(18.2), macos(14.2)) API_UNAVAILABLE(ios, tvos, visionos);
@property (readonly, nonatomic, nonnull) NSArray<SCDisplay *> *includedDisplays API_AVAILABLE(macCatalyst(18.2), macos(15.2)) API_UNAVAILABLE(ios, tvos, visionos);
@property (readonly, nonatomic, nonnull) NSArray<SCRunningApplication *> *includedApplications API_AVAILABLE(macCatalyst(18.2), macos(15.2)) API_UNAVAILABLE(ios, tvos, visionos);
@property (readonly, nonatomic, nonnull) NSArray<SCWindow *> *includedWindows API_AVAILABLE(macCatalyst(18.2), macos(15.2)) API_UNAVAILABLE(ios, tvos, visionos);
- (nonnull instancetype)initWithDesktopIndependentWindow:(nonnull SCWindow *)window API_AVAILABLE(macos(12.3), macCatalyst(18.2)) API_UNAVAILABLE(ios, visionos, tvos);
- (nonnull instancetype)initWithDisplay:(nonnull SCDisplay *)display excludingWindows:(nonnull NSArray<SCWindow *> *)excluded API_AVAILABLE(macos(12.3), macCatalyst(18.2)) API_UNAVAILABLE(ios, visionos, tvos);
- (nonnull instancetype)initWithDisplay:(nonnull SCDisplay *)display includingWindows:(nonnull NSArray<SCWindow *> *)includedWindows API_AVAILABLE(macos(12.3), macCatalyst(18.2)) API_UNAVAILABLE(ios, visionos, tvos);
- (nonnull instancetype)initWithDisplay:(nonnull SCDisplay *)display includingApplications:(nonnull NSArray<SCRunningApplication *> *)applications exceptingWindows:(nonnull NSArray<SCWindow *> *)exceptingWindows API_AVAILABLE(macos(12.3), macCatalyst(18.2)) API_UNAVAILABLE(ios, visionos, tvos);
- (nonnull instancetype)initWithDisplay:(nonnull SCDisplay *)display excludingApplications:(nonnull NSArray<SCRunningApplication *> *)applications exceptingWindows:(nonnull NSArray<SCWindow *> *)exceptingWindows API_AVAILABLE(macos(12.3), macCatalyst(18.2)) API_UNAVAILABLE(ios, visionos, tvos);
@property (readonly, getter=isMicrophoneEnabled, nonatomic) BOOL microphoneEnabled API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), visionos(27.0)) API_UNAVAILABLE(tvos);
@property (readonly, getter=isCameraEnabled, nonatomic) BOOL cameraEnabled API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, visionos);
@end

@class SCStreamConfiguration;
enum __attribute__((enum_extensibility(open))) SCStreamConfigurationPreset : NSInteger;
typedef enum SCStreamConfigurationPreset SCStreamConfigurationPreset;

enum __attribute__((swift_name("SCStreamConfiguration.Preset"))) API_AVAILABLE(macos(15.0), macCatalyst(18.2), ios(27.0)) API_UNAVAILABLE(visionos, tvos) SCStreamConfigurationPreset : NSInteger {
    SCStreamConfigurationPresetCaptureHDRStreamLocalDisplay API_AVAILABLE(macos(15.0), macCatalyst(18.2)) API_UNAVAILABLE(ios, visionos, tvos),
    SCStreamConfigurationPresetCaptureHDRStreamCanonicalDisplay API_AVAILABLE(macos(15.0), macCatalyst(18.2)) API_UNAVAILABLE(ios, visionos, tvos),
    SCStreamConfigurationPresetCaptureHDRScreenshotLocalDisplay API_AVAILABLE(macos(15.0), macCatalyst(18.2)) API_UNAVAILABLE(ios, visionos, tvos),
    SCStreamConfigurationPresetCaptureHDRScreenshotCanonicalDisplay API_AVAILABLE(macos(15.0), macCatalyst(18.2)) API_UNAVAILABLE(ios, visionos, tvos),
    SCStreamConfigurationPresetCaptureHDRRecordingPreservedSDRHDR10 API_AVAILABLE(macos(26.0), macCatalyst(26.0), ios(27.0)) API_UNAVAILABLE(visionos, tvos)
};

API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0))
@interface SCStreamConfiguration : NSObject
@property (assign, nonatomic) size_t width API_AVAILABLE(ios(27.0), macCatalyst(18.2), macos(12.3), tvos(27.0)) API_UNAVAILABLE(visionos);
@property (assign, nonatomic) size_t height API_AVAILABLE(ios(27.0), macCatalyst(18.2), macos(12.3), tvos(27.0)) API_UNAVAILABLE(visionos);
@property (assign, nonatomic) CMTime minimumFrameInterval API_AVAILABLE(macCatalyst(18.2), macos(12.3)) API_UNAVAILABLE(ios, tvos, visionos);
@property (assign, nonatomic) OSType pixelFormat API_AVAILABLE(macCatalyst(18.2), macos(12.3)) API_UNAVAILABLE(ios, tvos, visionos);
@property (assign, nonatomic) BOOL scalesToFit API_AVAILABLE(macCatalyst(18.2), macos(12.3)) API_UNAVAILABLE(ios, tvos, visionos);
@property (assign, nonatomic) BOOL preservesAspectRatio API_AVAILABLE(macCatalyst(18.2), macos(14.0)) API_UNAVAILABLE(ios, tvos, visionos);
@property (nonatomic, strong, nullable) NSString *streamName API_AVAILABLE(macCatalyst(18.2), macos(14.0)) API_UNAVAILABLE(ios, tvos, visionos);
@property (assign, nonatomic) BOOL showsCursor API_AVAILABLE(macCatalyst(18.2), macos(12.3)) API_UNAVAILABLE(ios, tvos, visionos);
@property (assign, nonatomic) BOOL showMouseClicks API_AVAILABLE(macCatalyst(18.2), macos(15.0)) API_UNAVAILABLE(ios, tvos, visionos);
@property (assign, nonatomic) CGColorRef _Nonnull backgroundColor API_AVAILABLE(macCatalyst(18.2), macos(12.3)) API_UNAVAILABLE(ios, tvos, visionos);
@property (assign, nonatomic) CGRect sourceRect API_AVAILABLE(macCatalyst(18.2), macos(12.3)) API_UNAVAILABLE(ios, tvos, visionos);
@property (assign, nonatomic) CGRect destinationRect API_AVAILABLE(macCatalyst(18.2), macos(12.3)) API_UNAVAILABLE(ios, tvos, visionos);
@property (assign, nonatomic) NSInteger queueDepth API_AVAILABLE(macCatalyst(18.2), macos(12.3)) API_UNAVAILABLE(ios, tvos, visionos);
@property (assign, nonatomic) CFStringRef _Nonnull colorMatrix API_AVAILABLE(macCatalyst(18.2), macos(12.3)) API_UNAVAILABLE(ios, tvos, visionos);
@property (assign, nonatomic) CFStringRef _Nonnull colorSpaceName API_AVAILABLE(macCatalyst(18.2), macos(12.3)) API_UNAVAILABLE(ios, tvos, visionos);
@property (assign, nonatomic) BOOL capturesAudio API_AVAILABLE(ios(27.0), macCatalyst(18.2), macos(13.0), tvos(27.0), visionos(27.0));
@property (assign, nonatomic) NSInteger sampleRate API_AVAILABLE(ios(27.0), macCatalyst(18.2), macos(13.0), tvos(27.0), visionos(27.0));
@property (assign, nonatomic) NSInteger channelCount API_AVAILABLE(ios(27.0), macCatalyst(18.2), macos(13.0), tvos(27.0), visionos(27.0));
@property (assign, nonatomic) BOOL excludesCurrentProcessAudio API_AVAILABLE(ios(27.0), macCatalyst(18.2), macos(13.0), tvos(27.0), visionos(27.0));
@property (assign, nonatomic) BOOL ignoreShadowsDisplay API_AVAILABLE(macCatalyst(18.2), macos(14.0)) API_UNAVAILABLE(ios, tvos, visionos);
@property (assign, nonatomic) BOOL ignoreShadowsSingleWindow API_AVAILABLE(macCatalyst(18.2), macos(14.0)) API_UNAVAILABLE(ios, tvos, visionos);
@property (assign, nonatomic) SCCaptureResolutionType captureResolution API_AVAILABLE(macCatalyst(18.2), macos(14.0)) API_UNAVAILABLE(ios, tvos, visionos);
@property (assign, nonatomic) BOOL capturesShadowsOnly API_AVAILABLE(macCatalyst(18.2), macos(14.0)) API_UNAVAILABLE(ios, tvos, visionos);
@property (assign, nonatomic) BOOL shouldBeOpaque API_AVAILABLE(macCatalyst(18.2), macos(14.0)) API_UNAVAILABLE(ios, tvos, visionos);
@property (assign, nonatomic) BOOL ignoreGlobalClipDisplay API_AVAILABLE(macCatalyst(18.2), macos(14.0)) API_UNAVAILABLE(ios, tvos, visionos);
@property (assign, nonatomic) BOOL ignoreGlobalClipSingleWindow API_AVAILABLE(macCatalyst(18.2), macos(14.0)) API_UNAVAILABLE(ios, tvos, visionos);
@property (assign, nonatomic) SCPresenterOverlayAlertSetting presenterOverlayPrivacyAlertSetting API_AVAILABLE(macCatalyst(18.2), macos(14.0)) API_UNAVAILABLE(ios, tvos, visionos);
@property (assign, nonatomic) BOOL includeChildWindows API_AVAILABLE(macCatalyst(18.2), macos(14.2)) API_UNAVAILABLE(ios, tvos, visionos);
@property (assign, nonatomic) BOOL captureMicrophone API_AVAILABLE(macCatalyst(18.2), macos(15.0)) API_UNAVAILABLE(ios, tvos, visionos);
@property (nonatomic, strong, nullable) NSString *microphoneCaptureDeviceID API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, macCatalyst, tvos, visionos);
@property (assign, nonatomic) SCCaptureDynamicRange captureDynamicRange API_AVAILABLE(ios(27.0), macCatalyst(18.2), macos(15.0)) API_UNAVAILABLE(tvos, visionos);
+ (nonnull instancetype)streamConfigurationWithPreset:(SCStreamConfigurationPreset)preset API_AVAILABLE(macos(15.0), macCatalyst(18.2), ios(27.0)) API_UNAVAILABLE(visionos, tvos);
@end

@protocol SCStreamDelegate;
typedef NSString *SCStreamFrameInfo API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0)) __attribute__((swift_wrapper(enum)));
extern const SCStreamFrameInfo _Nonnull SCStreamFrameInfoStatus API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0));
extern const SCStreamFrameInfo _Nonnull SCStreamFrameInfoDisplayTime API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0));
extern const SCStreamFrameInfo _Nonnull SCStreamFrameInfoScaleFactor API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0));
extern const SCStreamFrameInfo _Nonnull SCStreamFrameInfoContentScale API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0));
extern const SCStreamFrameInfo _Nonnull SCStreamFrameInfoContentRect API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0));
extern const SCStreamFrameInfo _Nonnull SCStreamFrameInfoDirtyRects API_AVAILABLE(macos(12.3), macCatalyst(18.2)) API_UNAVAILABLE(ios, visionos, tvos);
extern const SCStreamFrameInfo _Nonnull SCStreamFrameInfoScreenRect API_AVAILABLE(macos(13.1), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0));
extern const SCStreamFrameInfo _Nonnull SCStreamFrameInfoBoundingRect API_AVAILABLE(macos(14.0), macCatalyst(18.2)) API_UNAVAILABLE(ios, visionos, tvos);
extern const SCStreamFrameInfo _Nonnull SCStreamFrameInfoPresenterOverlayContentRect API_AVAILABLE(macos(14.2), macCatalyst(18.2)) API_UNAVAILABLE(ios, visionos, tvos);
extern const SCStreamFrameInfo SCStreamFrameInfoVideoOrientation API_AVAILABLE(macos(27.0), macCatalyst(27.0), ios(27.0), visionos(27.0)) API_UNAVAILABLE(tvos);
@protocol SCStreamOutput;

API_AVAILABLE(macos(12.3), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0))
@interface SCStream : NSObject
@property (readonly, nonatomic, nullable) CMClockRef synchronizationClock API_AVAILABLE(ios(27.0), macCatalyst(18.2), macos(13.0), tvos(27.0), visionos(27.0));
@property (readonly, getter=isCapturing, nonatomic) BOOL capturing API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0), visionos(27.0));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithFilter:(nonnull SCContentFilter *)contentFilter configuration:(nonnull SCStreamConfiguration *)streamConfig delegate:(id<SCStreamDelegate> _Nullable)delegate;
- (BOOL)addStreamOutput:(nonnull id<SCStreamOutput>)output type:(SCStreamOutputType)type sampleHandlerQueue:(dispatch_queue_t _Nullable)sampleHandlerQueue error:(NSError * _Nullable * _Nullable)error __attribute__((swift_async_name("addStreamOutput(_:type:sampleHandlerQueue:)"))) __attribute__((swift_name("addStreamOutput(_:type:sampleHandlerQueue:)")));
- (BOOL)removeStreamOutput:(nonnull id<SCStreamOutput>)output type:(SCStreamOutputType)type error:(NSError * _Nullable * _Nullable)error __attribute__((swift_async_name("removeStreamOutput(_:type:)"))) __attribute__((swift_name("removeStreamOutput(_:type:)")));
- (void)updateContentFilter:(nonnull SCContentFilter *)contentFilter completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler __attribute__((swift_async_name("updateContentFilter(_:)"))) __attribute__((swift_name("updateContentFilter(_:completionHandler:)"))) API_AVAILABLE(macos(12.3), macCatalyst(18.2)) API_UNAVAILABLE(ios, visionos, tvos);
- (void)updateConfiguration:(nonnull SCStreamConfiguration *)streamConfig completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler __attribute__((swift_async_name("updateConfiguration(_:)"))) __attribute__((swift_name("updateConfiguration(_:completionHandler:)"))) API_AVAILABLE(macos(12.3), macCatalyst(18.2)) API_UNAVAILABLE(ios, visionos, tvos);
- (void)startCaptureWithCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler;
- (void)stopCaptureWithCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler;
- (BOOL)addRecordingOutput:(nonnull SCRecordingOutput *)recordingOutput error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("addRecordingOutput(_:)"))) API_AVAILABLE(macos(15.0), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0));
- (BOOL)removeRecordingOutput:(nonnull SCRecordingOutput *)recordingOutput error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("removeRecordingOutput(_:)"))) API_AVAILABLE(macos(15.0), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0));
- (BOOL)addClipBufferingOutput:(nonnull SCClipBufferingOutput *)clipBufferingOutput error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("addClipBufferingOutput(_:)"))) API_AVAILABLE(macos(27.0), macCatalyst(27.0), ios(27.0), visionos(27.0), tvos(27.0));
- (BOOL)removeClipBufferingOutput:(nonnull SCClipBufferingOutput *)clipBufferingOutput error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("removeClipBufferingOutput(_:)"))) API_AVAILABLE(macos(27.0), macCatalyst(27.0), ios(27.0), visionos(27.0), tvos(27.0));
- (BOOL)addVideoEffectOutput:(nonnull SCVideoEffectOutput *)videoEffectOutput error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("addVideoEffectOutput(_:)"))) API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macos, macCatalyst, visionos, tvos);
- (BOOL)removeVideoEffectOutput:(nonnull SCVideoEffectOutput *)videoEffectOutput error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("removeVideoEffectOutput(_:)"))) API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macos, macCatalyst, visionos, tvos);
@end

API_AVAILABLE(ios(27.0), macCatalyst(18.2), macos(12.3), tvos(27.0), visionos(27.0))
@protocol SCStreamOutput <NSObject>
@optional
- (void)stream:(nonnull SCStream *)stream didOutputSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer ofType:(SCStreamOutputType)type;
@end

API_AVAILABLE(ios(27.0), macCatalyst(18.2), macos(12.3), tvos(27.0), visionos(27.0))
@protocol SCStreamDelegate <NSObject>
@optional
- (void)stream:(nonnull SCStream *)stream didStopWithError:(nonnull NSError *)error;
- (void)outputVideoEffectDidStartForStream:(nonnull SCStream *)stream API_AVAILABLE(macos(14.0), macCatalyst(18.2), ios(27.0));
- (void)outputVideoEffectDidStopForStream:(nonnull SCStream *)stream API_AVAILABLE(macos(14.0), macCatalyst(18.2), ios(27.0));
- (void)outputVideoEffectDidFailForStream:(nonnull SCStream *)stream withError:(nonnull NSError *)error API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macos, macCatalyst, visionos, tvos);
- (void)streamDidBecomeActive:(nonnull SCStream *)stream API_AVAILABLE(macos(15.2), macCatalyst(18.2));
- (void)streamDidBecomeInactive:(nonnull SCStream *)stream API_AVAILABLE(macos(15.2), macCatalyst(18.2));
@end

#ifdef __cplusplus
}
#endif
