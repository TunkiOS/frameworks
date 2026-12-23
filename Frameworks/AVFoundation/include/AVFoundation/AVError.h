#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The domain of this framework's errors.
extern const NSErrorDomain _Nonnull AVFoundationErrorDomain API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The device an error is about.
extern NSString *const _Nonnull AVErrorDeviceKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// When it happened.
extern NSString *const _Nonnull AVErrorTimeKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// How large the file was.
extern NSString *const _Nonnull AVErrorFileSizeKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The process that got in the way.
extern NSString *const _Nonnull AVErrorPIDKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Whether the recording is of use all the same.
extern NSString *const _Nonnull AVErrorRecordingSuccessfullyFinishedKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The type of the media an error is about.
extern NSString *const _Nonnull AVErrorMediaTypeKey API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(1.0), visionos(1.0));
/// The format of the media an error is about.
extern NSString *const _Nonnull AVErrorMediaSubTypeKey API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(1.0), visionos(1.0));
/// The time of the sample an error is about.
extern NSString *const _Nonnull AVErrorPresentationTimeStampKey API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The number of the track an error is about.
extern NSString *const _Nonnull AVErrorPersistentTrackIDKey API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The kind of the file an error is about.
extern NSString *const _Nonnull AVErrorFileTypeKey API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// What was broken in a stream.
extern NSString *const _Nonnull AVErrorDiscontinuityFlagsKey API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
enum AVError : NSInteger;
typedef enum AVError AVError;

