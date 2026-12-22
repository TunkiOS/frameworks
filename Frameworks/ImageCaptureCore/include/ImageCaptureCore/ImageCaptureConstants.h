#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ImageCaptureCore/ImageCapturePlatform.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The mode of a run loop in which this framework waits.
__attribute__((visibility("default"))) extern NSString *const ICRunLoopMode API_DEPRECATED("No longer supported.", macos(10.4, 10.15)) API_UNAVAILABLE(ios);
/// The domain of this framework's errors.
extern const NSErrorDomain ICErrorDomain API_AVAILABLE(macos(10.15), ios(13.0));
enum __attribute__((enum_extensibility(open))) ICEXIFOrientationType : NSUInteger;
typedef enum ICEXIFOrientationType ICEXIFOrientationType;

/// How an image is turned or mirrored.
enum ICEXIFOrientationType : NSUInteger {
    /// Not at all.
    ICEXIFOrientation1 = 1,
    /// Mirrored across.
    ICEXIFOrientation2 = 2,
    /// Turned by 180 degrees.
    ICEXIFOrientation3 = 3,
    /// Mirrored down.
    ICEXIFOrientation4 = 4,
    /// Mirrored across, and turned by 90 degrees counterclockwise.
    ICEXIFOrientation5 = 5,
    /// Turned by 90 degrees clockwise.
    ICEXIFOrientation6 = 6,
    /// Mirrored across, and turned by 90 degrees clockwise.
    ICEXIFOrientation7 = 7,
    /// Turned by 90 degrees counterclockwise.
    ICEXIFOrientation8 = 8
};

/// Where the numbers of errors start.
typedef enum __attribute__((enum_extensibility(open))) : NSInteger {
    /// Where those about thumbnails start.
    ICReturnCodeThumbnailOffset = -21000,
    /// Where those about metadata start.
    ICReturnCodeMetadataOffset = -21050,
    /// Where those about fetching files start.
    ICReturnCodeDownloadOffset = -21100,
    /// Where those about deleting files start.
    ICReturnCodeDeleteOffset = -21150,
    /// Where those about ExFAT disks start.
    ICReturnCodeExFATOffset = -21200,
    /// Where those about PTP start.
    ICReturnCodePTPOffset = -21250,
    /// Where those about the system start.
    ICReturnCodeSystemOffset = -21300,
    /// Where those about devices start.
    ICReturnCodeDeviceOffset = -21350,
    /// Where those about connections start.
    ICReturnCodeDeviceConnection = -21400,
    /// Where those about files on devices start.
    ICReturnCodeObjectOffset = -21450
} ICReturnCodeOffset;
enum ICReturnThumbnailErrorCode : NSInteger;
typedef enum ICReturnThumbnailErrorCode ICReturnThumbnailErrorCode;

/// Why there is no thumbnail.
enum __attribute__((ns_error_domain(ICErrorDomain))) ICReturnThumbnailErrorCode : NSInteger {
    /// There is no thumbnail.
    ICReturnThumbnailNotAvailable = -21000,
    /// It was asked for already.
    ICReturnThumbnailAlreadyFetching = -20999,
    /// It was cancelled.
    ICReturnThumbnailCanceled = -20098,
    /// It can't be read.
    ICReturnThumbnailInvalid = -20097
};
enum ICReturnMetadataErrorCode : NSInteger;
typedef enum ICReturnMetadataErrorCode ICReturnMetadataErrorCode;

/// Why there is no metadata.
enum __attribute__((ns_error_domain(ICErrorDomain))) ICReturnMetadataErrorCode : NSInteger {
    /// There is no metadata.
    ICReturnMetadataNotAvailable = -20150,
    /// It was asked for already.
    ICReturnMetadataAlreadyFetching = -20149,
    /// It was cancelled.
    ICReturnMetadataCanceled = -20148,
    /// It can't be read.
    ICReturnMetadataInvalid = -20147
};
enum ICReturnConnectionErrorCode : NSInteger;
typedef enum ICReturnConnectionErrorCode ICReturnConnectionErrorCode;

/// What is wrong with a connection.
enum __attribute__((ns_error_domain(ICErrorDomain))) ICReturnConnectionErrorCode : NSInteger {
    /// The driver has ended.
    ICReturnConnectionDriverExited = -21350,
    /// The device was closed all of a sudden.
    ICReturnConnectionClosedSessionSuddenly = -21349,
    /// The device was removed all of a sudden.
    ICReturnConnectionEjectedSuddenly = -21348,
    /// The device is open already.
    ICReturnConnectionSessionAlreadyOpen = -21347,
    /// The device can't be ejected.
    ICReturnConnectionEjectFailed = -21346,
    /// There is no connection.
    ICReturnConnectionFailedToOpen = -21345,
    /// The device can't be opened.
    ICReturnConnectionFailedToOpenDevice = -21344,
    /// The program may not open the device.
    ICReturnConnectionNotAuthorizedToOpenDevice = -21343
};
enum ICReturnPTPDeviceErrorCode : NSInteger;
typedef enum ICReturnPTPDeviceErrorCode ICReturnPTPDeviceErrorCode;

