#pragma once
#include <os/availability.h>
#import <ImageCaptureCore/ImageCapturePlatform.h>
#import <ImageCaptureCore/ICCameraItem.h>
#import <ImageCaptureCore/ICDevice.h>
#import <CoreGraphics/CoreGraphics.h>

@class ICCameraFile;
@protocol ICCameraDeviceDownloadDelegate;

#ifdef __cplusplus
extern "C" {
#endif

/// The camera takes pictures when a program asks.
__attribute__((visibility("default"))) extern const ICDeviceCapability _Nonnull ICCameraDeviceCanTakePicture API_AVAILABLE(macos(10.4), ios(13.0));
/// The camera tells of pictures that are taken with its button.
__attribute__((visibility("default"))) extern const ICDeviceCapability _Nonnull ICCameraDeviceCanTakePictureUsingShutterReleaseOnCamera API_AVAILABLE(macos(10.4), ios(13.0));
/// Single files can be deleted.
__attribute__((visibility("default"))) extern const ICDeviceCapability _Nonnull ICCameraDeviceCanDeleteOneFile API_AVAILABLE(macos(10.4), ios(13.0));
/// All files can be deleted at once.
__attribute__((visibility("default"))) extern const ICDeviceCapability _Nonnull ICCameraDeviceCanDeleteAllFiles API_AVAILABLE(macos(10.4), ios(13.0));
/// The camera's clock can be set.
__attribute__((visibility("default"))) extern const ICDeviceCapability _Nonnull ICCameraDeviceCanSyncClock API_AVAILABLE(macos(10.4), ios(13.0));
/// Files can be sent to the camera.
__attribute__((visibility("default"))) extern const ICDeviceCapability _Nonnull ICCameraDeviceCanReceiveFile API_AVAILABLE(macos(10.4), ios(13.0));
/// The camera takes PTP commands.
__attribute__((visibility("default"))) extern const ICDeviceCapability _Nonnull ICCameraDeviceCanAcceptPTPCommands API_AVAILABLE(macos(10.4), ios(13.0));
/// The camera can give images as HEIF.
__attribute__((visibility("default"))) extern const ICDeviceCapability _Nonnull ICCameraDeviceSupportsHEIF API_AVAILABLE(macos(10.11), ios(14.0));
/// The name of an option for sending a file.
typedef NSString *ICUploadOption __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.4), ios(13.0));
/// What became of files that were to be deleted.
typedef NSString *ICDeleteResult __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.15), ios(13.0));
/// The files that were deleted.
__attribute__((visibility("default"))) extern const ICDeleteResult _Nonnull ICDeleteSuccessful API_AVAILABLE(macos(10.15), ios(13.0));
/// The files that were left because it was cancelled.
__attribute__((visibility("default"))) extern const ICDeleteResult _Nonnull ICDeleteCanceled API_AVAILABLE(macos(10.15), ios(13.0));
/// The files that couldn't be deleted.
__attribute__((visibility("default"))) extern const ICDeleteResult _Nonnull ICDeleteFailed API_AVAILABLE(macos(10.15), ios(13.0));
/// Why a file couldn't be deleted.
typedef NSString *ICDeleteError __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.15), ios(13.0));
/// The file is locked.
__attribute__((visibility("default"))) extern const ICDeleteError _Nonnull ICDeleteErrorReadOnly API_AVAILABLE(macos(10.15), ios(13.0));
/// The file isn't there.
__attribute__((visibility("default"))) extern const ICDeleteError _Nonnull ICDeleteErrorFileMissing API_AVAILABLE(macos(10.15), ios(13.0));
/// The device is gone.
__attribute__((visibility("default"))) extern const ICDeleteError _Nonnull ICDeleteErrorDeviceMissing API_AVAILABLE(macos(10.15), ios(13.0));
/// It was cancelled.
__attribute__((visibility("default"))) extern const ICDeleteError _Nonnull ICDeleteErrorCanceled API_AVAILABLE(macos(10.15), ios(13.0));
enum __attribute__((enum_extensibility(open))) ICMediaPresentation : NSUInteger;
typedef enum ICMediaPresentation ICMediaPresentation;

/// Which files a camera shows.
enum API_AVAILABLE(macos(10.11), ios(14.0)) ICMediaPresentation : NSUInteger {
    /// Those that every program can read, made from the originals if need be.
    ICMediaPresentationConvertedAssets = 1,
    /// Those that it has.
    ICMediaPresentationOriginalAssets = 2
};
@protocol ICDeviceDelegate;

