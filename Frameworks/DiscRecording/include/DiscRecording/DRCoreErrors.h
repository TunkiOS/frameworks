#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kDRFirstErr = 2147614720U,
    kDRInternalErr = kDRFirstErr,
    kDRDeviceAccessErr = 2147614752U,
    kDRDeviceBusyErr = 2147614753U,
    kDRDeviceCommunicationErr = 2147614754U,
    kDRDeviceInvalidErr = 2147614755U,
    kDRDeviceNotReadyErr = 2147614756U,
    kDRDeviceNotSupportedErr = 2147614757U,
    kDRMediaBusyErr = 2147614784U,
    kDRMediaNotPresentErr = 2147614785U,
    kDRMediaNotWritableErr = 2147614786U,
    kDRMediaNotSupportedErr = 2147614787U,
    kDRMediaNotBlankErr = 2147614788U,
    kDRMediaNotErasableErr = 2147614789U,
    kDRMediaInvalidErr = 2147614790U,
    kDRBurnUnderrunErr = 2147614816U,
    kDRBurnNotAllowedErr = 2147614817U,
    kDRDataProductionErr = 2147614818U,
    kDRVerificationFailedErr = 2147614819U,
    kDRTooManyTracksForDVDErr = 2147614820U,
    kDRBadLayoutErr = 2147614821U,
    kDRUserCanceledErr = 2147614822U,
    kDRFunctionNotSupportedErr = 2147614823U,
    kDRSpeedTestAlreadyRunningErr = 2147614824U,
    kDRInvalidIndexPointsErr = 2147614825U,
    kDRDoubleLayerL0DataZoneBlocksParamErr = 2147614826U,
    kDRDoubleLayerL0AlreadySpecifiedErr = 2147614827U,
    kDRAudioFileNotSupportedErr = 2147614828U,
    kDRBurnPowerCalibrationErr = 2147614829U,
    kDRBurnMediaWriteFailureErr = 2147614830U,
    kDRTrackReusedErr = 2147614831U,
    kDRFileModifiedDuringBurnErr = 2147614976U,
    kDRFileLocationConflictErr = 2147614977U,
    kDRTooManyNameConflictsErr = 2147614978U,
    kDRFilesystemsNotSupportedErr = 2147614979U,
    kDRDeviceBurnStrategyNotAvailableErr = 2147615232U,
    kDRDeviceCantWriteCDTextErr = 2147615233U,
    kDRDeviceCantWriteIndexPointsErr = 2147615234U,
    kDRDeviceCantWriteISRCErr = 2147615235U,
    kDRDeviceCantWriteSCMSErr = 2147615236U,
    kDRDevicePreGapLengthNotValidErr = 2147615237U
};
CFStringRef DRCopyLocalizedStringForDiscRecordingError(OSStatus osError);
CFStringRef DRCopyLocalizedStringForSenseCode(UInt8 senseCode);
CFStringRef DRCopyLocalizedStringForAdditionalSense(UInt8 ASC, UInt8 ASCQ);
extern const CFStringRef kDRErrorStatusKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRErrorStatusErrorKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRErrorStatusErrorStringKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRErrorStatusErrorInfoStringKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDRErrorStatusSenseKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRErrorStatusSenseCodeStringKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRErrorStatusAdditionalSenseStringKey API_AVAILABLE(macos(10.2));

#ifdef __cplusplus
}
#endif