/// What is wrong with a PTP command.
enum __attribute__((ns_error_domain(ICErrorDomain))) ICReturnPTPDeviceErrorCode : NSInteger {
    /// It couldn't be sent.
    ICReturnPTPFailedToSendCommand = -21250,
    /// The program may not send it.
    ICReturnPTPNotAuthorizedToSendCommand = -21249
};
enum ICReturnDownloadErrorCode : NSInteger;
typedef enum ICReturnDownloadErrorCode ICReturnDownloadErrorCode;

/// Why a file can't be fetched.
enum __attribute__((ns_error_domain(ICErrorDomain))) ICReturnDownloadErrorCode : NSInteger {
    /// The folder can't be used.
    ICReturnDownloadPathInvalid = -21100,
    /// The file can't be written.
    ICReturnDownloadFileWritable = -21099
};
enum ICLegacyReturnCode : NSInteger;
typedef enum ICLegacyReturnCode ICLegacyReturnCode;

/// Errors of the older framework that this one replaced.
enum __attribute__((ns_error_domain(ICErrorDomain))) ICLegacyReturnCode : NSInteger {
    /// The device doesn't answer.
    ICLegacyReturnCodeCommunicationErr = -9900,
    /// There is no such device.
    ICLegacyReturnCodeDeviceNotFoundErr = -9901,
    /// The device isn't open.
    ICLegacyReturnCodeDeviceNotOpenErr = -9902,
    /// The file can't be read.
    ICLegacyReturnCodeFileCorruptedErr = -9903,
    /// It isn't done yet.
    ICLegacyReturnCodeIOPendingErr = -9904,
    /// There is no such object.
    ICLegacyReturnCodeInvalidObjectErr = -9905,
    /// There is no such property.
    ICLegacyReturnCodeInvalidPropertyErr = -9906,
    /// The number is too high.
    ICLegacyReturnCodeIndexOutOfRangeErr = -9907,
    /// There is no property of this type.
    ICLegacyReturnCodePropertyTypeNotFoundErr = -9908,
    /// The device can't be let go of.
    ICLegacyReturnCodeCannotYieldDevice = -9909,
    /// There is no data of this type.
    ICLegacyReturnCodeDataTypeNotFoundErr = -9910,
    /// The device has no memory left.
    ICLegacyReturnCodeDeviceMemoryAllocationErr = -9911,
    /// Something is wrong in the device.
    ICLegacyReturnCodeDeviceInternalErr = -9912,
    /// The device doesn't take an argument.
    ICLegacyReturnCodeDeviceInvalidParamErr = -9913,
    /// The device is open already.
    ICLegacyReturnCodeDeviceAlreadyOpenErr = -9914,
    /// There is no device at this place on USB.
    ICLegacyReturnCodeDeviceLocationIDNotFoundErr = -9915,
    /// There is no device with this number on FireWire.
    ICLegacyReturnCodeDeviceGUIDNotFoundErr = -9916,
    /// There is no device with this path.
    ICLegacyReturnCodeDeviceIOServicePathNotFoundErr = -9917,
    /// The device can't be used.
    ICLegacyReturnCodeDeviceUnsupportedErr = -9918,
    /// Something is wrong in the framework.
    ICLegacyReturnCodeFrameworkInternalErr = -9919,
    /// Something is wrong in the driver.
    ICLegacyReturnCodeExtensionInternalErr = -9920,
    /// The session isn't open.
    ICLegacyReturnCodeInvalidSessionErr = -9921
};
enum ICReturnCode : NSInteger;
typedef enum ICReturnCode ICReturnCode;

