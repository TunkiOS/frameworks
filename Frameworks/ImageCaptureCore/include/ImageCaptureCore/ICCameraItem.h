#pragma once
#include <os/availability.h>
#import <ImageCaptureCore/ImageCapturePlatform.h>
#import <ImageCaptureCore/ImageCaptureConstants.h>
#import <ImageCaptureCore/ICDevice.h>
#import <CoreGraphics/CoreGraphics.h>

@class ICCameraDevice;
@class ICCameraFolder;
@class ICCameraFile;
@protocol ICCameraDeviceDownloadDelegate;
typedef NSString *ICCameraItemMetadataOption __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.15), ios(13.0));
typedef NSString *ICCameraItemThumbnailOption __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.15), ios(13.0));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const ICCameraItemThumbnailOption _Nonnull ICImageSourceThumbnailMaxPixelSize API_AVAILABLE(macos(10.15), ios(13.0));
__attribute__((visibility("default"))) extern const ICCameraItemThumbnailOption _Nonnull ICImageSourceShouldCache API_AVAILABLE(macos(10.15), ios(13.0));
typedef NSString *ICDownloadOption __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.4), ios(13.0));
__attribute__((visibility("default"))) extern const ICDownloadOption _Nonnull ICDownloadsDirectoryURL API_AVAILABLE(macos(10.4), ios(13.0));
__attribute__((visibility("default"))) extern const ICDownloadOption _Nonnull ICSaveAsFilename API_AVAILABLE(macos(10.4), ios(13.0));
__attribute__((visibility("default"))) extern const ICDownloadOption _Nonnull ICSavedFilename API_AVAILABLE(macos(10.4), ios(13.0));
__attribute__((visibility("default"))) extern const ICDownloadOption _Nonnull ICSavedAncillaryFiles API_AVAILABLE(macos(10.4), ios(13.0));
__attribute__((visibility("default"))) extern const ICDownloadOption _Nonnull ICOverwrite API_AVAILABLE(macos(10.4), ios(13.0));
__attribute__((visibility("default"))) extern const ICDownloadOption _Nonnull ICDeleteAfterSuccessfulDownload API_AVAILABLE(macos(10.4), ios(13.0));
__attribute__((visibility("default"))) extern const ICDownloadOption _Nonnull ICDownloadSidecarFiles API_AVAILABLE(macos(10.4), ios(13.0));
__attribute__((visibility("default"))) extern const ICDownloadOption _Nonnull ICTruncateAfterSuccessfulDownload API_AVAILABLE(macos(11.0), ios(14.0));

API_AVAILABLE(macos(10.4), ios(13.0))
@interface ICCameraItem : NSObject
@property (readonly, nonatomic, nullable) ICCameraDevice *device API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic, nullable) ICCameraFolder *parentFolder API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic, nullable) NSString *name API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic, nullable) NSString *UTI API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic, nullable) NSString *fileSystemPath API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
@property (readonly, getter=isLocked, nonatomic) BOOL locked API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, getter=isRaw, nonatomic) BOOL raw API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, getter=isInTemporaryStore, nonatomic) BOOL inTemporaryStore API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic, nullable) NSDate *creationDate API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic, nullable) NSDate *modificationDate API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic, nullable) CGImageRef thumbnail API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic, nullable) NSDictionary *metadata API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic, nullable) NSMutableDictionary *userData API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic) unsigned int ptpObjectHandle API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, getter=wasAddedAfterContentCatalogCompleted, nonatomic) BOOL addedAfterContentCatalogCompleted API_AVAILABLE(ios(13.0), macos(10.4));
- (void)requestThumbnail API_AVAILABLE(macos(10.15), ios(13.0));
- (void)requestMetadata API_AVAILABLE(macos(10.15), ios(13.0));
- (void)flushThumbnailCache API_AVAILABLE(macos(10.15), ios(13.0));
- (void)flushMetadataCache API_AVAILABLE(macos(10.15), ios(13.0));
@property (readonly, nullable) CGImageRef thumbnailIfAvailable API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
@property (readonly, nullable) CGImageRef largeThumbnailIfAvailable API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
@property (readonly, nullable) NSDictionary<NSString *,id> *metadataIfAvailable API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
@end

#ifdef __cplusplus
}
#endif
