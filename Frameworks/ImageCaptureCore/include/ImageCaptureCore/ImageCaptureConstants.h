#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ImageCaptureCore/ImageCapturePlatform.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const ICRunLoopMode API_DEPRECATED("No longer supported.", macos(10.4, 10.15)) API_UNAVAILABLE(ios);
extern const NSErrorDomain ICErrorDomain API_AVAILABLE(macos(10.15), ios(13.0));
enum __attribute__((enum_extensibility(open))) ICEXIFOrientationType : NSUInteger;
typedef enum ICEXIFOrientationType ICEXIFOrientationType;

enum ICEXIFOrientationType : NSUInteger {
    ICEXIFOrientation1 = 1,
    ICEXIFOrientation2 = 2,
    ICEXIFOrientation3 = 3,
    ICEXIFOrientation4 = 4,
    ICEXIFOrientation5 = 5,
    ICEXIFOrientation6 = 6,
    ICEXIFOrientation7 = 7,
    ICEXIFOrientation8 = 8
};

typedef enum __attribute__((enum_extensibility(open))) : NSInteger {
    ICReturnCodeThumbnailOffset = -21000,
    ICReturnCodeMetadataOffset = -21050,
    ICReturnCodeDownloadOffset = -21100,
    ICReturnCodeDeleteOffset = -21150,
    ICReturnCodeExFATOffset = -21200,
    ICReturnCodePTPOffset = -21250,
    ICReturnCodeSystemOffset = -21300,
    ICReturnCodeDeviceOffset = -21350,
    ICReturnCodeDeviceConnection = -21400,
    ICReturnCodeObjectOffset = -21450
} ICReturnCodeOffset;
enum ICReturnThumbnailErrorCode : NSInteger;
typedef enum ICReturnThumbnailErrorCode ICReturnThumbnailErrorCode;

enum __attribute__((ns_error_domain(ICErrorDomain))) ICReturnThumbnailErrorCode : NSInteger {
    ICReturnThumbnailNotAvailable = -21000,
    ICReturnThumbnailAlreadyFetching = -20999,
    ICReturnThumbnailCanceled = -20098,
    ICReturnThumbnailInvalid = -20097
};
enum ICReturnMetadataErrorCode : NSInteger;
typedef enum ICReturnMetadataErrorCode ICReturnMetadataErrorCode;

enum __attribute__((ns_error_domain(ICErrorDomain))) ICReturnMetadataErrorCode : NSInteger {
    ICReturnMetadataNotAvailable = -20150,
    ICReturnMetadataAlreadyFetching = -20149,
    ICReturnMetadataCanceled = -20148,
    ICReturnMetadataInvalid = -20147
};
enum ICReturnConnectionErrorCode : NSInteger;
typedef enum ICReturnConnectionErrorCode ICReturnConnectionErrorCode;

enum __attribute__((ns_error_domain(ICErrorDomain))) ICReturnConnectionErrorCode : NSInteger {
    ICReturnConnectionDriverExited = -21350,
    ICReturnConnectionClosedSessionSuddenly = -21349,
    ICReturnConnectionEjectedSuddenly = -21348,
    ICReturnConnectionSessionAlreadyOpen = -21347,
    ICReturnConnectionEjectFailed = -21346,
    ICReturnConnectionFailedToOpen = -21345,
    ICReturnConnectionFailedToOpenDevice = -21344,
    ICReturnConnectionNotAuthorizedToOpenDevice = -21343
};
enum ICReturnPTPDeviceErrorCode : NSInteger;
typedef enum ICReturnPTPDeviceErrorCode ICReturnPTPDeviceErrorCode;

enum __attribute__((ns_error_domain(ICErrorDomain))) ICReturnPTPDeviceErrorCode : NSInteger {
    ICReturnPTPFailedToSendCommand = -21250,
    ICReturnPTPNotAuthorizedToSendCommand = -21249
};
enum ICReturnDownloadErrorCode : NSInteger;
typedef enum ICReturnDownloadErrorCode ICReturnDownloadErrorCode;

enum __attribute__((ns_error_domain(ICErrorDomain))) ICReturnDownloadErrorCode : NSInteger {
    ICReturnDownloadPathInvalid = -21100,
    ICReturnDownloadFileWritable = -21099
};
enum ICLegacyReturnCode : NSInteger;
typedef enum ICLegacyReturnCode ICLegacyReturnCode;