/// A camera, or something else with images on it.
API_AVAILABLE(macos(10.4), ios(13.0))
@interface ICCameraDevice : ICDevice
/// How much of its files is known, from 0 to 100.
@property (readonly, nonatomic) NSUInteger contentCatalogPercentCompleted API_AVAILABLE(ios(13.0), macos(10.4));
/// Its files and folders.
@property (readonly, nonatomic, nullable) NSArray<ICCameraItem *> *contents API_AVAILABLE(ios(13.0), macos(10.4));
/// Its images, movies and sounds.
@property (readonly, nonatomic, nullable) NSArray<ICCameraItem *> *mediaFiles API_AVAILABLE(ios(13.0), macos(10.4));
/// Whether it can be ejected.
@property (readonly, getter=isEjectable, nonatomic) BOOL ejectable API_AVAILABLE(ios(13.0), macos(10.4));
/// Whether nothing on it can be changed.
@property (readonly, getter=isLocked, nonatomic) BOOL locked API_AVAILABLE(ios(13.0), macos(10.4));
/// Whether it is one of Apple's that is locked or doesn't trust this computer.
@property (readonly, getter=isAccessRestrictedAppleDevice, nonatomic) BOOL accessRestrictedAppleDevice API_AVAILABLE(ios(13.0), macos(10.4));
/// Whether some of its images are only in the cloud.
@property (readonly, nonatomic) BOOL iCloudPhotosEnabled API_AVAILABLE(ios(13.0), macos(10.4));
/// Where it is among the files of this computer, if it is a disk.
@property (readonly, nonatomic, nullable) NSString *mountPoint API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// Which files it shows.
@property (readwrite, nonatomic) ICMediaPresentation mediaPresentation API_AVAILABLE(ios(14.0), macos(10.11));
/// Its files of a type.
- (nullable NSArray<NSString *> *)filesOfType:(nonnull NSString *)fileUTType API_AVAILABLE(macos(10.4), ios(13.0));
/// Reads a part of a file, and sends a message with it.
- (void)requestReadDataFromFile:(nonnull ICCameraFile *)file atOffset:(off_t)offset length:(off_t)length readDelegate:(nonnull id)readDelegate didReadDataSelector:(nonnull SEL)selector contextInfo:(void * _Nullable)contextInfo API_AVAILABLE(macos(10.4), ios(15.2));
/// Fetches a file, and sends a message when it is here.
- (void)requestDownloadFile:(nonnull ICCameraFile *)file options:(nonnull NSDictionary<ICDownloadOption,id> *)options downloadDelegate:(nonnull id<ICCameraDeviceDownloadDelegate>)downloadDelegate didDownloadSelector:(nonnull SEL)selector contextInfo:(void * _Nullable)contextInfo API_AVAILABLE(macos(10.4), ios(13.0));
/// Stops fetching files.
- (void)cancelDownload API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// Deletes files. The delegate is told.
- (void)requestDeleteFiles:(nonnull NSArray<ICCameraItem *> *)files API_AVAILABLE(macos(10.4), ios(13.0));
/// Deletes files, and calls a block for each that can't be, and another at the end.
- (nullable NSProgress *)requestDeleteFiles:(nonnull NSArray<ICCameraItem *> *)files deleteFailed:(nonnull void (^)(NSDictionary<ICDeleteError,ICCameraItem *> * _Nonnull))deleteFailed completion:(nonnull void (^)(NSDictionary<ICDeleteResult,NSArray<ICCameraItem *> *> * _Nonnull __strong, NSError * _Nullable))completion API_AVAILABLE(macos(10.15), ios(13.0));
/// Stops deleting files.
- (void)cancelDelete API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// Sets the camera's clock to this computer's.
- (void)requestSyncClock API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// How many seconds the camera's clock is ahead.
@property (readonly) NSTimeInterval timeOffset API_AVAILABLE(macos(10.4));
/// Whether it tells how full its battery is.
@property (readonly) BOOL batteryLevelAvailable API_AVAILABLE(macos(10.4));
/// How full its battery is, from 0 to 100.
@property (readonly) NSUInteger batteryLevel API_AVAILABLE(macos(10.4));
/// Sends a file to the camera, and a message when it is there.
- (void)requestUploadFile:(nonnull NSURL *)fileURL options:(nonnull NSDictionary<ICUploadOption,id> *)options uploadDelegate:(nonnull id)uploadDelegate didUploadSelector:(nonnull SEL)selector contextInfo:(void * _Nullable)contextInfo API_DEPRECATED("No longer supported.", macos(10.4, 14.0)) API_UNAVAILABLE(ios);
/// Whether programs can take pictures now.
@property (readonly, nonatomic) BOOL tetheredCaptureEnabled API_AVAILABLE(macos(10.4));
/// Takes a picture.
- (void)requestTakePicture API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// Lets programs take pictures.
- (void)requestEnableTethering API_DEPRECATED("No longer supported.", macos(10.4, 14.0)) API_UNAVAILABLE(ios);
/// No longer lets programs take pictures.
- (void)requestDisableTethering API_DEPRECATED("No longer supported.", macos(10.4, 14.0)) API_UNAVAILABLE(ios);
/// Called with PTP events.
@property (copy, nonatomic) void (^ _Nonnull ptpEventHandler)(NSData * _Nonnull) API_AVAILABLE(ios(13.0), macos(12.0));
/// Sends a PTP command, and a message with the answer.
- (void)requestSendPTPCommand:(nonnull NSData *)command outData:(NSData * _Nullable)data sendCommandDelegate:(nonnull id)sendCommandDelegate didSendCommandSelector:(nonnull SEL)selector contextInfo:(void * _Nullable)contextInfo API_AVAILABLE(macos(10.4), ios(15.2));
/// Sends a PTP command, and calls a block with the answer.
- (void)requestSendPTPCommand:(nonnull NSData *)ptpCommand outData:(NSData * _Nullable)ptpData completion:(nonnull void (^)(NSData * _Nonnull __strong, NSData * _Nonnull __strong, NSError * _Nullable))completion API_AVAILABLE(macos(10.15), ios(13.0));
@end

