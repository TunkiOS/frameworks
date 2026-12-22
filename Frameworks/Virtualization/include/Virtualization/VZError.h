#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const NSErrorDomain VZErrorDomain API_AVAILABLE(macos(11.0));
enum VZErrorCode : NSInteger;
typedef enum VZErrorCode VZErrorCode;

enum __attribute__((ns_error_domain(VZErrorDomain))) API_AVAILABLE(macos(11.0)) VZErrorCode : NSInteger {
    VZErrorInternal __attribute__((swift_name("internalError"))) = 1,
    VZErrorInvalidVirtualMachineConfiguration = 2,
    VZErrorInvalidVirtualMachineState = 3,
    VZErrorInvalidVirtualMachineStateTransition = 4,
    VZErrorInvalidDiskImage = 5,
    VZErrorVirtualMachineLimitExceeded API_AVAILABLE(macos(12.0)) = 6,
    VZErrorNetworkError API_AVAILABLE(macos(13.0)) = 7,
    VZErrorOutOfDiskSpace API_AVAILABLE(macos(13.0)) = 8,
    VZErrorOperationCancelled API_AVAILABLE(macos(13.0)) = 9,
    VZErrorNotSupported API_AVAILABLE(macos(13.0)) = 10,
    VZErrorSave API_AVAILABLE(macos(14.0)) = 11,
    VZErrorRestore API_AVAILABLE(macos(14.0)) = 12,
    VZErrorRestoreImageCatalogLoadFailed API_AVAILABLE(macos(13.0)) = 10001,
    VZErrorInvalidRestoreImageCatalog API_AVAILABLE(macos(13.0)) = 10002,
    VZErrorNoSupportedRestoreImagesInCatalog API_AVAILABLE(macos(13.0)) = 10003,
    VZErrorRestoreImageLoadFailed API_AVAILABLE(macos(13.0)) = 10004,
    VZErrorInvalidRestoreImage API_AVAILABLE(macos(13.0)) = 10005,
    VZErrorInstallationRequiresUpdate API_AVAILABLE(macos(13.0)) = 10006,
    VZErrorInstallationFailed API_AVAILABLE(macos(13.0)) = 10007,
    VZErrorNetworkBlockDeviceNegotiationFailed API_AVAILABLE(macos(14.0)) = 20001,
    VZErrorNetworkBlockDeviceDisconnected API_AVAILABLE(macos(14.0)) = 20002,
    VZErrorUSBControllerNotFound API_AVAILABLE(macos(15.0)) = 30001,
    VZErrorDeviceAlreadyAttached API_AVAILABLE(macos(15.0)) = 30002,
    VZErrorDeviceInitializationFailure API_AVAILABLE(macos(15.0)) = 30003,
    VZErrorDeviceNotFound API_AVAILABLE(macos(15.0)) = 30004,
    VZErrorGuestProvisioningInvalidFullName API_AVAILABLE(macos(27.0)) = 40001,
    VZErrorGuestProvisioningInvalidUsername API_AVAILABLE(macos(27.0)) = 40002,
    VZErrorGuestProvisioningInvalidPassword API_AVAILABLE(macos(27.0)) = 40003,
    VZErrorEFISecureBootEnrollmentFailed API_AVAILABLE(macos(27.0)) = 50001,
    VZErrorEFIVariableInaccessible API_AVAILABLE(macos(27.0)) = 50002
};

#ifdef __cplusplus
}
#endif
