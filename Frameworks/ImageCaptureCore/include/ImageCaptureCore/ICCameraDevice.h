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

__attribute__((visibility("default"))) extern const ICDeviceCapability _Nonnull ICCameraDeviceCanTakePicture API_AVAILABLE(macos(10.4), ios(13.0));
__attribute__((visibility("default"))) extern const ICDeviceCapability _Nonnull ICCameraDeviceCanTakePictureUsingShutterReleaseOnCamera API_AVAILABLE(macos(10.4), ios(13.0));
__attribute__((visibility("default"))) extern const ICDeviceCapability _Nonnull ICCameraDeviceCanDeleteOneFile API_AVAILABLE(macos(10.4), ios(13.0));
__attribute__((visibility("default"))) extern const ICDeviceCapability _Nonnull ICCameraDeviceCanDeleteAllFiles API_AVAILABLE(macos(10.4), ios(13.0));
__attribute__((visibility("default"))) extern const ICDeviceCapability _Nonnull ICCameraDeviceCanSyncClock API_AVAILABLE(macos(10.4), ios(13.0));
__attribute__((visibility("default"))) extern const ICDeviceCapability _Nonnull ICCameraDeviceCanReceiveFile API_AVAILABLE(macos(10.4), ios(13.0));
__attribute__((visibility("default"))) extern const ICDeviceCapability _Nonnull ICCameraDeviceCanAcceptPTPCommands API_AVAILABLE(macos(10.4), ios(13.0));
__attribute__((visibility("default"))) extern const ICDeviceCapability _Nonnull ICCameraDeviceSupportsHEIF API_AVAILABLE(macos(10.11), ios(14.0));
typedef NSString *ICUploadOption __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.4), ios(13.0));
typedef NSString *ICDeleteResult __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.15), ios(13.0));
__attribute__((visibility("default"))) extern const ICDeleteResult _Nonnull ICDeleteSuccessful API_AVAILABLE(macos(10.15), ios(13.0));
__attribute__((visibility("default"))) extern const ICDeleteResult _Nonnull ICDeleteCanceled API_AVAILABLE(macos(10.15), ios(13.0));
__attribute__((visibility("default"))) extern const ICDeleteResult _Nonnull ICDeleteFailed API_AVAILABLE(macos(10.15), ios(13.0));
typedef NSString *ICDeleteError __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.15), ios(13.0));
__attribute__((visibility("default"))) extern const ICDeleteError _Nonnull ICDeleteErrorReadOnly API_AVAILABLE(macos(10.15), ios(13.0));
__attribute__((visibility("default"))) extern const ICDeleteError _Nonnull ICDeleteErrorFileMissing API_AVAILABLE(macos(10.15), ios(13.0));
__attribute__((visibility("default"))) extern const ICDeleteError _Nonnull ICDeleteErrorDeviceMissing API_AVAILABLE(macos(10.15), ios(13.0));
__attribute__((visibility("default"))) extern const ICDeleteError _Nonnull ICDeleteErrorCanceled API_AVAILABLE(macos(10.15), ios(13.0));
enum __attribute__((enum_extensibility(open))) ICMediaPresentation : NSUInteger;
typedef enum ICMediaPresentation ICMediaPresentation;

enum API_AVAILABLE(macos(10.11), ios(14.0)) ICMediaPresentation : NSUInteger {
    ICMediaPresentationConvertedAssets = 1,
    ICMediaPresentationOriginalAssets = 2
};
@protocol ICDeviceDelegate;

