#pragma once
#include <os/availability.h>
#import <AVFoundation/AVCaptureOutputBase.h>
#import <AVFoundation/AVVideoSettings.h>
#import <CoreMedia/CMSampleBuffer.h>

@class AVCaptureFileOutputInternal;
@class AVMetadataItem;
@protocol AVCaptureFileOutputDelegate;
@protocol AVCaptureFileOutputRecordingDelegate;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVCaptureFileOutput : AVCaptureOutput {
@private
    AVCaptureFileOutputInternal *_fileOutputInternal;
}
@property (assign, nonatomic, nullable) id<AVCaptureFileOutputDelegate> delegate API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos);
@property (readonly, nonatomic, nullable) NSURL *outputFileURL;
- (void)startRecordingToOutputFileURL:(nonnull NSURL *)outputFileURL recordingDelegate:(nonnull id<AVCaptureFileOutputRecordingDelegate>)delegate;
- (void)stopRecording;
@property (readonly, getter=isRecording, nonatomic) BOOL recording;
@property (readonly, getter=isRecordingPaused, nonatomic) BOOL recordingPaused API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(10.7), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
- (void)pauseRecording API_AVAILABLE(macos(10.7), ios(18.0), macCatalyst(18.0), tvos(18.0)) API_UNAVAILABLE(visionos, watchos);
- (void)resumeRecording API_AVAILABLE(macos(10.7), ios(18.0), macCatalyst(18.0), tvos(18.0)) API_UNAVAILABLE(visionos, watchos);
@property (readonly, nonatomic) CMTime recordedDuration;
@property (readonly, nonatomic) int64_t recordedFileSize;
@property (nonatomic) CMTime maxRecordedDuration;
@property (nonatomic) int64_t maxRecordedFileSize;
@property (nonatomic) int64_t minFreeDiskSpaceLimit;
@end

API_AVAILABLE(ios(4.0), macCatalyst(14.0), macos(10.7), tvos(17.0)) API_UNAVAILABLE(watchos, visionos)
@protocol AVCaptureFileOutputRecordingDelegate <NSObject>
@optional
- (void)captureOutput:(nonnull AVCaptureFileOutput *)output didStartRecordingToOutputFileAtURL:(nonnull NSURL *)fileURL fromConnections:(nonnull NSArray<AVCaptureConnection *> *)connections;
- (void)captureOutput:(nonnull AVCaptureFileOutput *)output didStartRecordingToOutputFileAtURL:(nonnull NSURL *)fileURL startPTS:(CMTime)startPTS fromConnections:(nonnull NSArray<AVCaptureConnection *> *)connections __attribute__((swift_name("fileOutput(_:didStartRecordingTo:startPTS:from:)"))) API_AVAILABLE(macos(15.2), ios(18.2), macCatalyst(18.2), tvos(18.2)) API_UNAVAILABLE(visionos, watchos);
- (void)captureOutput:(nonnull AVCaptureFileOutput *)output didPauseRecordingToOutputFileAtURL:(nonnull NSURL *)fileURL fromConnections:(nonnull NSArray<AVCaptureConnection *> *)connections API_AVAILABLE(macos(10.7), ios(18.0), macCatalyst(18.0), tvos(18.0)) API_UNAVAILABLE(visionos, watchos);
- (void)captureOutput:(nonnull AVCaptureFileOutput *)output didResumeRecordingToOutputFileAtURL:(nonnull NSURL *)fileURL fromConnections:(nonnull NSArray<AVCaptureConnection *> *)connections API_AVAILABLE(macos(10.7), ios(18.0), macCatalyst(18.0), tvos(18.0)) API_UNAVAILABLE(visionos, watchos);
- (void)captureOutput:(nonnull AVCaptureFileOutput *)output willFinishRecordingToOutputFileAtURL:(nonnull NSURL *)fileURL fromConnections:(nonnull NSArray<AVCaptureConnection *> *)connections error:(nullable NSError *)error API_UNAVAILABLE(ios, macCatalyst, watchos, tvos, visionos);
@required
- (void)captureOutput:(nonnull AVCaptureFileOutput *)output didFinishRecordingToOutputFileAtURL:(nonnull NSURL *)outputFileURL fromConnections:(nonnull NSArray<AVCaptureConnection *> *)connections error:(nullable NSError *)error;
@end

API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos)
@protocol AVCaptureFileOutputDelegate <NSObject>
- (BOOL)captureOutputShouldProvideSampleAccurateRecordingStart:(nonnull AVCaptureOutput *)output API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, macCatalyst, watchos, tvos, visionos);
@optional
- (void)captureOutput:(nonnull AVCaptureFileOutput *)output didOutputSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer fromConnection:(nonnull AVCaptureConnection *)connection;
@end