/// What went wrong, in the domain AVFoundationErrorDomain.
enum __attribute__((ns_error_domain(AVFoundationErrorDomain))) AVError : NSInteger {
    /// Something, and more isn't known.
    AVErrorUnknown = -11800,
    /// There wasn't enough memory.
    AVErrorOutOfMemory = -11801,
    /// It failed for this reason: session not running.
    AVErrorSessionNotRunning = -11803,
    /// It failed for this reason: device already used by another session.
    AVErrorDeviceAlreadyUsedByAnotherSession = -11804,
    /// It failed for this reason: no data captured.
    AVErrorNoDataCaptured = -11805,
    /// It failed for this reason: session configuration changed.
    AVErrorSessionConfigurationChanged = -11806,
    /// There wasn't enough space for the file.
    AVErrorDiskFull = -11807,
    /// It failed for this reason: device was disconnected.
    AVErrorDeviceWasDisconnected = -11808,
    /// It failed for this reason: media changed.
    AVErrorMediaChanged = -11809,
    /// It failed for this reason: maximum duration reached.
    AVErrorMaximumDurationReached = -11810,
    /// It failed for this reason: maximum file size reached.
    AVErrorMaximumFileSizeReached = -11811,
    /// It failed for this reason: media discontinuity.
    AVErrorMediaDiscontinuity = -11812,
    /// It failed for this reason: maximum number of samples for file format reached.
    AVErrorMaximumNumberOfSamplesForFileFormatReached = -11813,
    /// It failed for this reason: device not connected.
    AVErrorDeviceNotConnected = -11814,
    /// It failed for this reason: device in use by another application.
    AVErrorDeviceInUseByAnotherApplication = -11815,
    /// It failed for this reason: device locked for configuration by another process.
    AVErrorDeviceLockedForConfigurationByAnotherProcess = -11817,
    /// The export couldn't be done.
    AVErrorExportFailed = -11820,
    /// Media couldn't be decoded.
    AVErrorDecodeFailed = -11821,
    /// The source can't be used.
    AVErrorInvalidSourceMedia = -11822,
    /// There is a file at that place already.
    AVErrorFileAlreadyExists = -11823,
    /// It failed for this reason: composition track segments not contiguous.
    AVErrorCompositionTrackSegmentsNotContiguous = -11824,
    /// It failed for this reason: invalid composition track segment duration.
    AVErrorInvalidCompositionTrackSegmentDuration = -11825,
    /// It failed for this reason: invalid composition track segment source start time.
    AVErrorInvalidCompositionTrackSegmentSourceStartTime = -11826,
    /// It failed for this reason: invalid composition track segment source duration.
    AVErrorInvalidCompositionTrackSegmentSourceDuration = -11827,
    /// The file is of no known kind.
    AVErrorFileFormatNotRecognized = -11828,
    /// The file is damaged, or not what it says it is.
    AVErrorFileFailedToParse = -11829,
    /// It failed for this reason: maximum still image capture requests exceeded.
    AVErrorMaximumStillImageCaptureRequestsExceeded = -11830,
    /// It failed for this reason: content is protected.
    AVErrorContentIsProtected = -11831,
    /// There is no picture at that time.
    AVErrorNoImageAtTime = -11832,
    /// Nothing here decodes this.
    AVErrorDecoderNotFound = -11833,
    /// Nothing here codes this.
    AVErrorEncoderNotFound = -11834,
    /// It failed for this reason: content is not authorized.
    AVErrorContentIsNotAuthorized = -11835,
    /// It failed for this reason: application is not authorized.
    AVErrorApplicationIsNotAuthorized = -11836,
    /// It failed for this reason: operation not supported for asset.
    AVErrorOperationNotSupportedForAsset = -11838,
    /// It failed for this reason: decoder temporarily unavailable.
    AVErrorDecoderTemporarilyUnavailable = -11839,
    /// It failed for this reason: encoder temporarily unavailable.
    AVErrorEncoderTemporarilyUnavailable = -11840,
    /// It failed for this reason: invalid video composition.
    AVErrorInvalidVideoComposition = -11841,
    /// It failed for this reason: reference forbidden by reference policy.
    AVErrorReferenceForbiddenByReferencePolicy = -11842,
    /// It failed for this reason: invalid output URL path extension.
    AVErrorInvalidOutputURLPathExtension = -11843,
    /// It failed for this reason: screen capture failed.
    AVErrorScreenCaptureFailed = -11844,
    /// It failed for this reason: display was disabled.
    AVErrorDisplayWasDisabled = -11845,
    /// It failed for this reason: torch level unavailable.
    AVErrorTorchLevelUnavailable = -11846,
    /// It failed for this reason: incompatible asset.
    AVErrorIncompatibleAsset = -11848,
    /// It failed for this reason: failed to load media data.
    AVErrorFailedToLoadMediaData = -11849,
    /// It failed for this reason: server incorrectly configured.
    AVErrorServerIncorrectlyConfigured = -11850,
    /// It failed for this reason: application is not authorized to use device.
    AVErrorApplicationIsNotAuthorizedToUseDevice = -11852,
    /// It failed for this reason: failed to parse.
    AVErrorFailedToParse API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0)) = -11853,
    /// It failed for this reason: file type does not support sample references.
    AVErrorFileTypeDoesNotSupportSampleReferences API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0)) = -11854,
    /// It failed for this reason: undecodable media data.
    AVErrorUndecodableMediaData API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0)) = -11855,
    /// It failed for this reason: air play controller requires internet.
    AVErrorAirPlayControllerRequiresInternet API_AVAILABLE(macos(10.10), ios(8.3), tvos(9.0), watchos(1.3), visionos(1.0)) = -11856,
    /// It failed for this reason: air play receiver requires internet.
    AVErrorAirPlayReceiverRequiresInternet API_AVAILABLE(macos(10.10), ios(8.3), tvos(9.0), watchos(1.3), visionos(1.0)) = -11857,
    /// It failed for this reason: video compositor failed.
    AVErrorVideoCompositorFailed API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0)) = -11858,
    /// It failed for this reason: recording already in progress.
    AVErrorRecordingAlreadyInProgress API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0)) API_UNAVAILABLE(macos) = -11859,
    /// It failed for this reason: create content key request failed.
    AVErrorCreateContentKeyRequestFailed API_AVAILABLE(macos(10.11)) API_UNAVAILABLE(ios, tvos, visionos, watchos) = -11860,
    /// Such settings can't be used.
    AVErrorUnsupportedOutputSettings API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0), visionos(1.0)) = -11861,
    /// It failed for this reason: operation not allowed.
    AVErrorOperationNotAllowed API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0), visionos(1.0)) = -11862,
    /// It failed for this reason: content is unavailable.
    AVErrorContentIsUnavailable API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0)) = -11863,
    /// It failed for this reason: format unsupported.
    AVErrorFormatUnsupported API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0)) = -11864,
    /// It failed for this reason: malformed depth.
    AVErrorMalformedDepth API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0)) = -11865,
    /// It failed for this reason: content not updated.
    AVErrorContentNotUpdated API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0)) = -11866,
    /// It failed for this reason: no longer playable.
    AVErrorNoLongerPlayable API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0)) = -11867,
    /// It failed for this reason: no compatible alternates for external display.
    AVErrorNoCompatibleAlternatesForExternalDisplay API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0)) = -11868,
    /// It failed for this reason: no source track.
    AVErrorNoSourceTrack API_AVAILABLE(macos(10.13.2), ios(11.2), tvos(11.2), watchos(4.2), visionos(1.0)) = -11869,
    /// It failed for this reason: external playback not supported for asset.
    AVErrorExternalPlaybackNotSupportedForAsset API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(5.0), visionos(1.0)) = -11870,
    /// It failed for this reason: operation not supported for preset.
    AVErrorOperationNotSupportedForPreset API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0)) = -11871,
    /// It failed for this reason: session hardware cost overage.
    AVErrorSessionHardwareCostOverage API_AVAILABLE(ios(13.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos) = -11872,
    /// It failed for this reason: unsupported device active format.
    AVErrorUnsupportedDeviceActiveFormat API_AVAILABLE(ios(13.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos) = -11873,
    /// It failed for this reason: incorrectly configured.
    AVErrorIncorrectlyConfigured API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), watchos(7.0), visionos(1.0)) = -11875,
    /// It failed for this reason: segment started with non sync sample.
    AVErrorSegmentStartedWithNonSyncSample API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), watchos(7.0), visionos(1.0)) = -11876,
    /// It failed for this reason: rosetta not installed.
    AVErrorRosettaNotInstalled API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), watchos(7.0), visionos(1.0)) = -11877,
    /// It was stopped.
    AVErrorOperationCancelled API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0)) = -11878,
    /// It failed for this reason: content key request cancelled.
    AVErrorContentKeyRequestCancelled API_AVAILABLE(macos(11.4), ios(14.6), tvos(14.6), watchos(7.5), visionos(1.0)) = -11879,
    /// It failed for this reason: invalid sample cursor.
    AVErrorInvalidSampleCursor API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0)) = -11880,
    /// It failed for this reason: failed to load sample data.
    AVErrorFailedToLoadSampleData API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0)) = -11881,
    /// It failed for this reason: air play receiver temporarily unavailable.
    AVErrorAirPlayReceiverTemporarilyUnavailable API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0)) = -11882,
    /// Media couldn't be coded.
    AVErrorEncodeFailed API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0)) = -11883,
    /// It failed for this reason: sandbox extension denied.
    AVErrorSandboxExtensionDenied API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0)) = -11884,
    /// It failed for this reason: tone mapping failed.
    AVErrorToneMappingFailed API_AVAILABLE(macos(15.0), ios(18.0)) API_UNAVAILABLE(tvos, watchos, visionos) = -11885,
    /// It failed for this reason: media extension disabled.
    AVErrorMediaExtensionDisabled API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos) = -11886,
    /// It failed for this reason: media extension conflict.
    AVErrorMediaExtensionConflict API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos) = -11887,
    /// It failed for this reason: content key request playback destination does not support device identifier randomization.
    AVErrorContentKeyRequestPlaybackDestinationDoesNotSupportDeviceIdentifierRandomization API_UNAVAILABLE(macos, ios, tvos, watchos, visionos) = -11888,
    /// It failed for this reason: content key invalid.
    AVErrorContentKeyInvalid API_UNAVAILABLE(macos, ios, tvos, watchos, visionos) = -11889,
    /// It failed for this reason: no smart framings enabled.
    AVErrorNoSmartFramingsEnabled API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, macCatalyst, tvos, visionos, watchos) = -11890,
    /// It failed for this reason: auto white balance not locked.
    AVErrorAutoWhiteBalanceNotLocked API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, macCatalyst, tvos, watchos, visionos) = -11891,
    /// It failed for this reason: follow external sync device timed out.
    AVErrorFollowExternalSyncDeviceTimedOut API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, macCatalyst, tvos, watchos, visionos) = -11892,
    /// It failed for this reason: follow external sync failed.
    AVErrorFollowExternalSyncFailed API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macos, tvos, watchos, visionos, macCatalyst) = -11894,
    /// It failed for this reason: external sync device frequency higher than specified.
    AVErrorExternalSyncDeviceFrequencyHigherThanSpecified API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macos, tvos, watchos, visionos, macCatalyst) = -11895,
    /// It failed for this reason: external sync device frequency lower than specified.
    AVErrorExternalSyncDeviceFrequencyLowerThanSpecified API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macos, tvos, watchos, visionos, macCatalyst) = -11896,
    /// It failed for this reason: not enough space for pro video storage replenishment.
    AVErrorNotEnoughSpaceForProVideoStorageReplenishment API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0)) API_UNAVAILABLE(visionos, watchos) = -11897
};

#ifdef __cplusplus
}
#endif
