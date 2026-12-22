#pragma once

#include <CoreMedia/CMBase.h>
#include <Foundation/Foundation.h>

#ifdef __OBJC__

/// The domain of errors from frame processors.
API_AVAILABLE(macos(15.4), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
extern NSErrorDomain _Nonnull const VTFrameProcessorErrorDomain;

/// Why a frame processor failed.
typedef NS_ERROR_ENUM(VTFrameProcessorErrorDomain, VTFrameProcessorError) {
    /// The reason isn't known.
    VTFrameProcessorUnknownError = -19730,
    /// The processor doesn't take frames of this size.
    VTFrameProcessorUnsupportedResolution = -19731,
    /// There is no session to process with.
    VTFrameProcessorSessionNotStarted = -19732,
    /// A session is already running.
    VTFrameProcessorSessionAlreadyActive = -19733,
    /// Processing can't go on.
    VTFrameProcessorFatalError = -19734,
    /// The session failed, not just one frame.
    VTFrameProcessorSessionLevelError = -19735,
    /// The processor couldn't be set up.
    VTFrameProcessorInitializationFailed = -19736,
    /// The processor can't take one of the frames.
    VTFrameProcessorUnsupportedInput = -19737,
    /// Memory ran out.
    VTFrameProcessorMemoryAllocationFailure = -19738,
    /// This machine can't run that version of the algorithm.
    VTFrameProcessorRevisionNotSupported = -19739,
    /// A frame couldn't be processed.
    VTFrameProcessorProcessingError = -19740,
    /// A parameter is wrong.
    VTFrameProcessorInvalidParameterError = -19741,
    /// A frame's time is wrong.
    VTFrameProcessorInvalidFrameTiming = -19742,
    /// A model the processor needs couldn't be downloaded.
    VTFrameProcessorAssetDownloadFailed = -19743,
};
#endif