@class AVCaptureMovieFileOutputInternal;

API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVCaptureMovieFileOutput : AVCaptureFileOutput {
@private
    AVCaptureMovieFileOutputInternal *_internal;
}
- (nonnull instancetype)init;
+ (nonnull instancetype)new;
@property (nonatomic) CMTime movieFragmentInterval;
@property (copy, nonatomic, nullable) NSArray<AVMetadataItem *> *metadata;
@property (readonly, nonatomic) NSArray<AVVideoCodecType> * _Nonnull availableVideoCodecTypes API_AVAILABLE(ios(10.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
- (nonnull NSArray<NSString *> *)supportedOutputSettingsKeysForConnection:(nonnull AVCaptureConnection *)connection API_AVAILABLE(ios(12.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos);
- (nonnull NSDictionary<NSString *,id> *)outputSettingsForConnection:(nonnull AVCaptureConnection *)connection API_AVAILABLE(ios(10.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
- (void)setOutputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings forConnection:(nonnull AVCaptureConnection *)connection API_AVAILABLE(ios(10.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
- (BOOL)recordsVideoOrientationAndMirroringChangesAsMetadataTrackForConnection:(nonnull AVCaptureConnection *)connection API_AVAILABLE(ios(9.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
- (void)setRecordsVideoOrientationAndMirroringChanges:(BOOL)doRecordChanges asMetadataTrackForConnection:(nonnull AVCaptureConnection *)connection API_AVAILABLE(ios(9.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
@property (getter=isPrimaryConstituentDeviceSwitchingBehaviorForRecordingEnabled, nonatomic) BOOL primaryConstituentDeviceSwitchingBehaviorForRecordingEnabled API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
- (void)setPrimaryConstituentDeviceSwitchingBehaviorForRecording:(AVCapturePrimaryConstituentDeviceSwitchingBehavior)switchingBehavior restrictedSwitchingBehaviorConditions:(AVCapturePrimaryConstituentDeviceRestrictedSwitchingBehaviorConditions)restrictedSwitchingBehaviorConditions API_AVAILABLE(macos(12.0), ios(15.0), macCatalyst(15.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);
@property (readonly, nonatomic) AVCapturePrimaryConstituentDeviceSwitchingBehavior primaryConstituentDeviceSwitchingBehaviorForRecording API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic) AVCapturePrimaryConstituentDeviceRestrictedSwitchingBehaviorConditions primaryConstituentDeviceRestrictedSwitchingBehaviorConditionsForRecording API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, getter=isSpatialVideoCaptureSupported, nonatomic) BOOL spatialVideoCaptureSupported API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
@property (getter=isSpatialVideoCaptureEnabled, nonatomic) BOOL spatialVideoCaptureEnabled API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, getter=isCinematicVideoMetadataCaptureSupported, nonatomic) BOOL cinematicVideoMetadataCaptureSupported API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos, visionos);
@property (nonatomic) BOOL automaticallyAdjustsCinematicVideoMetadataCaptureEnabled API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos, visionos);
@property (getter=isCinematicVideoMetadataCaptureEnabled, nonatomic) BOOL cinematicVideoMetadataCaptureEnabled API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos, visionos);
@end

@interface AVCaptureMovieFileOutput(ProVideoStorage)
@property (readonly, getter=isProVideoStorageSupported, nonatomic) BOOL proVideoStorageSupported API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos, visionos);
@property (nonatomic) BOOL usesProVideoStorage API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos, visionos);
@end

@class AVCaptureAudioFileOutputInternal;

API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, macCatalyst, watchos, tvos, visionos)
@interface AVCaptureAudioFileOutput : AVCaptureFileOutput {
@private
    AVCaptureAudioFileOutputInternal *_internal;
}
- (nonnull instancetype)init;
+ (nonnull instancetype)new;
+ (nonnull NSArray<AVFileType> *)availableOutputFileTypes;
- (void)startRecordingToOutputFileURL:(nonnull NSURL *)outputFileURL outputFileType:(nonnull AVFileType)fileType recordingDelegate:(nonnull id<AVCaptureFileOutputRecordingDelegate>)delegate;
@property (copy, nonatomic) NSArray<AVMetadataItem *> * _Nonnull metadata;
@property (copy, nonatomic, nullable) NSDictionary<NSString *,id> *audioSettings;
@end

#ifdef __cplusplus
}
#endif
