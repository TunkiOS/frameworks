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
/// The name of an option for fetching metadata.
typedef NSString *ICCameraItemMetadataOption __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.15), ios(13.0));
/// The name of an option for fetching a thumbnail.
typedef NSString *ICCameraItemThumbnailOption __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.15), ios(13.0));

#ifdef __cplusplus
extern "C" {
#endif

/// How large a thumbnail is at most, in pixels.
__attribute__((visibility("default"))) extern const ICCameraItemThumbnailOption _Nonnull ICImageSourceThumbnailMaxPixelSize API_AVAILABLE(macos(10.15), ios(13.0));
/// Whether a thumbnail is kept.
__attribute__((visibility("default"))) extern const ICCameraItemThumbnailOption _Nonnull ICImageSourceShouldCache API_AVAILABLE(macos(10.15), ios(13.0));
/// The name of an option for fetching a file.
typedef NSString *ICDownloadOption __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.4), ios(13.0));
/// The folder to put the file in.
__attribute__((visibility("default"))) extern const ICDownloadOption _Nonnull ICDownloadsDirectoryURL API_AVAILABLE(macos(10.4), ios(13.0));
/// The name to give the file.
__attribute__((visibility("default"))) extern const ICDownloadOption _Nonnull ICSaveAsFilename API_AVAILABLE(macos(10.4), ios(13.0));
/// The name that the file was given.
__attribute__((visibility("default"))) extern const ICDownloadOption _Nonnull ICSavedFilename API_AVAILABLE(macos(10.4), ios(13.0));
/// The names of the files that came with it.
__attribute__((visibility("default"))) extern const ICDownloadOption _Nonnull ICSavedAncillaryFiles API_AVAILABLE(macos(10.4), ios(13.0));
/// Whether to write over a file that is there.
__attribute__((visibility("default"))) extern const ICDownloadOption _Nonnull ICOverwrite API_AVAILABLE(macos(10.4), ios(13.0));
/// Whether to delete the file on the camera afterwards.
__attribute__((visibility("default"))) extern const ICDownloadOption _Nonnull ICDeleteAfterSuccessfulDownload API_AVAILABLE(macos(10.4), ios(13.0));
/// Whether to fetch the files that go with it.
__attribute__((visibility("default"))) extern const ICDownloadOption _Nonnull ICDownloadSidecarFiles API_AVAILABLE(macos(10.4), ios(13.0));
/// Whether to make the file on the camera empty afterwards.
__attribute__((visibility("default"))) extern const ICDownloadOption _Nonnull ICTruncateAfterSuccessfulDownload API_AVAILABLE(macos(11.0), ios(14.0));

/// A file or folder on a camera.
API_AVAILABLE(macos(10.4), ios(13.0))
@interface ICCameraItem : NSObject
/// The camera.
@property (readonly, nonatomic, nullable) ICCameraDevice *device API_AVAILABLE(ios(13.0), macos(10.4));
/// The folder it is in, or nil at the top.
@property (readonly, nonatomic, nullable) ICCameraFolder *parentFolder API_AVAILABLE(ios(13.0), macos(10.4));
/// Its name.
@property (readonly, nonatomic, nullable) NSString *name API_AVAILABLE(ios(13.0), macos(10.4));
/// Its type.
@property (readonly, nonatomic, nullable) NSString *UTI API_AVAILABLE(ios(13.0), macos(10.4));
/// Its path, if the camera is a disk.
@property (readonly, nonatomic, nullable) NSString *fileSystemPath API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios);
/// Whether it can't be changed.
@property (readonly, getter=isLocked, nonatomic) BOOL locked API_AVAILABLE(ios(13.0), macos(10.4));
/// Whether it is a raw image.
@property (readonly, getter=isRaw, nonatomic) BOOL raw API_AVAILABLE(ios(13.0), macos(10.4));
/// Whether it isn't on a card but in the camera's memory, and goes away once it was fetched.
@property (readonly, getter=isInTemporaryStore, nonatomic) BOOL inTemporaryStore API_AVAILABLE(ios(13.0), macos(10.4));
/// When it was made.
@property (readonly, nonatomic, nullable) NSDate *creationDate API_AVAILABLE(ios(13.0), macos(10.4));
/// When it was last changed.
@property (readonly, nonatomic, nullable) NSDate *modificationDate API_AVAILABLE(ios(13.0), macos(10.4));
/// A small image, or nil if it wasn't asked for.
@property (readonly, nonatomic, nullable) CGImageRef thumbnail API_AVAILABLE(ios(13.0), macos(10.4));
/// What there is to know about it, or nil if it wasn't asked for.
@property (readonly, nonatomic, nullable) NSDictionary *metadata API_AVAILABLE(ios(13.0), macos(10.4));
/// For the program to keep what it likes.
@property (readonly, nonatomic, nullable) NSMutableDictionary *userData API_AVAILABLE(ios(13.0), macos(10.4));
/// Its number in PTP commands.
@property (readonly, nonatomic) unsigned int ptpObjectHandle API_AVAILABLE(ios(13.0), macos(10.4));
/// Whether it came after all files were known.
@property (readonly, getter=wasAddedAfterContentCatalogCompleted, nonatomic) BOOL addedAfterContentCatalogCompleted API_AVAILABLE(ios(13.0), macos(10.4));
/// Fetches the small image. The delegate is told.
- (void)requestThumbnail API_AVAILABLE(macos(10.15), ios(13.0));
/// Fetches what there is to know. The delegate is told.
- (void)requestMetadata API_AVAILABLE(macos(10.15), ios(13.0));
/// Forgets the small image.
- (void)flushThumbnailCache API_AVAILABLE(macos(10.15), ios(13.0));
/// Forgets what there is to know.
- (void)flushMetadataCache API_AVAILABLE(macos(10.15), ios(13.0));
/// The small image, if it is here.
@property (readonly, nullable) CGImageRef thumbnailIfAvailable API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
/// A larger image, if it is here.
@property (readonly, nullable) CGImageRef largeThumbnailIfAvailable API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
/// What there is to know, if it is here.
@property (readonly, nullable) NSDictionary<NSString *,id> *metadataIfAvailable API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
@end

#ifdef __cplusplus
}
#endif
