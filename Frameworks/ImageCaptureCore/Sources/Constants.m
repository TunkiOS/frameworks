// The constants ImageCaptureCore exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <ImageCaptureCore/ImageCaptureCore.h>

// The frameworks the headers build on.
#if TARGET_OS_OSX
__asm__(".linker_option \"-framework\", \"Cocoa\"");
#endif
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

const ICDeviceCapability _Nonnull ICCameraDeviceCanAcceptPTPCommands = @"ICCameraDeviceCanAcceptPTPCommands";
const ICDeviceCapability _Nonnull ICCameraDeviceCanDeleteAllFiles = @"ICCameraDeviceCanDeleteAllFiles";
const ICDeviceCapability _Nonnull ICCameraDeviceCanDeleteOneFile = @"ICCameraDeviceCanDeleteOneFile";
const ICDeviceCapability _Nonnull ICCameraDeviceCanReceiveFile = @"ICCameraDeviceCanReceiveFile";
const ICDeviceCapability _Nonnull ICCameraDeviceCanSyncClock = @"ICCameraDeviceCanSyncClock";
const ICDeviceCapability _Nonnull ICCameraDeviceCanTakePicture = @"ICCameraDeviceCanTakePicture";
const ICDeviceCapability _Nonnull ICCameraDeviceCanTakePictureUsingShutterReleaseOnCamera = @"ICCameraDeviceCanTakePictureUsingShutterReleaseOnCamera";
const ICDeviceCapability _Nonnull ICCameraDeviceSupportsHEIF = @"ICCameraDeviceSupportsHEIF";
const ICDownloadOption _Nonnull ICDeleteAfterSuccessfulDownload = @"ICDeleteAfterSuccessfulDownload";
const ICDeleteResult _Nonnull ICDeleteCanceled = @"ICDeleteCanceled";
const ICDeleteError _Nonnull ICDeleteErrorCanceled = @"ICDeleteErrorCanceled";
const ICDeleteError _Nonnull ICDeleteErrorDeviceMissing = @"ICDeleteErrorDeviceMissing";
const ICDeleteError _Nonnull ICDeleteErrorFileMissing = @"ICDeleteErrorFileMissing";
const ICDeleteError _Nonnull ICDeleteErrorReadOnly = @"ICDeleteErrorReadOnly";
const ICDeleteResult _Nonnull ICDeleteFailed = @"ICDeleteFailed";
const ICDeleteResult _Nonnull ICDeleteSuccessful = @"ICDeleteSuccessful";
const ICDeviceCapability _Nonnull ICDeviceCanEjectOrDisconnect = @"ICDeviceCanEjectOrDisconnect";
const ICDeviceLocationOptions _Nonnull ICDeviceLocationDescriptionBluetooth = @"ICDeviceLocationDescriptionBluetooth";
const ICDeviceLocationOptions _Nonnull ICDeviceLocationDescriptionFireWire = @"ICDeviceLocationDescriptionFireWire";
const ICDeviceLocationOptions _Nonnull ICDeviceLocationDescriptionMassStorage = @"ICDeviceLocationDescriptionMassStorage";
const ICDeviceLocationOptions _Nonnull ICDeviceLocationDescriptionUSB = @"ICDeviceLocationDescriptionUSB";
const ICDownloadOption _Nonnull ICDownloadSidecarFiles = @"ICDownloadSidecarFiles";
const ICDownloadOption _Nonnull ICDownloadsDirectoryURL = @"ICDownloadsDirectoryURL";
const ICSessionOptions _Nonnull ICEnumerationChronologicalOrder = @"ICEnumerationChronologicalOrder";
const NSErrorDomain ICErrorDomain = @"com.apple.ImageCaptureCore";
const ICCameraItemThumbnailOption _Nonnull ICImageSourceShouldCache = @"kCGImageSourceShouldCache";
const ICCameraItemThumbnailOption _Nonnull ICImageSourceThumbnailMaxPixelSize = @"kCGImageSourceThumbnailMaxPixelSize";
const ICDownloadOption _Nonnull ICOverwrite = @"ICOverwrite";
const ICDownloadOption _Nonnull ICSaveAsFilename = @"ICSaveAsFilename";
const ICDownloadOption _Nonnull ICSavedAncillaryFiles = @"ICSavedAncillaryFiles";
const ICDownloadOption _Nonnull ICSavedFilename = @"ICSavedFilename";
const ICDeviceStatus _Nonnull ICStatusNotificationKey = @"ICStatusNotificationKey";
const ICDeviceTransport _Nonnull ICTransportTypeMassStorage = @"ICTransportTypeMassStorage";
const ICDeviceTransport _Nonnull ICTransportTypeProximity = @"ICTransportTypeProximity";
const ICDeviceTransport _Nonnull ICTransportTypeTCPIP = @"ICTransportTypeTCPIP";
const ICDeviceTransport _Nonnull ICTransportTypeUSB = @"ICTransportTypeUSB";
const ICDownloadOption _Nonnull ICTruncateAfterSuccessfulDownload = @"ICTruncateAfterSuccessfulDownload";

// Only iOS declares these. The Mac's library has these values for them on macOS 27.0.
#if !TARGET_OS_OSX
const ICAuthorizationStatus ICAuthorizationStatusAuthorized = @"ICAuthorizationStatusAuthorized";
const ICAuthorizationStatus ICAuthorizationStatusDenied = @"ICAuthorizationStatusDenied";
const ICAuthorizationStatus ICAuthorizationStatusNotDetermined = @"ICAuthorizationStatusNotDetermined";
const ICAuthorizationStatus ICAuthorizationStatusRestricted = @"ICAuthorizationStatusRestricted";
const ICDeviceTransport ICTransportTypeExFAT = @"ICTransportTypeExFAT";
#else
NSString *const ICButtonTypeCopy = @"ICButtonTypeCopy";
NSString *const ICButtonTypeMail = @"ICButtonTypeMail";
NSString *const ICButtonTypePrint = @"ICButtonTypePrint";
NSString *const ICButtonTypeScan = @"ICButtonTypeScan";
NSString *const ICButtonTypeTransfer = @"ICButtonTypeTransfer";
NSString *const ICButtonTypeWeb = @"ICButtonTypeWeb";
const ICDeviceStatus ICLocalizedStatusNotificationKey = @"ICLocalizedStatusNotificationKey";
NSString *const ICRunLoopMode = @"com.apple.ImageCaptureCore";
NSString *const ICScannerStatusRequestsOverviewScan = @"ICScannerStatusRequestsOverviewScan";
NSString *const ICScannerStatusWarmUpDone = @"ICScannerStatusWarmUpDone";
NSString *const ICScannerStatusWarmingUp = @"ICScannerStatusWarmingUp";
const ICDeviceStatus ICStatusCodeKey = @"ICStatusCodeKey";
const ICDeviceTransport ICTransportTypeBluetooth = @"ICTransportTypeBluetooth";
const ICDeviceTransport ICTransportTypeFireWire = @"ICTransportTypeFireWire";
#endif
