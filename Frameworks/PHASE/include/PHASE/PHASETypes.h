#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) PHASEUpdateMode : NSInteger;
typedef enum PHASEUpdateMode PHASEUpdateMode;

enum __attribute__((swift_name("PHASEEngine.UpdateMode"))) PHASEUpdateMode : NSInteger {
    PHASEUpdateModeAutomatic = 0,
    PHASEUpdateModeManual = 1
};
enum __attribute__((enum_extensibility(open))) PHASERenderingMode : NSInteger;
typedef enum PHASERenderingMode PHASERenderingMode;

enum __attribute__((swift_name("PHASEEngine.RenderingMode"))) API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(macos, ios, tvos, watchos) PHASERenderingMode : NSInteger {
    PHASERenderingModeLocal = 0,
    PHASERenderingModeClient = 1
};
enum __attribute__((enum_extensibility(open))) PHASERenderingState : NSInteger;
typedef enum PHASERenderingState PHASERenderingState;

enum __attribute__((swift_name("PHASESoundEvent.RenderingState"))) PHASERenderingState : NSInteger {
    PHASERenderingStateStopped = 0,
    PHASERenderingStateStarted = 1,
    PHASERenderingStatePaused = 2
};
enum __attribute__((enum_extensibility(open))) PHASESpatializationMode : NSInteger;
typedef enum PHASESpatializationMode PHASESpatializationMode;

enum PHASESpatializationMode : NSInteger {
    PHASESpatializationModeAutomatic = 0,
    PHASESpatializationModeAlwaysUseBinaural = 1,
    PHASESpatializationModeAlwaysUseChannelBased = 2
};
enum __attribute__((enum_extensibility(open))) PHASEReverbPreset : NSInteger;
typedef enum PHASEReverbPreset PHASEReverbPreset;

enum PHASEReverbPreset : NSInteger {
    PHASEReverbPresetNone = 'rNon',
    PHASEReverbPresetSmallRoom = 'rSRm',
    PHASEReverbPresetMediumRoom = 'rMRm',
    PHASEReverbPresetLargeRoom = 'rLR1',
    PHASEReverbPresetLargeRoom2 = 'rLR2',
    PHASEReverbPresetMediumChamber = 'rMCh',
    PHASEReverbPresetLargeChamber = 'rLCh',
    PHASEReverbPresetMediumHall = 'rMH1',
    PHASEReverbPresetMediumHall2 = 'rMH2',
    PHASEReverbPresetMediumHall3 = 'rMH3',
    PHASEReverbPresetLargeHall = 'rLH1',
    PHASEReverbPresetLargeHall2 = 'rLH2',
    PHASEReverbPresetCathedral = 'rCth'
};
__attribute__((visibility("default"))) extern const NSErrorDomain PHASEErrorDomain;
enum PHASEError : NSInteger;
typedef enum PHASEError PHASEError;

enum __attribute__((ns_error_domain(PHASEErrorDomain))) PHASEError : NSInteger {
    PHASEErrorInitializeFailed = 'PHEa',
    PHASEErrorInvalidObject = 'PHEb'
};
__attribute__((visibility("default"))) extern const NSErrorDomain PHASESoundEventErrorDomain;
enum PHASESoundEventError : NSInteger;
typedef enum PHASESoundEventError PHASESoundEventError;

enum __attribute__((ns_error_domain(PHASESoundEventErrorDomain))) PHASESoundEventError : NSInteger {
    PHASESoundEventErrorNotFound = 'PHta',
    PHASESoundEventErrorBadData = 'PHtb',
    PHASESoundEventErrorInvalidInstance = 'PHtc',
    PHASESoundEventErrorAPIMisuse = 'PHtd',
    PHASESoundEventErrorSystemNotInitialized = 'PHte',
    PHASESoundEventErrorOutOfMemory = 'PHtf'
};
__attribute__((visibility("default"))) extern const NSErrorDomain PHASEAssetErrorDomain;
enum PHASEAssetError : NSInteger;
typedef enum PHASEAssetError PHASEAssetError;

enum __attribute__((ns_error_domain(PHASEAssetErrorDomain))) PHASEAssetError : NSInteger {
    PHASEAssetErrorFailedToLoad = 'PHaa',
    PHASEAssetErrorInvalidEngineInstance = 'PHab',
    PHASEAssetErrorBadParameters = 'PHac',
    PHASEAssetErrorAlreadyExists = 'PHad',
    PHASEAssetErrorGeneralError = 'PHae',
    PHASEAssetErrorMemoryAllocation = 'PHaf'
};
enum __attribute__((enum_extensibility(open))) PHASESoundEventPrepareHandlerReason : NSInteger;
typedef enum PHASESoundEventPrepareHandlerReason PHASESoundEventPrepareHandlerReason;

