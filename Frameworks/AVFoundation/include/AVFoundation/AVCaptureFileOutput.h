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

/// Writes what comes from a session into a file.
API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVCaptureFileOutput : AVCaptureOutput {
@private
    AVCaptureFileOutputInternal *_fileOutputInternal;
}
/// Who is asked and told. Not kept alive.
@property (assign, nonatomic, nullable) id<AVCaptureFileOutputDelegate> delegate API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos);
/// The file, or nil.
@property (readonly, nonatomic, nullable) NSURL *outputFileURL;
/// Begins a file. Throws without a connection, so always here.
- (void)startRecordingToOutputFileURL:(nonnull NSURL *)outputFileURL recordingDelegate:(nonnull id<AVCaptureFileOutputRecordingDelegate>)delegate;
/// Ends the file.
- (void)stopRecording;
/// Whether it writes.
@property (readonly, getter=isRecording, nonatomic) BOOL recording;
/// Whether it was told to wait.
@property (readonly, getter=isRecordingPaused, nonatomic) BOOL recordingPaused API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(10.7), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
/// Waits.
- (void)pauseRecording API_AVAILABLE(macos(10.7), ios(18.0), macCatalyst(18.0), tvos(18.0)) API_UNAVAILABLE(visionos, watchos);
/// Goes on.
- (void)resumeRecording API_AVAILABLE(macos(10.7), ios(18.0), macCatalyst(18.0), tvos(18.0)) API_UNAVAILABLE(visionos, watchos);
/// How long the file is.
@property (readonly, nonatomic) CMTime recordedDuration;
/// How many bytes the file has.
@property (readonly, nonatomic) int64_t recordedFileSize;
/// How long the file may become. Invalid is no limit.
@property (nonatomic) CMTime maxRecordedDuration;
/// How many bytes the file may have. 0 is no limit.
@property (nonatomic) int64_t maxRecordedFileSize;
/// How many bytes must stay free on the disk.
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
/// There is another sample.
- (void)captureOutput:(nonnull AVCaptureFileOutput *)output didOutputSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer fromConnection:(nonnull AVCaptureConnection *)connection;
@end

@class AVCaptureMovieFileOutputInternal;

/// An output of a session, for this: movie file output. Nothing comes to it here.
API_AVAILABLE(macos(10.7), ios(4.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVCaptureMovieFileOutput : AVCaptureFileOutput {
@private
    AVCaptureMovieFileOutputInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init;
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new;
/// How often the file is brought up to date, so that it is of use if the program stops.
@property (nonatomic) CMTime movieFragmentInterval;
/// What the file says about itself.
@property (copy, nonatomic, nullable) NSArray<AVMetadataItem *> *metadata;
@property (readonly, nonatomic) NSArray<AVVideoCodecType> * _Nonnull availableVideoCodecTypes API_AVAILABLE(ios(10.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
- (nonnull NSArray<NSString *> *)supportedOutputSettingsKeysForConnection:(nonnull AVCaptureConnection *)connection API_AVAILABLE(ios(12.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos);
/// How the media of a connection is coded.
- (nonnull NSDictionary<NSString *,id> *)outputSettingsForConnection:(nonnull AVCaptureConnection *)connection API_AVAILABLE(ios(10.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
/// Sets how the media of a connection is coded.
- (void)setOutputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings forConnection:(nonnull AVCaptureConnection *)connection API_AVAILABLE(ios(10.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos);
- (BOOL)recordsVideoOrientationAndMirroringChangesAsMetadataTrackForConnection:(nonnull AVCaptureConnection *)connection API_AVAILABLE(ios(9.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
- (void)setRecordsVideoOrientationAndMirroringChanges:(BOOL)doRecordChanges asMetadataTrackForConnection:(nonnull AVCaptureConnection *)connection API_AVAILABLE(ios(9.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos);
/// Whether there is a rule of its own for changing cameras while recording.
@property (getter=isPrimaryConstituentDeviceSwitchingBehaviorForRecordingEnabled, nonatomic) BOOL primaryConstituentDeviceSwitchingBehaviorForRecordingEnabled API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
/// Sets that rule.
- (void)setPrimaryConstituentDeviceSwitchingBehaviorForRecording:(AVCapturePrimaryConstituentDeviceSwitchingBehavior)switchingBehavior restrictedSwitchingBehaviorConditions:(AVCapturePrimaryConstituentDeviceRestrictedSwitchingBehaviorConditions)restrictedSwitchingBehaviorConditions API_AVAILABLE(macos(12.0), ios(15.0), macCatalyst(15.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);
/// That rule.
@property (readonly, nonatomic) AVCapturePrimaryConstituentDeviceSwitchingBehavior primaryConstituentDeviceSwitchingBehaviorForRecording API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
/// When that rule lets cameras change.
@property (readonly, nonatomic) AVCapturePrimaryConstituentDeviceRestrictedSwitchingBehaviorConditions primaryConstituentDeviceRestrictedSwitchingBehaviorConditionsForRecording API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0), tvos(17.0)) API_UNAVAILABLE(watchos, visionos);
/// Whether pictures for two eyes can be recorded. Never here.
@property (readonly, getter=isSpatialVideoCaptureSupported, nonatomic) BOOL spatialVideoCaptureSupported API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
/// Whether pictures for two eyes are recorded.
@property (getter=isSpatialVideoCaptureEnabled, nonatomic) BOOL spatialVideoCaptureEnabled API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
/// Whether the focus can be recorded so that it can be changed later. Never here.
@property (readonly, getter=isCinematicVideoMetadataCaptureSupported, nonatomic) BOOL cinematicVideoMetadataCaptureSupported API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos, visionos);
/// Whether that is chosen by itself.
@property (nonatomic) BOOL automaticallyAdjustsCinematicVideoMetadataCaptureEnabled API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos, visionos);
/// Whether that is done.
@property (getter=isCinematicVideoMetadataCaptureEnabled, nonatomic) BOOL cinematicVideoMetadataCaptureEnabled API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos, visionos);
@end

/// Storage that is set aside for recording.
@interface AVCaptureMovieFileOutput(ProVideoStorage)
/// Whether there is such storage. Never here.
@property (readonly, getter=isProVideoStorageSupported, nonatomic) BOOL proVideoStorageSupported API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos, visionos);
/// Whether it is used.
@property (nonatomic) BOOL usesProVideoStorage API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos, visionos);
@end

@class AVCaptureAudioFileOutputInternal;

/// An output of a session, for this: audio file output. Nothing comes to it here.
API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, macCatalyst, watchos, tvos, visionos)
@interface AVCaptureAudioFileOutput : AVCaptureFileOutput {
@private
    AVCaptureAudioFileOutputInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init;
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new;
/// The kinds of files it can write.
+ (nonnull NSArray<AVFileType> *)availableOutputFileTypes;
/// Begins a file of a kind. Throws without a connection, so always here.
- (void)startRecordingToOutputFileURL:(nonnull NSURL *)outputFileURL outputFileType:(nonnull AVFileType)fileType recordingDelegate:(nonnull id<AVCaptureFileOutputRecordingDelegate>)delegate;
/// What the file says about itself.
@property (copy, nonatomic) NSArray<AVMetadataItem *> * _Nonnull metadata;
/// How the sound is coded, or nil for what the device gives.
@property (copy, nonatomic, nullable) NSDictionary<NSString *,id> *audioSettings;
@end

#ifdef __cplusplus
}
#endif