API_AVAILABLE(macos(10.4), ios(13.0))
@interface ICCameraDevice : ICDevice
@property (readonly, nonatomic) NSUInteger contentCatalogPercentCompleted API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic, nullable) NSArray<ICCameraItem *> *contents API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic, nullable) NSArray<ICCameraItem *> *mediaFiles API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, getter=isEjectable, nonatomic) BOOL ejectable API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, getter=isLocked, nonatomic) BOOL locked API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, getter=isAccessRestrictedAppleDevice, nonatomic) BOOL accessRestrictedAppleDevice API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic) BOOL iCloudPhotosEnabled API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic, nullable) NSString *mountPoint API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@property (readwrite, nonatomic) ICMediaPresentation mediaPresentation API_AVAILABLE(ios(14.0), macos(10.11));
- (nullable NSArray<NSString *> *)filesOfType:(nonnull NSString *)fileUTType API_AVAILABLE(macos(10.4), ios(13.0));
- (void)requestReadDataFromFile:(nonnull ICCameraFile *)file atOffset:(off_t)offset length:(off_t)length readDelegate:(nonnull id)readDelegate didReadDataSelector:(nonnull SEL)selector contextInfo:(void * _Nullable)contextInfo API_AVAILABLE(macos(10.4), ios(15.2));
- (void)requestDownloadFile:(nonnull ICCameraFile *)file options:(nonnull NSDictionary<ICDownloadOption,id> *)options downloadDelegate:(nonnull id<ICCameraDeviceDownloadDelegate>)downloadDelegate didDownloadSelector:(nonnull SEL)selector contextInfo:(void * _Nullable)contextInfo API_AVAILABLE(macos(10.4), ios(13.0));
- (void)cancelDownload API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
- (void)requestDeleteFiles:(nonnull NSArray<ICCameraItem *> *)files API_AVAILABLE(macos(10.4), ios(13.0));
- (nullable NSProgress *)requestDeleteFiles:(nonnull NSArray<ICCameraItem *> *)files deleteFailed:(nonnull void (^)(NSDictionary<ICDeleteError,ICCameraItem *> * _Nonnull))deleteFailed completion:(nonnull void (^)(NSDictionary<ICDeleteResult,NSArray<ICCameraItem *> *> * _Nonnull __strong, NSError * _Nullable))completion API_AVAILABLE(macos(10.15), ios(13.0));
- (void)cancelDelete API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
- (void)requestSyncClock API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@property (readonly) NSTimeInterval timeOffset API_AVAILABLE(macos(10.4));
@property (readonly) BOOL batteryLevelAvailable API_AVAILABLE(macos(10.4));
@property (readonly) NSUInteger batteryLevel API_AVAILABLE(macos(10.4));
- (void)requestUploadFile:(nonnull NSURL *)fileURL options:(nonnull NSDictionary<ICUploadOption,id> *)options uploadDelegate:(nonnull id)uploadDelegate didUploadSelector:(nonnull SEL)selector contextInfo:(void * _Nullable)contextInfo API_DEPRECATED("No longer supported.", macos(10.4, 14.0)) API_UNAVAILABLE(ios);
@property (readonly, nonatomic) BOOL tetheredCaptureEnabled API_AVAILABLE(macos(10.4));
- (void)requestTakePicture API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
- (void)requestEnableTethering API_DEPRECATED("No longer supported.", macos(10.4, 14.0)) API_UNAVAILABLE(ios);
- (void)requestDisableTethering API_DEPRECATED("No longer supported.", macos(10.4, 14.0)) API_UNAVAILABLE(ios);
@property (copy, nonatomic) void (^ _Nonnull ptpEventHandler)(NSData * _Nonnull) API_AVAILABLE(ios(13.0), macos(12.0));
- (void)requestSendPTPCommand:(nonnull NSData *)command outData:(NSData * _Nullable)data sendCommandDelegate:(nonnull id)sendCommandDelegate didSendCommandSelector:(nonnull SEL)selector contextInfo:(void * _Nullable)contextInfo API_AVAILABLE(macos(10.4), ios(15.2));
- (void)requestSendPTPCommand:(nonnull NSData *)ptpCommand outData:(NSData * _Nullable)ptpData completion:(nonnull void (^)(NSData * _Nonnull __strong, NSData * _Nonnull __strong, NSError * _Nullable))completion API_AVAILABLE(macos(10.15), ios(13.0));
@end