enum __attribute__((ns_error_domain(ICErrorDomain))) ICLegacyReturnCode : NSInteger {
    ICLegacyReturnCodeCommunicationErr = -9900,
    ICLegacyReturnCodeDeviceNotFoundErr = -9901,
    ICLegacyReturnCodeDeviceNotOpenErr = -9902,
    ICLegacyReturnCodeFileCorruptedErr = -9903,
    ICLegacyReturnCodeIOPendingErr = -9904,
    ICLegacyReturnCodeInvalidObjectErr = -9905,
    ICLegacyReturnCodeInvalidPropertyErr = -9906,
    ICLegacyReturnCodeIndexOutOfRangeErr = -9907,
    ICLegacyReturnCodePropertyTypeNotFoundErr = -9908,
    ICLegacyReturnCodeCannotYieldDevice = -9909,
    ICLegacyReturnCodeDataTypeNotFoundErr = -9910,
    ICLegacyReturnCodeDeviceMemoryAllocationErr = -9911,
    ICLegacyReturnCodeDeviceInternalErr = -9912,
    ICLegacyReturnCodeDeviceInvalidParamErr = -9913,
    ICLegacyReturnCodeDeviceAlreadyOpenErr = -9914,
    ICLegacyReturnCodeDeviceLocationIDNotFoundErr = -9915,
    ICLegacyReturnCodeDeviceGUIDNotFoundErr = -9916,
    ICLegacyReturnCodeDeviceIOServicePathNotFoundErr = -9917,
    ICLegacyReturnCodeDeviceUnsupportedErr = -9918,
    ICLegacyReturnCodeFrameworkInternalErr = -9919,
    ICLegacyReturnCodeExtensionInternalErr = -9920,
    ICLegacyReturnCodeInvalidSessionErr = -9921
};
enum ICReturnCode : NSInteger;
typedef enum ICReturnCode ICReturnCode;

enum __attribute__((ns_error_domain(ICErrorDomain))) ICReturnCode : NSInteger {
    ICReturnSuccess = 0,
    ICReturnInvalidParam = -9922,
    ICReturnCommunicationTimedOut = -9923,
    ICReturnScanOperationCanceled = -9924,
    ICReturnScannerInUseByLocalUser = -9925,
    ICReturnScannerInUseByRemoteUser = -9926,
    ICReturnDeviceFailedToOpenSession = -9927,
    ICReturnDeviceFailedToCloseSession = -9928,
    ICReturnScannerFailedToSelectFunctionalUnit = -9929,
    ICReturnScannerFailedToCompleteOverviewScan = -9930,
    ICReturnScannerFailedToCompleteScan = -9931,
    ICReturnReceivedUnsolicitedScannerStatusInfo = -9932,
    ICReturnReceivedUnsolicitedScannerErrorInfo = -9933,
    ICReturnDownloadFailed = -9934,
    ICReturnUploadFailed = -9935,
    ICReturnFailedToCompletePassThroughCommand = -9936,
    ICReturnDownloadCanceled = -9937,
    ICReturnFailedToEnabeTethering = -9938,
    ICReturnFailedToDisabeTethering = -9939,
    ICReturnFailedToCompleteSendMessageRequest = -9940,
    ICReturnDeleteFilesFailed = -9941,
    ICReturnDeleteFilesCanceled = -9942,
    ICReturnDeviceIsPasscodeLocked = -9943,
    ICReturnDeviceFailedToTakePicture = -9944,
    ICReturnDeviceSoftwareNotInstalled = -9945,
    ICReturnDeviceSoftwareIsBeingInstalled = -9946,
    ICReturnDeviceSoftwareInstallationCompleted = -9947,
    ICReturnDeviceSoftwareInstallationCanceled = -9948,
    ICReturnDeviceSoftwareInstallationFailed = -9949,
    ICReturnDeviceSoftwareNotAvailable = -9950,
    ICReturnDeviceCouldNotPair = -9951,
    ICReturnDeviceCouldNotUnpair = -9952,
    ICReturnDeviceNeedsCredentials = -9953,
    ICReturnDeviceIsBusyEnumerating = -9954,
    ICReturnDeviceCommandGeneralFailure = -9955,
    ICReturnDeviceFailedToCompleteTransfer = -9956,
    ICReturnDeviceFailedToSendData = -9957,
    ICReturnSessionNotOpened = -9958,
    ICReturnExFATVolumeInvalid = 21200,
    ICReturnMultiErrorDictionary = -30000
};
enum ICReturnObjectErrorCode : NSInteger;
typedef enum ICReturnObjectErrorCode ICReturnObjectErrorCode;

enum __attribute__((ns_error_domain(ICErrorDomain))) ICReturnObjectErrorCode : NSInteger {
    ICReturnCodeObjectDoesNotExist = -21450,
    ICReturnCodeObjectDataOffsetInvalid = -21449,
    ICReturnCodeObjectCouldNotBeRead = -21448,
    ICReturnCodeObjectDataEmpty = -21447,
    ICReturnCodeObjectDataRequestTooLarge = -21446
};

#define ICReturnDeviceIsAccessRestrictedAppleDevice ICReturnDeviceIsPasscodeLocked
#define ICReturnFailedToEnableTethering ICReturnFailedToEnabeTethering
#define ICReturnFailedToDisableTethering ICReturnFailedToDisabeTethering

#ifdef __cplusplus
}
#endif