enum __attribute__((swift_name("PHASESoundEvent.PrepareHandlerReason"))) PHASESoundEventPrepareHandlerReason : NSInteger {
    PHASESoundEventPrepareHandlerReasonFailure = 0,
    PHASESoundEventPrepareHandlerReasonPrepared = 1,
    PHASESoundEventPrepareHandlerReasonTerminated = 2
};
enum __attribute__((enum_extensibility(open))) PHASESoundEventStartHandlerReason : NSInteger;
typedef enum PHASESoundEventStartHandlerReason PHASESoundEventStartHandlerReason;

enum __attribute__((swift_name("PHASESoundEvent.StartHandlerReason"))) PHASESoundEventStartHandlerReason : NSInteger {
    PHASESoundEventStartHandlerReasonFailure = 0,
    PHASESoundEventStartHandlerReasonFinishedPlaying = 1,
    PHASESoundEventStartHandlerReasonTerminated = 2
};
enum __attribute__((enum_extensibility(open))) PHASESoundEventSeekHandlerReason : NSInteger;
typedef enum PHASESoundEventSeekHandlerReason PHASESoundEventSeekHandlerReason;

enum __attribute__((swift_name("PHASESoundEvent.SeekHandlerReason"))) PHASESoundEventSeekHandlerReason : NSInteger {
    PHASESoundEventSeekHandlerReasonFailure = 0,
    PHASESoundEventSeekHandlerReasonFailureSeekAlreadyInProgress = 1,
    PHASESoundEventSeekHandlerReasonSeekSuccessful = 2
};
enum __attribute__((enum_extensibility(open))) PHASESoundEventPrepareState : NSInteger;
typedef enum PHASESoundEventPrepareState PHASESoundEventPrepareState;

enum __attribute__((swift_name("PHASESoundEvent.PrepareState"))) PHASESoundEventPrepareState : NSInteger {
    PHASESoundEventPrepareStatePrepareNotStarted = 0,
    PHASESoundEventPrepareStatePrepareInProgress = 1,
    PHASESoundEventPrepareStatePrepared = 2
};
enum __attribute__((enum_extensibility(open))) PHASEAssetType : NSInteger;
typedef enum PHASEAssetType PHASEAssetType;

enum __attribute__((swift_name("PHASEAsset.AssetType"))) PHASEAssetType : NSInteger {
    PHASEAssetTypeResident = 0,
    PHASEAssetTypeStreamed = 1
};
enum __attribute__((enum_extensibility(open))) PHASECurveType : NSInteger;
typedef enum PHASECurveType PHASECurveType;

enum PHASECurveType : NSInteger {
    PHASECurveTypeLinear = 'crLn',
    PHASECurveTypeSquared = 'crSq',
    PHASECurveTypeInverseSquared = 'crIQ',
    PHASECurveTypeCubed = 'crCu',
    PHASECurveTypeInverseCubed = 'crIC',
    PHASECurveTypeSine = 'crSn',
    PHASECurveTypeInverseSine = 'crIS',
    PHASECurveTypeSigmoid = 'crSg',
    PHASECurveTypeInverseSigmoid = 'crIG',
    PHASECurveTypeHoldStartValue = 'crHS',
    PHASECurveTypeJumpToEndValue = 'crJE'
};
enum __attribute__((enum_extensibility(open))) PHASECullOption : NSInteger;
typedef enum PHASECullOption PHASECullOption;

enum PHASECullOption : NSInteger {
    PHASECullOptionTerminate = 0,
    PHASECullOptionSleepWakeAtZero = 1,
    PHASECullOptionSleepWakeAtRandomOffset = 2,
    PHASECullOptionSleepWakeAtRealtimeOffset = 3,
    PHASECullOptionDoNotCull = 4
};
enum __attribute__((enum_extensibility(open))) PHASEPlaybackMode : NSInteger;
typedef enum PHASEPlaybackMode PHASEPlaybackMode;

enum PHASEPlaybackMode : NSInteger {
    PHASEPlaybackModeOneShot = 0,
    PHASEPlaybackModeLooping = 1
};
enum __attribute__((enum_extensibility(open))) PHASENormalizationMode : NSInteger;
typedef enum PHASENormalizationMode PHASENormalizationMode;

enum PHASENormalizationMode : NSInteger {
    PHASENormalizationModeNone = 0,
    PHASENormalizationModeDynamic = 1
};
enum __attribute__((enum_extensibility(open))) PHASECalibrationMode : NSInteger;
typedef enum PHASECalibrationMode PHASECalibrationMode;

enum PHASECalibrationMode : NSInteger {
    PHASECalibrationModeNone = 0,
    PHASECalibrationModeRelativeSpl = 1,
    PHASECalibrationModeAbsoluteSpl = 2
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) PHASEAutomaticHeadTrackingFlags : NSUInteger;
typedef enum PHASEAutomaticHeadTrackingFlags PHASEAutomaticHeadTrackingFlags;

enum API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(26.0)) API_UNAVAILABLE(watchos) PHASEAutomaticHeadTrackingFlags : NSUInteger {
    PHASEAutomaticHeadTrackingFlagOrientation = 1UL << 0,
    PHASEAutomaticHeadTrackingFlagPosition = 1UL << 1
};

#ifdef __cplusplus
}
#endif
