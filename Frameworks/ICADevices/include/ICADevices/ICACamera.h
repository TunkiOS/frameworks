#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum API_UNAVAILABLE(ios) {
    kICAPropertyCameraStorageType API_UNAVAILABLE(ios) = 'stor',
    kICAPropertyCameraFilesystemType API_UNAVAILABLE(ios) = 'fsys',
    kICAPropertyCameraAccessCapability API_UNAVAILABLE(ios) = 'acap',
    kICAPropertyCameraMaxCapacity API_UNAVAILABLE(ios) = 'maxc',
    kICAPropertyCameraFreeSpaceInBytes API_UNAVAILABLE(ios) = 'fres',
    kICAPropertyCameraFreeSpaceInImages API_UNAVAILABLE(ios) = 'frei',
    kICAPropertyCameraStorageDescription API_UNAVAILABLE(ios) = 'stod',
    kICAPropertyCameraVolumeLabel API_UNAVAILABLE(ios) = 'voll'
};

enum API_UNAVAILABLE(ios) {
    kICAStorageUndefined API_UNAVAILABLE(ios) = 0,
    kICAStorageFixedROM API_UNAVAILABLE(ios) = 1,
    kICAStorageRemovableROM API_UNAVAILABLE(ios) = 2,
    kICAStorageFixedRAM API_UNAVAILABLE(ios) = 3,
    kICAStorageRemovableRAM API_UNAVAILABLE(ios) = 4
};

enum API_UNAVAILABLE(ios) {
    kICAFileystemUndefined API_UNAVAILABLE(ios) = 0,
    kICAFileystemGenericFlat API_UNAVAILABLE(ios) = 1,
    kICAFileystemGenericHierarchical API_UNAVAILABLE(ios) = 2,
    kICAFileystemDCF API_UNAVAILABLE(ios) = 3
};

enum API_UNAVAILABLE(ios) {
    kICAAccessReadWrite API_UNAVAILABLE(ios) = 0,
    kICAAccessReadOnly API_UNAVAILABLE(ios) = 1,
    kICAAccessReadOnlyWithObjectDeletion API_UNAVAILABLE(ios) = 2
};

enum API_UNAVAILABLE(ios) {
    kICAPropertyCameraBatteryLevel API_UNAVAILABLE(ios) = '5001',
    kICAPropertyCameraFunctionalMode API_UNAVAILABLE(ios) = '5002',
    kICAPropertyCameraImageSize API_UNAVAILABLE(ios) = '5003',
    kICAPropertyCameraCompressionSetting API_UNAVAILABLE(ios) = '5004',
    kICAPropertyCameraWhiteBalance API_UNAVAILABLE(ios) = '5005',
    kICAPropertyCameraRGBGain API_UNAVAILABLE(ios) = '5006',
    kICAPropertyCameraFNumber API_UNAVAILABLE(ios) = '5007',
    kICAPropertyCameraFocalLength API_UNAVAILABLE(ios) = '5008',
    kICAPropertyCameraFocusDistance API_UNAVAILABLE(ios) = '5009',
    kICAPropertyCameraFocusMode API_UNAVAILABLE(ios) = '500A',
    kICAPropertyCameraExposureMeteringMode API_UNAVAILABLE(ios) = '500B',
    kICAPropertyCameraFlashMode API_UNAVAILABLE(ios) = '500C',
    kICAPropertyCameraExposureTime API_UNAVAILABLE(ios) = '500D',
    kICAPropertyCameraExposureProgramMode API_UNAVAILABLE(ios) = '500E',
    kICAPropertyCameraExposureIndex API_UNAVAILABLE(ios) = '500F',
    kICAPropertyCameraExposureBiasCompensation API_UNAVAILABLE(ios) = '5010',
    kICAPropertyCameraDateTime API_UNAVAILABLE(ios) = '5011',
    kICAPropertyCameraCaptureDelay API_UNAVAILABLE(ios) = '5012',
    kICAPropertyCameraStillCaptureMode API_UNAVAILABLE(ios) = '5013',
    kICAPropertyCameraContrast API_UNAVAILABLE(ios) = '5014',
    kICAPropertyCameraSharpness API_UNAVAILABLE(ios) = '5015',
    kICAPropertyCameraDigitalZoom API_UNAVAILABLE(ios) = '5016',
    kICAPropertyCameraEffectMode API_UNAVAILABLE(ios) = '5017',
    kICAPropertyCameraBurstNumber API_UNAVAILABLE(ios) = '5018',
    kICAPropertyCameraBurstInterval API_UNAVAILABLE(ios) = '5019',
    kICAPropertyCameraTimelapseNumber API_UNAVAILABLE(ios) = '501A',
    kICAPropertyCameraTimelapseInterval API_UNAVAILABLE(ios) = '501B',
    kICAPropertyCameraFocusMeteringMode API_UNAVAILABLE(ios) = '501C',
    kICAPropertyCameraUploadURL API_UNAVAILABLE(ios) = '501D',
    kICAPropertyCameraArtist API_UNAVAILABLE(ios) = '501E',
    kICAPropertyCameraCopyrightInfo API_UNAVAILABLE(ios) = '501F'
};

enum API_UNAVAILABLE(ios) {
    kICAPropertyCameraIcon API_UNAVAILABLE(ios) = 'icon',
    kICAPropertyCameraSupportedMessages API_UNAVAILABLE(ios) = 'msgs'
};

enum API_UNAVAILABLE(ios) {
    kICAMessageCameraCaptureNewImage API_UNAVAILABLE(ios) = 'ccni',
    kICAMessageCameraDeleteOne API_UNAVAILABLE(ios) = 'del1',
    kICAMessageCameraDeleteAll API_UNAVAILABLE(ios) = 'dela',
    kICAMessageCameraSyncClock API_UNAVAILABLE(ios) = 'sclk',
    kICAMessageCameraUploadData API_UNAVAILABLE(ios) = 'load'
};

enum API_UNAVAILABLE(ios) {
    kICACapabilityCanCameraCaptureNewImage API_UNAVAILABLE(ios) = 'ccni',
    kICACapabilityCanCameraDeleteOne API_UNAVAILABLE(ios) = 'del1',
    kICACapabilityCanCameraDeleteAll API_UNAVAILABLE(ios) = 'dela',
    kICACapabilityCanCameraSyncClock API_UNAVAILABLE(ios) = 'sclk',
    kICACapabilityCanCameraUploadData API_UNAVAILABLE(ios) = 'load',
    kICACapabilityMayStoreNewImagesInTempStore API_UNAVAILABLE(ios) = 'temp',
    kICACapabilityMessageCameraSupportsApplePTP API_UNAVAILABLE(ios) = 'aptp'
};

#ifdef __cplusplus
}
#endif
