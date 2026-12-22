#pragma once
#include <os/availability.h>
#include <CoreServices/CoreServices.h>

typedef OSErr ICAError API_UNAVAILABLE(ios);

#ifdef __cplusplus
extern "C" {
#endif

enum API_UNAVAILABLE(ios) {
    kICAPBVersion API_UNAVAILABLE(ios) = 65536
};

enum API_UNAVAILABLE(ios) {
    kICACommunicationErr API_UNAVAILABLE(ios) = -9900,
    kICADeviceNotFoundErr API_UNAVAILABLE(ios) = -9901,
    kICADeviceNotOpenErr API_UNAVAILABLE(ios) = -9902,
    kICAFileCorruptedErr API_UNAVAILABLE(ios) = -9903,
    kICAIOPendingErr API_UNAVAILABLE(ios) = -9904,
    kICAInvalidObjectErr API_UNAVAILABLE(ios) = -9905,
    kICAInvalidPropertyErr API_UNAVAILABLE(ios) = -9906,
    kICAIndexOutOfRangeErr API_UNAVAILABLE(ios) = -9907,
    kICAPropertyTypeNotFoundErr API_UNAVAILABLE(ios) = -9908,
    kICACannotYieldDevice API_UNAVAILABLE(ios) = -9909,
    kICADataTypeNotFoundErr API_UNAVAILABLE(ios) = -9910,
    kICADeviceMemoryAllocationErr API_UNAVAILABLE(ios) = -9911,
    kICADeviceInternalErr API_UNAVAILABLE(ios) = -9912,
    kICADeviceInvalidParamErr API_UNAVAILABLE(ios) = -9913,
    kICADeviceAlreadyOpenErr API_UNAVAILABLE(ios) = -9914,
    kICADeviceLocationIDNotFoundErr API_UNAVAILABLE(ios) = -9915,
    kICADeviceGUIDNotFoundErr API_UNAVAILABLE(ios) = -9916,
    kICADeviceIOServicePathNotFoundErr API_UNAVAILABLE(ios) = -9917,
    kICADeviceUnsupportedErr API_UNAVAILABLE(ios) = -9918,
    kICAFrameworkInternalErr API_UNAVAILABLE(ios) = -9919,
    kICAExtensionInternalErr API_UNAVAILABLE(ios) = -9920,
    kICAInvalidSessionErr API_UNAVAILABLE(ios) = -9921,
    kICASandboxViolation API_UNAVAILABLE(ios) = -9922,
    kICASecureSessionRequired API_UNAVAILABLE(ios) = -9923
};

enum API_UNAVAILABLE(ios) {
    kICADevice API_UNAVAILABLE(ios) = 'icdv',
    kICADeviceCamera API_UNAVAILABLE(ios) = 'cmra',
    kICADeviceScanner API_UNAVAILABLE(ios) = 'scan',
    kICADeviceMFP API_UNAVAILABLE(ios) = 'mfp ',
    kICADevicePhone API_UNAVAILABLE(ios) = 'phon',
    kICADevicePDA API_UNAVAILABLE(ios) = 'pda ',
    kICADeviceOther API_UNAVAILABLE(ios) = 'doth',
    kICAList API_UNAVAILABLE(ios) = 'objl',
    kICADirectory API_UNAVAILABLE(ios) = 'dire',
    kICAFile API_UNAVAILABLE(ios) = 'file',
    kICAFileImage API_UNAVAILABLE(ios) = 'imag',
    kICAFileMovie API_UNAVAILABLE(ios) = 'moov',
    kICAFileAudio API_UNAVAILABLE(ios) = 'audo',
    kICAFileFirmware API_UNAVAILABLE(ios) = 'firm',
    kICAFileOther API_UNAVAILABLE(ios) = 'othe'
};

enum API_UNAVAILABLE(ios) {
    kICAProperty API_UNAVAILABLE(ios) = 'prop',
    kICAPropertyImageWidth API_UNAVAILABLE(ios) = '0100',
    kICAPropertyImageHeight API_UNAVAILABLE(ios) = '0101',
    kICAPropertyImageBitDepth API_UNAVAILABLE(ios) = '0102',
    kICAPropertyImageDPI API_UNAVAILABLE(ios) = '011A',
    kICAPropertyImageExposureTime API_UNAVAILABLE(ios) = '829A',
    kICAPropertyImageFNumber API_UNAVAILABLE(ios) = '829D',
    kICAPropertyImageDateOriginal API_UNAVAILABLE(ios) = '9003',
    kICAPropertyImageDateDigitized API_UNAVAILABLE(ios) = '9004',
    kICAPropertyImageShutterSpeed API_UNAVAILABLE(ios) = '9201',
    kICAPropertyImageAperture API_UNAVAILABLE(ios) = '9202',
    kICAPropertyImageFlash API_UNAVAILABLE(ios) = '9209',
    kICAPropertyColorSpace API_UNAVAILABLE(ios) = 'A001',
    kICAPropertyImageFilename API_UNAVAILABLE(ios) = 'ifil',
    kICAPropertyImageSize API_UNAVAILABLE(ios) = 'isiz',
    kICAPropertyImageData API_UNAVAILABLE(ios) = 'idat',
    kICAPropertyImageThumbnail API_UNAVAILABLE(ios) = 'thum',
    kICAPropertyColorSyncProfile API_UNAVAILABLE(ios) = 'prof'
};

enum API_UNAVAILABLE(ios) {
    kICATypeUInt8 API_UNAVAILABLE(ios) = 'ui08',
    kICATypeUInt16 API_UNAVAILABLE(ios) = 'ui16',
    kICATypeUInt32 API_UNAVAILABLE(ios) = 'ui32',
    kICATypeUInt64 API_UNAVAILABLE(ios) = 'ui64',
    kICATypeSInt16 API_UNAVAILABLE(ios) = 'si16',
    kICATypeSInt32 API_UNAVAILABLE(ios) = 'si32',
    kICATypeSInt64 API_UNAVAILABLE(ios) = 'si64',
    kICATypeFloat API_UNAVAILABLE(ios) = 'floa',
    kICATypeFixed API_UNAVAILABLE(ios) = 'sing',
    kICATypeBoolean API_UNAVAILABLE(ios) = 'bool',
    kICATypeString API_UNAVAILABLE(ios) = 'TEXT',
    kICATypeData API_UNAVAILABLE(ios) = 'data',
    kICATypeThumbnail API_UNAVAILABLE(ios) = 'thum'
};

enum API_UNAVAILABLE(ios) {
    kICAFlagReadWriteAccess API_UNAVAILABLE(ios) = 1L << 0,
    kICAFlagReadAccess API_UNAVAILABLE(ios) = 1L << 1
};

enum API_UNAVAILABLE(ios) {
    kICAButtonScan API_UNAVAILABLE(ios) = 'scan',
    kICAButtonCopy API_UNAVAILABLE(ios) = 'copy',
    kICAButtonEMail API_UNAVAILABLE(ios) = 'mail',
    kICAButtonWeb API_UNAVAILABLE(ios) = 'web '
};

enum API_UNAVAILABLE(ios) {
    kICACameraPassThruSend API_UNAVAILABLE(ios) = 0,
    kICACameraPassThruReceive API_UNAVAILABLE(ios) = 1,
    kICACameraPassThruNotUsed API_UNAVAILABLE(ios) = 2
};

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICAPTPPassThroughPB {
    UInt32 commandCode API_UNAVAILABLE(ios);
    UInt32 resultCode API_UNAVAILABLE(ios);
    UInt32 numOfInputParams API_UNAVAILABLE(ios);
    UInt32 numOfOutputParams API_UNAVAILABLE(ios);
    UInt32 params[4] API_UNAVAILABLE(ios);
    UInt32 dataUsageMode API_UNAVAILABLE(ios);
    UInt32 flags API_UNAVAILABLE(ios);
    UInt32 dataSize API_UNAVAILABLE(ios);
    UInt8 data[1] API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICAPTPPassThroughPB ICAPTPPassThroughPB API_UNAVAILABLE(ios);

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICAPTPEventDataset {
    UInt32 dataLength API_UNAVAILABLE(ios);
    UInt16 containerType API_UNAVAILABLE(ios);
    UInt16 eventCode API_UNAVAILABLE(ios);
    UInt32 transactionID API_UNAVAILABLE(ios);
    UInt32 params[3] API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICAPTPEventDataset ICAPTPEventDataset API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicesArrayKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICAObjectKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICAObjectNameKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICAUSBVendorIDKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICAUSBProductIDKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADeviceTypeKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICAExecutableArchitectureKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICARemoteDeviceKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADeviceSharedKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADeviceWebSharedKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADeviceUsedKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICABonjourServiceTypeKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICABonjourServiceNameKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICABonjourTXTRecordKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADeviceCapabilitiesKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICALockStatusKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADataPropertyKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADataTypeKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADataSizeKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICAThumbnailPropertyKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICAThumbnailSizeKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICARawKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICAMediaHeightKey API_AVAILABLE(macos(10.4));
API_UNAVAILABLE(ios) extern const CFStringRef kICAMediaWidthKey API_AVAILABLE(macos(10.4));
API_UNAVAILABLE(ios) extern const CFStringRef kICACreationDateStringKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICAModificationDateStringKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kMetaDataDictionaryKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICAMediaDurationInSecondsKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADeviceTypeCamera API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADeviceTypeScanner API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICAUSBTransportType API_AVAILABLE(macos(10.4));
API_UNAVAILABLE(ios) extern const CFStringRef kICAFireWireTransportType API_AVAILABLE(macos(10.4));
API_UNAVAILABLE(ios) extern const CFStringRef kICABluetoothTransportType API_AVAILABLE(macos(10.4));
API_UNAVAILABLE(ios) extern const CFStringRef kICATCPIPTransportType API_AVAILABLE(macos(10.4));
API_UNAVAILABLE(ios) extern const CFStringRef kICASCSITransportType API_AVAILABLE(macos(10.4));
API_UNAVAILABLE(ios) extern const CFStringRef kICATWAINTransportType API_AVAILABLE(macos(10.4));
API_UNAVAILABLE(ios) extern const CFStringRef kICADeviceBrowserDeviceRefKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADeviceModulePathKey API_AVAILABLE(macos(10.4));
API_UNAVAILABLE(ios) extern const CFStringRef kICADeviceIconPathKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICATransportTypeKey API_AVAILABLE(macos(10.4));
API_UNAVAILABLE(ios) extern const CFStringRef kICABluetoothAddressKey API_AVAILABLE(macos(10.4));
API_UNAVAILABLE(ios) extern const CFStringRef kICAUSBLocationIDKey API_AVAILABLE(macos(10.4));
API_UNAVAILABLE(ios) extern const CFStringRef kICAFireWireGUIDKey API_AVAILABLE(macos(10.4));
API_UNAVAILABLE(ios) extern const CFStringRef kICAIOServicePathKey API_AVAILABLE(macos(10.4));
API_UNAVAILABLE(ios) extern const CFStringRef kICAIPAddressKey API_AVAILABLE(macos(10.4));
API_UNAVAILABLE(ios) extern const CFStringRef kICAIPPortKey API_AVAILABLE(macos(10.4));
API_UNAVAILABLE(ios) extern const CFStringRef kICAIPNameKey API_AVAILABLE(macos(10.4));
API_UNAVAILABLE(ios) extern const CFStringRef kICAIPGUIDKey API_AVAILABLE(macos(10.4));
API_UNAVAILABLE(ios) extern const CFStringRef kICATWAINDSPathKey API_AVAILABLE(macos(10.4));
API_UNAVAILABLE(ios) extern const CFStringRef kICAUserAssignedDeviceNameKey API_AVAILABLE(macos(10.5));

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICAHeader {
    ICAError err API_UNAVAILABLE(ios);
    unsigned long refcon API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICAHeader ICAHeader API_UNAVAILABLE(ios);
typedef void (*ICACompletion)(ICAHeader *) API_UNAVAILABLE(ios);
typedef Boolean (*ICAImportFilterProc)(CFDictionaryRef, unsigned long) API_UNAVAILABLE(ios);
typedef void (*ICANotificationProc)(CFStringRef, CFDictionaryRef) API_UNAVAILABLE(ios);
typedef UInt32 ICAObject API_UNAVAILABLE(ios);
typedef UInt32 ICAProperty API_UNAVAILABLE(ios);
typedef UInt32 ICAConnectionID API_UNAVAILABLE(ios);
typedef UInt32 ICASessionID API_UNAVAILABLE(ios);
typedef ICASessionID ICAScannerSessionID API_UNAVAILABLE(ios);
typedef UInt32 ICAEventDataCookie API_UNAVAILABLE(ios);

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICAObjectInfo {
    OSType objectType API_UNAVAILABLE(ios);
    OSType objectSubtype API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICAObjectInfo ICAObjectInfo API_UNAVAILABLE(ios);

enum API_UNAVAILABLE(ios) {
    kICAAllowMultipleImages API_UNAVAILABLE(ios) = 1,
    kICADownloadAndReturnPathArray API_UNAVAILABLE(ios) = 2
};

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICAImportImagePB {
    ICAHeader header API_UNAVAILABLE(ios);
    ICAObject deviceObject API_UNAVAILABLE(ios);
    UInt32 flags API_UNAVAILABLE(ios);
    CFArrayRef supportedFileTypes API_UNAVAILABLE(ios);
    ICAImportFilterProc filterProc API_UNAVAILABLE(ios);
    CFArrayRef *importedImages API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICAImportImagePB ICAImportImagePB API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern ICAError ICAImportImage(ICAImportImagePB *pb, ICACompletion completion) API_DEPRECATED("No longer supported.", macos(10.3, 10.7));
API_UNAVAILABLE(ios) extern ICAError ICAShowDeviceBrowser(CFDictionaryRef options) API_DEPRECATED("No longer supported.", macos(10.5, 10.7));
typedef void (*ICANotification)(CFStringRef, CFDictionaryRef) API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationTypeObjectAdded API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationTypeObjectRemoved API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationTypeObjectInfoChanged API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationTypeStoreAdded API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationTypeStoreRemoved API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationTypeStoreFull API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationTypeStoreInfoChanged API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationTypeDeviceAdded API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationTypeDeviceRemoved API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationTypeDeviceInfoChanged API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationTypeDevicePropertyChanged API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationTypeDeviceWasReset API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationTypeDeviceStatusInfo API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationTypeDeviceStatusError API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationTypeCaptureComplete API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationTypeRequestObjectTransfer API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationTypeTransactionCanceled API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationTypeUnreportedStatus API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationTypeProprietary API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationTypeDeviceConnectionProgress API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationTypeDownloadProgressStatus API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationTypeScanProgressStatus API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationTypeScannerSessionClosed API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationTypeScannerScanDone API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationTypeScannerPageDone API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationTypeScannerButtonPressed API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationTypeScannerOverviewOverlayAvailable API_AVAILABLE(macos(10.6));
API_UNAVAILABLE(ios) extern const CFStringRef kICAErrorKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICARefconKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationICAObjectKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationDeviceICAObjectKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationDeviceListICAObjectKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationClassKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationTypeKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationRawEventKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationDataKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationDataSizeKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationDataCookieKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationImageKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationImageWidthKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationImageHeightKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationImageBytesPerRowKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationImageStartRowKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationImageNumberOfRowsKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationImageDataKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationImageDataSizeKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationDataIsBigEndianKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationScannerDocumentNameKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationScannerButtonTypeKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationNumerOfImagesRemainingKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationPercentDownloadedKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationSubTypeKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationSubTypeWarmUpStarted API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationSubTypeWarmUpDone API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationVendorErrorCodeKey API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationSubTypePerformOverviewScan API_AVAILABLE(macos(10.6));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationSubTypeDocumentLoaded API_AVAILABLE(macos(10.6));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationSubTypeDocumentNotLoaded API_AVAILABLE(macos(10.6));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationClassPTPStandard API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationClassPTPVendor API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICANotificationClassProprietary API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropUndefined API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropBatteryLevel API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropFunctionalMode API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropImageSize API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropCompressionSetting API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropWhiteBalance API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropRGBGain API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropFNumber API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropFocalLength API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropFocusDistance API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropFocusMode API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropExposureMeteringMode API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropFlashMode API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropExposureTime API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropExposureProgramMode API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropExposureIndex API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropExposureBiasCompensation API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropDateTime API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropCaptureDelay API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropStillCaptureMode API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropContrast API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropSharpness API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropDigitalZoom API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropEffectMode API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropBurstNumber API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropBurstInterval API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropTimelapseNumber API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropTimelapseInterval API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropFocusMeteringMode API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropUploadURL API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropArtist API_AVAILABLE(macos(10.5));
API_UNAVAILABLE(ios) extern const CFStringRef kICADevicePropCopyrightInfo API_AVAILABLE(macos(10.5));

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICARegisterForEventNotificationPB {
    ICAHeader header API_UNAVAILABLE(ios);
    ICAObject objectOfInterest API_UNAVAILABLE(ios);
    CFArrayRef eventsOfInterest API_UNAVAILABLE(ios);
    ICANotification notificationProc API_UNAVAILABLE(ios);
    CFDictionaryRef options API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICARegisterForEventNotificationPB ICARegisterForEventNotificationPB API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern ICAError ICARegisterForEventNotification(ICARegisterForEventNotificationPB *params, ICACompletion completionProc) API_DEPRECATED("No longer supported.", macos(10.5, 10.7));

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICASendNotificationPB {
    ICAHeader header API_UNAVAILABLE(ios);
    CFMutableDictionaryRef notificationDictionary API_UNAVAILABLE(ios);
    UInt32 replyCode API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICASendNotificationPB ICASendNotificationPB API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern ICAError ICASendNotification(ICASendNotificationPB *pb) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
API_UNAVAILABLE(ios) extern ICAError ICASendNotificationAndWaitForReply(ICASendNotificationPB *pb) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICAGetDeviceListPB {
    ICAHeader header API_UNAVAILABLE(ios);
    ICAObject object API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICAGetDeviceListPB ICAGetDeviceListPB API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern ICAError ICAGetDeviceList(ICAGetDeviceListPB *pb, ICACompletion completion) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICACopyObjectPropertyDictionaryPB {
    ICAHeader header API_UNAVAILABLE(ios);
    ICAObject object API_UNAVAILABLE(ios);
    CFDictionaryRef *theDict API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICACopyObjectPropertyDictionaryPB ICACopyObjectPropertyDictionaryPB API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern ICAError ICACopyObjectPropertyDictionary(ICACopyObjectPropertyDictionaryPB *pb, ICACompletion completion) API_DEPRECATED("No longer supported.", macos(10.1, 10.7));

enum API_UNAVAILABLE(ios) {
    kICAThumbnailFormatJPEG API_UNAVAILABLE(ios) = 'jpeg',
    kICAThumbnailFormatTIFF API_UNAVAILABLE(ios) = 'tiff',
    kICAThumbnailFormatPNG API_UNAVAILABLE(ios) = 'png '
};

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICACopyObjectThumbnailPB {
    ICAHeader header API_UNAVAILABLE(ios);
    ICAObject object API_UNAVAILABLE(ios);
    OSType thumbnailFormat API_UNAVAILABLE(ios);
    CFDataRef *thumbnailData API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICACopyObjectThumbnailPB ICACopyObjectThumbnailPB API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern ICAError ICACopyObjectThumbnail(ICACopyObjectThumbnailPB *pb, ICACompletion completion) API_DEPRECATED("No longer supported.", macos(10.3, 10.7));

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICACopyObjectDataPB {
    ICAHeader header API_UNAVAILABLE(ios);
    ICAObject object API_UNAVAILABLE(ios);
    size_t startByte API_UNAVAILABLE(ios);
    size_t requestedSize API_UNAVAILABLE(ios);
    CFDataRef *data API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICACopyObjectDataPB ICACopyObjectDataPB API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern ICAError ICACopyObjectData(ICACopyObjectDataPB *params, ICACompletion completionProc) API_DEPRECATED("No longer supported.", macos(10.5, 10.7));

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICAMessage {
    OSType messageType API_UNAVAILABLE(ios);
    UInt32 startByte API_UNAVAILABLE(ios);
    void *dataPtr API_UNAVAILABLE(ios);
    UInt32 dataSize API_UNAVAILABLE(ios);
    OSType dataType API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICAMessage ICAMessage API_UNAVAILABLE(ios);

enum API_UNAVAILABLE(ios) {
    kICAMessageConnect API_UNAVAILABLE(ios) = 'open',
    kICAMessageDisconnect API_UNAVAILABLE(ios) = 'clos',
    kICAMessageReset API_UNAVAILABLE(ios) = 'rese',
    kICAMessageCheckDevice API_UNAVAILABLE(ios) = 'chkd',
    kICAMessageCameraReadClock API_UNAVAILABLE(ios) = 'rclk',
    kICAMessageGetLastButtonPressed API_UNAVAILABLE(ios) = 0x62746e3f,
    kICAMessageGetEventData API_UNAVAILABLE(ios) = 'mged',
    kICAMessageDeviceYield API_UNAVAILABLE(ios) = 'yiel',
    kICAMessageCameraPassThrough API_UNAVAILABLE(ios) = 'pass',
    kICAMessageScannerOverviewSelectionChanged API_UNAVAILABLE(ios) = 'area'
};

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICAObjectSendMessagePB {
    ICAHeader header API_UNAVAILABLE(ios);
    ICAObject object API_UNAVAILABLE(ios);
    ICAMessage message API_UNAVAILABLE(ios);
    UInt32 result API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICAObjectSendMessagePB ICAObjectSendMessagePB API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern ICAError ICAObjectSendMessage(ICAObjectSendMessagePB *pb, ICACompletion completion) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

enum API_UNAVAILABLE(ios) {
    kDeleteAfterDownload API_UNAVAILABLE(ios) = 1,
    kCreateCustomIcon API_UNAVAILABLE(ios) = 2,
    kAddMetaDataToFinderComment API_UNAVAILABLE(ios) = 4,
    kAdjustCreationDate API_UNAVAILABLE(ios) = 8,
    kSetFileTypeAndCreator API_UNAVAILABLE(ios) = 16,
    kRotateImage API_UNAVAILABLE(ios) = 64,
    kDontEmbedColorSyncProfile API_UNAVAILABLE(ios) = 128
};

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICADownloadFilePB {
    ICAHeader header API_UNAVAILABLE(ios);
    ICAObject object API_UNAVAILABLE(ios);
    FSRef *dirFSRef API_UNAVAILABLE(ios);
    UInt32 flags API_UNAVAILABLE(ios);
    OSType fileType API_UNAVAILABLE(ios);
    OSType fileCreator API_UNAVAILABLE(ios);
    Fixed rotationAngle API_UNAVAILABLE(ios);
    FSRef *fileFSRef API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICADownloadFilePB ICADownloadFilePB __attribute__((deprecated("No longer supported."))) API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern ICAError ICADownloadFile(ICADownloadFilePB *pb, ICACompletion completion) API_DEPRECATED("No longer supported.", macos(10.1, 10.7));

enum API_UNAVAILABLE(ios) {
    kICAUploadFileAsIs API_UNAVAILABLE(ios) = 0,
    kICAUploadFileScaleToFit API_UNAVAILABLE(ios) = 1
};

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICAUploadFilePB {
    ICAHeader header API_UNAVAILABLE(ios);
    ICAObject parentObject API_UNAVAILABLE(ios);
    FSRef *fileFSRef API_UNAVAILABLE(ios);
    UInt32 flags API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICAUploadFilePB ICAUploadFilePB __attribute__((deprecated("No longer supported."))) API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern ICAError ICAUploadFile(ICAUploadFilePB *pb, ICACompletion completion) API_DEPRECATED("No longer supported.", macos(10.4, 10.7));

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICALoadDeviceModulePB {
    ICAHeader header API_UNAVAILABLE(ios);
    CFDictionaryRef paramDictionary API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICALoadDeviceModulePB ICALoadDeviceModulePB API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern ICAError ICALoadDeviceModule(ICALoadDeviceModulePB *pb, ICACompletion completion) API_DEPRECATED("No longer supported.", macos(10.4, 10.7));

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICAUnloadDeviceModulePB {
    ICAHeader header API_UNAVAILABLE(ios);
    ICAObject deviceObject API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICAUnloadDeviceModulePB ICAUnloadDeviceModulePB API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern ICAError ICAUnloadDeviceModule(ICAUnloadDeviceModulePB *pb, ICACompletion completion) API_DEPRECATED("No longer supported.", macos(10.4, 10.7));

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICAOpenSessionPB {
    ICAHeader header API_UNAVAILABLE(ios);
    ICAObject deviceObject API_UNAVAILABLE(ios);
    ICASessionID sessionID API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICAOpenSessionPB ICAOpenSessionPB API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern ICAError ICAOpenSession(ICAOpenSessionPB *pb, ICACompletion completion) API_DEPRECATED("No longer supported.", macos(10.4, 10.7));

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICACloseSessionPB {
    ICAHeader header API_UNAVAILABLE(ios);
    ICASessionID sessionID API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICACloseSessionPB ICACloseSessionPB API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern ICAError ICACloseSession(ICACloseSessionPB *pb, ICACompletion completion) API_DEPRECATED("No longer supported.", macos(10.4, 10.7));

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICAScannerOpenSessionPB {
    ICAHeader header API_UNAVAILABLE(ios);
    ICAObject object API_UNAVAILABLE(ios);
    ICAScannerSessionID sessionID API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICAScannerOpenSessionPB ICAScannerOpenSessionPB API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern ICAError ICAScannerOpenSession(ICAScannerOpenSessionPB *pb, ICACompletion completion) API_DEPRECATED("No longer supported.", macos(10.2, 10.7));

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICAScannerCloseSessionPB {
    ICAHeader header API_UNAVAILABLE(ios);
    ICAScannerSessionID sessionID API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICAScannerCloseSessionPB ICAScannerCloseSessionPB API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern ICAError ICAScannerCloseSession(ICAScannerCloseSessionPB *pb, ICACompletion completion) API_DEPRECATED("No longer supported.", macos(10.2, 10.7));

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICAScannerInitializePB {
    ICAHeader header API_UNAVAILABLE(ios);
    ICAScannerSessionID sessionID API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICAScannerInitializePB ICAScannerInitializePB API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern ICAError ICAScannerInitialize(ICAScannerInitializePB *pb, ICACompletion completion) API_DEPRECATED("No longer supported.", macos(10.2, 10.7));

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICAScannerGetParametersPB {
    ICAHeader header API_UNAVAILABLE(ios);
    ICAScannerSessionID sessionID API_UNAVAILABLE(ios);
    CFMutableDictionaryRef theDict API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICAScannerGetParametersPB ICAScannerGetParametersPB API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern ICAError ICAScannerGetParameters(ICAScannerGetParametersPB *pb, ICACompletion completion) API_DEPRECATED("No longer supported.", macos(10.2, 10.7));

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICAScannerSetParametersPB {
    ICAHeader header API_UNAVAILABLE(ios);
    ICAScannerSessionID sessionID API_UNAVAILABLE(ios);
    CFMutableDictionaryRef theDict API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICAScannerSetParametersPB ICAScannerSetParametersPB API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern ICAError ICAScannerSetParameters(ICAScannerSetParametersPB *pb, ICACompletion completion) API_DEPRECATED("No longer supported.", macos(10.2, 10.7));

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICAScannerStatusPB {
    ICAHeader header API_UNAVAILABLE(ios);
    ICAScannerSessionID sessionID API_UNAVAILABLE(ios);
    UInt32 status API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICAScannerStatusPB ICAScannerStatusPB API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern ICAError ICAScannerStatus(ICAScannerStatusPB *pb, ICACompletion completion) API_DEPRECATED("No longer supported.", macos(10.2, 10.7));

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICAScannerStartPB {
    ICAHeader header API_UNAVAILABLE(ios);
    ICAScannerSessionID sessionID API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICAScannerStartPB ICAScannerStartPB API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern ICAError ICAScannerStart(ICAScannerStartPB *pb, ICACompletion completion) API_DEPRECATED("No longer supported.", macos(10.2, 10.7));

#ifdef __cplusplus
}
#endif