/// What went wrong.
enum __attribute__((ns_error_domain(ICErrorDomain))) ICReturnCode : NSInteger {
    /// Nothing.
    ICReturnSuccess = 0,
    /// An argument makes no sense.
    ICReturnInvalidParam = -9922,
    /// The device took too long.
    ICReturnCommunicationTimedOut = -9923,
    /// The scan was cancelled.
    ICReturnScanOperationCanceled = -9924,
    /// Someone at this computer uses the scanner.
    ICReturnScannerInUseByLocalUser = -9925,
    /// Someone at another computer uses the scanner.
    ICReturnScannerInUseByRemoteUser = -9926,
    /// The device couldn't be opened.
    ICReturnDeviceFailedToOpenSession = -9927,
    /// The device couldn't be closed.
    ICReturnDeviceFailedToCloseSession = -9928,
    /// The part of the scanner can't be used.
    ICReturnScannerFailedToSelectFunctionalUnit = -9929,
    /// The overview couldn't be scanned.
    ICReturnScannerFailedToCompleteOverviewScan = -9930,
    /// The scan failed.
    ICReturnScannerFailedToCompleteScan = -9931,
    /// The scanner told of itself without being asked.
    ICReturnReceivedUnsolicitedScannerStatusInfo = -9932,
    /// The scanner told of an error without being asked.
    ICReturnReceivedUnsolicitedScannerErrorInfo = -9933,
    /// The file couldn't be fetched.
    ICReturnDownloadFailed = -9934,
    /// The file couldn't be sent.
    ICReturnUploadFailed = -9935,
    /// The PTP command failed.
    ICReturnFailedToCompletePassThroughCommand = -9936,
    /// Fetching was cancelled.
    ICReturnDownloadCanceled = -9937,
    /// The camera doesn't let programs take pictures.
    ICReturnFailedToEnabeTethering = -9938,
    /// The camera still lets programs take pictures.
    ICReturnFailedToDisabeTethering = -9939,
    /// The message to the driver failed.
    ICReturnFailedToCompleteSendMessageRequest = -9940,
    /// Some files couldn't be deleted.
    ICReturnDeleteFilesFailed = -9941,
    /// Deleting was cancelled.
    ICReturnDeleteFilesCanceled = -9942,
    /// The device is locked.
    ICReturnDeviceIsPasscodeLocked = -9943,
    /// The picture couldn't be taken.
    ICReturnDeviceFailedToTakePicture = -9944,
    /// The device needs software that isn't here.
    ICReturnDeviceSoftwareNotInstalled = -9945,
    /// The device's software is being installed.
    ICReturnDeviceSoftwareIsBeingInstalled = -9946,
    /// The device's software was installed.
    ICReturnDeviceSoftwareInstallationCompleted = -9947,
    /// Installing the device's software was cancelled.
    ICReturnDeviceSoftwareInstallationCanceled = -9948,
    /// The device's software couldn't be installed.
    ICReturnDeviceSoftwareInstallationFailed = -9949,
    /// There is no software for the device.
    ICReturnDeviceSoftwareNotAvailable = -9950,
    /// The device doesn't trust this computer.
    ICReturnDeviceCouldNotPair = -9951,
    /// The device still trusts this computer.
    ICReturnDeviceCouldNotUnpair = -9952,
    /// The device wants a name and password.
    ICReturnDeviceNeedsCredentials = -9953,
    /// The device is still listing its files.
    ICReturnDeviceIsBusyEnumerating = -9954,
    /// The device couldn't do it.
    ICReturnDeviceCommandGeneralFailure = -9955,
    /// The device stopped before everything was here.
    ICReturnDeviceFailedToCompleteTransfer = -9956,
    /// The device sent nothing.
    ICReturnDeviceFailedToSendData = -9957,
    /// The device isn't open.
    ICReturnSessionNotOpened = -9958,
    /// The disk can't be read.
    ICReturnExFATVolumeInvalid = 21200,
    /// There were several errors, which are in a dictionary.
    ICReturnMultiErrorDictionary = -30000
};
enum ICReturnObjectErrorCode : NSInteger;
typedef enum ICReturnObjectErrorCode ICReturnObjectErrorCode;

/// What is wrong with a file on a device.
enum __attribute__((ns_error_domain(ICErrorDomain))) ICReturnObjectErrorCode : NSInteger {
    /// It isn't there.
    ICReturnCodeObjectDoesNotExist = -21450,
    /// It isn't that long.
    ICReturnCodeObjectDataOffsetInvalid = -21449,
    /// It can't be read.
    ICReturnCodeObjectCouldNotBeRead = -21448,
    /// There is nothing in it.
    ICReturnCodeObjectDataEmpty = -21447,
    /// That is too much at once.
    ICReturnCodeObjectDataRequestTooLarge = -21446
};

#define ICReturnDeviceIsAccessRestrictedAppleDevice ICReturnDeviceIsPasscodeLocked
#define ICReturnFailedToEnableTethering ICReturnFailedToEnabeTethering
#define ICReturnFailedToDisableTethering ICReturnFailedToDisabeTethering

#ifdef __cplusplus
}
#endif