/// Follows a camera.
@protocol ICCameraDeviceDelegate <ICDeviceDelegate>
/// There are new files or folders.
- (void)cameraDevice:(nonnull ICCameraDevice *)camera didAddItems:(nonnull NSArray<ICCameraItem *> *)items API_AVAILABLE(macos(10.4), ios(13.0));
/// Files or folders are gone.
- (void)cameraDevice:(nonnull ICCameraDevice *)camera didRemoveItems:(nonnull NSArray<ICCameraItem *> *)items API_AVAILABLE(macos(10.4), ios(13.0));
/// A thumbnail is here, or can't be fetched.
- (void)cameraDevice:(nonnull ICCameraDevice *)camera didReceiveThumbnail:(CGImageRef _Nullable)thumbnail forItem:(nonnull ICCameraItem *)item error:(NSError * _Nullable)error API_AVAILABLE(macos(10.15), ios(13.0));
/// Metadata is here, or can't be fetched.
- (void)cameraDevice:(nonnull ICCameraDevice *)camera didReceiveMetadata:(NSDictionary * _Nullable)metadata forItem:(nonnull ICCameraItem *)item error:(NSError * _Nullable)error API_AVAILABLE(macos(10.15), ios(13.0));
/// Files or folders have new names.
- (void)cameraDevice:(nonnull ICCameraDevice *)camera didRenameItems:(nonnull NSArray<ICCameraItem *> *)items API_AVAILABLE(macos(10.4), ios(13.0));
/// The camera can do other things now.
- (void)cameraDeviceDidChangeCapability:(nonnull ICCameraDevice *)camera API_AVAILABLE(macos(10.4), ios(13.0));
/// A PTP event is here.
- (void)cameraDevice:(nonnull ICCameraDevice *)camera didReceivePTPEvent:(nonnull NSData *)eventData API_AVAILABLE(macos(10.4), ios(13.0));
/// All of its files are known.
- (void)deviceDidBecomeReadyWithCompleteContentCatalog:(nonnull ICCameraDevice *)device API_AVAILABLE(macos(10.4), ios(13.0));
/// The device was unlocked.
- (void)cameraDeviceDidRemoveAccessRestriction:(nonnull ICDevice *)device;
/// The device was locked.
- (void)cameraDeviceDidEnableAccessRestriction:(nonnull ICDevice *)device;
@optional
/// Whether to fetch a thumbnail.
- (BOOL)cameraDevice:(nonnull ICCameraDevice *)cameraDevice shouldGetThumbnailOfItem:(nonnull ICCameraItem *)item API_AVAILABLE(macos(10.4), ios(13.0));
/// Whether to fetch metadata.
- (BOOL)cameraDevice:(nonnull ICCameraDevice *)cameraDevice shouldGetMetadataOfItem:(nonnull ICCameraItem *)item API_AVAILABLE(macos(10.4), ios(13.0));
/// Files were deleted, or couldn't be.
- (void)cameraDevice:(nonnull ICCameraDevice *)camera didCompleteDeleteFilesWithError:(nullable NSError *)error API_AVAILABLE(macos(10.4), ios(13.0));
/// There is a new file or folder.
- (void)cameraDevice:(nonnull ICCameraDevice *)camera didAddItem:(nonnull ICCameraItem *)item API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
/// A file or folder is gone.
- (void)cameraDevice:(nonnull ICCameraDevice *)camera didRemoveItem:(nonnull ICCameraItem *)item API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
/// A thumbnail is here.
- (void)cameraDevice:(nonnull ICCameraDevice *)camera didReceiveThumbnailForItem:(nonnull ICCameraItem *)item API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
/// Metadata is here.
- (void)cameraDevice:(nonnull ICCameraDevice *)camera didReceiveMetadataForItem:(nonnull ICCameraItem *)item API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
@end

/// Follows files that are fetched.
@protocol ICCameraDeviceDownloadDelegate <NSObject>
@optional
/// A file is here, or can't be fetched.
- (void)didDownloadFile:(nonnull ICCameraFile *)file error:(NSError * _Nullable)error options:(nonnull NSDictionary<NSString *,id> *)options contextInfo:(void * _Nullable)contextInfo API_AVAILABLE(macos(10.4));
/// More of a file is here.
- (void)didReceiveDownloadProgressForFile:(nonnull ICCameraFile *)file downloadedBytes:(off_t)downloadedBytes maxBytes:(off_t)maxBytes API_AVAILABLE(macos(10.4), ios(13.0));
@end

#ifdef __cplusplus
}
#endif