@protocol ICCameraDeviceDelegate <ICDeviceDelegate>
- (void)cameraDevice:(nonnull ICCameraDevice *)camera didAddItems:(nonnull NSArray<ICCameraItem *> *)items API_AVAILABLE(macos(10.4), ios(13.0));
- (void)cameraDevice:(nonnull ICCameraDevice *)camera didRemoveItems:(nonnull NSArray<ICCameraItem *> *)items API_AVAILABLE(macos(10.4), ios(13.0));
- (void)cameraDevice:(nonnull ICCameraDevice *)camera didReceiveThumbnail:(CGImageRef _Nullable)thumbnail forItem:(nonnull ICCameraItem *)item error:(NSError * _Nullable)error API_AVAILABLE(macos(10.15), ios(13.0));
- (void)cameraDevice:(nonnull ICCameraDevice *)camera didReceiveMetadata:(NSDictionary * _Nullable)metadata forItem:(nonnull ICCameraItem *)item error:(NSError * _Nullable)error API_AVAILABLE(macos(10.15), ios(13.0));
- (void)cameraDevice:(nonnull ICCameraDevice *)camera didRenameItems:(nonnull NSArray<ICCameraItem *> *)items API_AVAILABLE(macos(10.4), ios(13.0));
- (void)cameraDeviceDidChangeCapability:(nonnull ICCameraDevice *)camera API_AVAILABLE(macos(10.4), ios(13.0));
- (void)cameraDevice:(nonnull ICCameraDevice *)camera didReceivePTPEvent:(nonnull NSData *)eventData API_AVAILABLE(macos(10.4), ios(13.0));
- (void)deviceDidBecomeReadyWithCompleteContentCatalog:(nonnull ICCameraDevice *)device API_AVAILABLE(macos(10.4), ios(13.0));
- (void)cameraDeviceDidRemoveAccessRestriction:(nonnull ICDevice *)device;
- (void)cameraDeviceDidEnableAccessRestriction:(nonnull ICDevice *)device;
@optional
- (BOOL)cameraDevice:(nonnull ICCameraDevice *)cameraDevice shouldGetThumbnailOfItem:(nonnull ICCameraItem *)item API_AVAILABLE(macos(10.4), ios(13.0));
- (BOOL)cameraDevice:(nonnull ICCameraDevice *)cameraDevice shouldGetMetadataOfItem:(nonnull ICCameraItem *)item API_AVAILABLE(macos(10.4), ios(13.0));
- (void)cameraDevice:(nonnull ICCameraDevice *)camera didCompleteDeleteFilesWithError:(nullable NSError *)error API_AVAILABLE(macos(10.4), ios(13.0));
- (void)cameraDevice:(nonnull ICCameraDevice *)camera didAddItem:(nonnull ICCameraItem *)item API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
- (void)cameraDevice:(nonnull ICCameraDevice *)camera didRemoveItem:(nonnull ICCameraItem *)item API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
- (void)cameraDevice:(nonnull ICCameraDevice *)camera didReceiveThumbnailForItem:(nonnull ICCameraItem *)item API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
- (void)cameraDevice:(nonnull ICCameraDevice *)camera didReceiveMetadataForItem:(nonnull ICCameraItem *)item API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
@end

@protocol ICCameraDeviceDownloadDelegate <NSObject>
@optional
- (void)didDownloadFile:(nonnull ICCameraFile *)file error:(NSError * _Nullable)error options:(nonnull NSDictionary<NSString *,id> *)options contextInfo:(void * _Nullable)contextInfo API_AVAILABLE(macos(10.4));
- (void)didReceiveDownloadProgressForFile:(nonnull ICCameraFile *)file downloadedBytes:(off_t)downloadedBytes maxBytes:(off_t)maxBytes API_AVAILABLE(macos(10.4), ios(13.0));
@end

#ifdef __cplusplus
}
#endif
