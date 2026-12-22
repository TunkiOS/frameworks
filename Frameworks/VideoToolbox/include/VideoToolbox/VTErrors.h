#pragma once

#include <CoreMedia/CMBase.h>

CF_EXTERN_C_BEGIN
#pragma pack(push, 4)

/// Status codes that VideoToolbox functions return.
enum : OSStatus {
    /// The session has no such property.
    kVTPropertyNotSupportedErr = -12900,
    /// The property can't be set.
    kVTPropertyReadOnlyErr = -12901,
    /// An argument is wrong.
    kVTParameterErr = -12902,
    /// The session was invalidated, or isn't one.
    kVTInvalidSessionErr = -12903,
    /// Memory ran out.
    kVTAllocationFailedErr = -12904,
    /// There is no conversion between the two buffers.
    kVTPixelTransferNotSupportedErr = -12905,
    /// No decoder handles the format.
    kVTCouldNotFindVideoDecoderErr = -12906,
    /// A codec or other component couldn't be started.
    kVTCouldNotCreateInstanceErr = -12907,
    /// No encoder fits the codec and specification.
    kVTCouldNotFindVideoEncoderErr = -12908,
    /// The compressed data is damaged.
    kVTVideoDecoderBadDataErr = -12909,
    /// The decoder can't handle this variety of the format.
    kVTVideoDecoderUnsupportedDataFormatErr = -12910,
    /// The decoder failed.
    kVTVideoDecoderMalfunctionErr = -12911,
    /// The encoder failed.
    kVTVideoEncoderMalfunctionErr = -12912,
    /// The decoder is busy or otherwise out of reach for now.
    kVTVideoDecoderNotAvailableNowErr = -12913,
    /// The picture can't be rotated. Same value as `kVTPixelRotationNotSupportedErr`.
    kVTImageRotationNotSupportedErr = -12914,
    /// There is no rotation between the two buffers.
    kVTPixelRotationNotSupportedErr = -12914,
    /// The encoder is busy or otherwise out of reach for now.
    kVTVideoEncoderNotAvailableNowErr = -12915,
    /// The session can't switch to the new format.
    kVTFormatDescriptionChangeNotSupportedErr = -12916,
    /// The source doesn't say enough about its colors to convert them.
    kVTInsufficientSourceColorDataErr = -12917,
    /// The data for color correction couldn't be made.
    kVTCouldNotCreateColorCorrectionDataErr = -12918,
    /// A ColorSync conversion failed.
    kVTColorSyncTransformConvertFailedErr = -12919,
    /// The decoder wasn't authorized.
    kVTVideoDecoderAuthorizationErr = -12210,
    /// The encoder wasn't authorized.
    kVTVideoEncoderAuthorizationErr = -12211,
    /// The pixel transfer in a color correction failed.
    kVTColorCorrectionPixelTransferFailedErr = -12212,
    /// The multi-pass storage belongs to a different encoding.
    kVTMultiPassStorageIdentifierMismatchErr = -12213,
    /// The multi-pass storage is closed or unusable.
    kVTMultiPassStorageInvalidErr = -12214,
    /// The sample's time doesn't suit the silo or its current pass.
    kVTFrameSiloInvalidTimeStampErr = -12215,
    /// The time ranges are out of order, overlap or lie outside the silo.
    kVTFrameSiloInvalidTimeRangeErr = -12216,
    /// There is no temporal filter for the request.
    kVTCouldNotFindTemporalFilterErr = -12217,
    /// The pixel transfer isn't permitted.
    kVTPixelTransferNotPermittedErr = -12218,
    /// The rotation in a color correction failed.
    kVTColorCorrectionImageRotationFailedErr = -12219,
    /// The decoder went away, for example with the GPU it ran on.
    kVTVideoDecoderRemovedErr = -17690,
    /// The session itself failed.
    kVTSessionMalfunctionErr = -17691,
    /// The decoder only runs under Rosetta, which isn't installed.
    kVTVideoDecoderNeedsRosettaErr = -17692,
    /// The encoder only runs under Rosetta, which isn't installed.
    kVTVideoEncoderNeedsRosettaErr = -17693,
    /// A frame this one is predicted from is missing.
    kVTVideoDecoderReferenceMissingErr = -17694,
    /// Messaging for the decoder's callback failed.
    kVTVideoDecoderCallbackMessagingErr = -17695,
    /// The decoder failed for a reason it didn't give.
    kVTVideoDecoderUnknownErr = -17696,
    /// The media extension is turned off.
    kVTExtensionDisabledErr = -17697,
    /// The pictures' layers aren't those the MV-HEVC session was set up with.
    kVTVideoEncoderMVHEVCVideoLayerIDsMismatchErr = -17698,
    /// The output holds several pictures, and the receiver takes only one.
    kVTCouldNotOutputTaggedBufferGroupErr = -17699,
    /// No media extension was found.
    kVTCouldNotFindExtensionErr = -19510,
    /// Media extensions conflict with one another.
    kVTExtensionConflictErr = -19511,
    /// The encoder needs the camera's white balance to be locked.
    kVTVideoEncoderAutoWhiteBalanceNotLockedErr = -19512,
    /// The pictures' log curve isn't the one the session expects.
    kVTLogTransferFunctionMismatchErr = -19513,
};

/// How to decode a frame.
typedef CF_OPTIONS(uint32_t, VTDecodeFrameFlags) {
    /// Decoding may go on after the call returns.
    kVTDecodeFrame_EnableAsynchronousDecompression = 1<<0,
    /// Decode the frame, but give no picture for it.
    kVTDecodeFrame_DoNotOutputFrame = 1<<1,
    /// Decoding needn't be faster than playback, which can save power.
    kVTDecodeFrame_1xRealTimePlayback = 1<<2,
    /// The decoder may delay frames to process several together.
    kVTDecodeFrame_EnableTemporalProcessing = 1<<3,
};

/// What happened to a frame given to a decoder.
typedef CF_OPTIONS(UInt32, VTDecodeInfoFlags) {
    /// Decoding runs, or ran, apart from the call.
    kVTDecodeInfo_Asynchronous = 1UL << 0,
    /// The frame was dropped.
    kVTDecodeInfo_FrameDropped = 1UL << 1,
    /// The receiver may write to the picture, as the decoder no longer needs it.
    kVTDecodeInfo_ImageBufferModifiable = 1UL << 2,
    /// A skipped leading frame was dropped.
    kVTDecodeInfo_SkippedLeadingFrameDropped = 1UL << 3,
    /// Decoding of the frame was interrupted.
    kVTDecodeInfo_FrameInterrupted = 1UL << 4,
};

/// What happened to a frame given to an encoder.
typedef CF_OPTIONS(UInt32, VTEncodeInfoFlags) {
    /// Encoding runs, or ran, apart from the call.
    kVTEncodeInfo_Asynchronous = 1UL << 0,
    /// The frame was dropped.
    kVTEncodeInfo_FrameDropped = 1UL << 1,
};
#pragma pack(pop)
CF_EXTERN_C_END
