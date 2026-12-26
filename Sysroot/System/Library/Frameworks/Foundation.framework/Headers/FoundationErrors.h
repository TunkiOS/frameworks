/* The codes of NSCocoaErrorDomain, by what gives them. See "Foundation
 * Constants" and CocoaError.Code in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_FOUNDATIONERRORS_H
#define _SYSROOT_NS_FOUNDATIONERRORS_H

#include <Foundation/NSError.h>
#include <Foundation/NSObject.h>

NS_ERROR_ENUM(NSCocoaErrorDomain) {
    /* Files: any use of them, reading, writing, and volumes. */
    NSFileErrorMinimum = 0,
    NSFileErrorMaximum = 1023,
    NSFileNoSuchFileError = 4,
    NSFileLockingError = 255,
    NSFileReadUnknownError = 256,
    NSFileReadNoPermissionError = 257,
    NSFileReadInvalidFileNameError = 258,
    NSFileReadCorruptFileError = 259,
    NSFileReadNoSuchFileError = 260,
    NSFileReadInapplicableStringEncodingError = 261,
    NSFileReadUnsupportedSchemeError = 262,
    NSFileReadTooLargeError = 263,
    NSFileReadUnknownStringEncodingError = 264,
    NSFileWriteUnknownError = 512,
    NSFileWriteNoPermissionError = 513,
    NSFileWriteInvalidFileNameError = 514,
    NSFileWriteFileExistsError = 516,
    NSFileWriteInapplicableStringEncodingError = 517,
    NSFileWriteUnsupportedSchemeError = 518,
    NSFileWriteOutOfSpaceError = 640,
    NSFileWriteVolumeReadOnlyError = 642,
    NSFileManagerUnmountUnknownError = 768,
    NSFileManagerUnmountBusyError = 769,

    /* Key-value validation, and a formatter's refusal. */
    NSValidationErrorMinimum = 1024,
    NSValidationErrorMaximum = 2047,
    NSKeyValueValidationError = NSValidationErrorMinimum,
    NSFormattingErrorMinimum = 2048,
    NSFormattingErrorMaximum = 2559,
    NSFormattingError = NSFormattingErrorMinimum,

    /* The person stopped it, or the system does not have it. */
    NSUserCancelledError = 3072,
    NSFeatureUnsupportedError = 3328,

    /* Loading a bundle's code. */
    NSExecutableErrorMinimum = 3584,
    NSExecutableErrorMaximum = 3839,
    NSExecutableNotLoadableError = NSExecutableErrorMinimum,
    NSExecutableArchitectureMismatchError = 3585,
    NSExecutableRuntimeMismatchError = 3586,
    NSExecutableLoadError = 3587,
    NSExecutableLinkError = 3588,

    /* Property lists. */
    NSPropertyListErrorMinimum = 3840,
    NSPropertyListErrorMaximum = 4095,
    NSPropertyListReadCorruptError = NSPropertyListErrorMinimum,
    NSPropertyListReadUnknownVersionError = 3841,
    NSPropertyListReadStreamError = 3842,
    NSPropertyListWriteStreamError = 3851,
    NSPropertyListWriteInvalidError = 3852,

    /* Connections to another process. */
    NSXPCConnectionErrorMinimum = 4096,
    NSXPCConnectionErrorMaximum = 4224,
    NSXPCConnectionInterrupted = 4097,
    NSXPCConnectionInvalid = 4099,
    NSXPCConnectionReplyInvalid = 4101,

    /* Files in iCloud. */
    NSUbiquitousFileErrorMinimum = 4352,
    NSUbiquitousFileErrorMaximum = 4607,
    NSUbiquitousFileUnavailableError = 4353,
    NSUbiquitousFileNotUploadedDueToQuotaError = 4354,
    NSUbiquitousFileUbiquityServerNotAvailable = 4355,

    /* Activities continued on another device. */
    NSUserActivityErrorMinimum = 4608,
    NSUserActivityErrorMaximum = 4863,
    NSUserActivityHandoffFailedError = NSUserActivityErrorMinimum,
    NSUserActivityConnectionUnavailableError = 4609,
    NSUserActivityRemoteApplicationTimedOutError = 4610,
    NSUserActivityHandoffUserInfoTooLargeError = 4611,

    /* Archives. */
    NSCoderErrorMinimum = 4864,
    NSCoderErrorMaximum = 4991,
    NSCoderReadCorruptError = NSCoderErrorMinimum,
    NSCoderValueNotFoundError = 4865,
    NSCoderInvalidValueError = 4866,

    /* Compressed data. */
    NSCompressionErrorMinimum = 5376,
    NSCompressionErrorMaximum = 5503,
    NSCompressionFailedError = NSCompressionErrorMinimum,
    NSDecompressionFailedError = 5377
};

#endif
