#pragma once
#include <os/availability.h>
#import <ImageCaptureCore/ICCameraItem.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A file on a camera.
API_AVAILABLE(macos(10.4), ios(13.0))
@interface ICCameraFile : ICCameraItem
/// How many pixels it is wide.
@property (readonly, nonatomic) NSInteger width API_AVAILABLE(ios(13.0), macos(10.4));
/// How many pixels it is high.
@property (readonly, nonatomic) NSInteger height API_AVAILABLE(ios(13.0), macos(10.4));
/// The name it had at first.
@property (readonly, nonatomic, nullable) NSString *originalFilename API_AVAILABLE(ios(13.0), macos(10.4));
/// The name that the camera gave it.
@property (readonly, nonatomic, nullable) NSString *createdFilename API_AVAILABLE(ios(13.0), macos(10.4));
/// How many bytes it has.
@property (readonly, nonatomic) off_t fileSize API_AVAILABLE(ios(13.0), macos(10.4));
/// How to turn the image.
@property (readwrite, nonatomic) ICEXIFOrientationType orientation API_AVAILABLE(ios(13.0), macos(10.4));
/// How many seconds it takes.
@property (readonly, nonatomic) double duration API_AVAILABLE(ios(13.0), macos(10.4));
/// Whether it is a movie in slow motion.
@property (readonly, nonatomic) BOOL highFramerate API_AVAILABLE(ios(13.0), macos(10.4));
/// Whether it is a movie of a long time.
@property (readonly, nonatomic) BOOL timeLapse API_AVAILABLE(ios(13.0), macos(10.4));
/// Whether it is the first that the user chose of a burst.
@property (readonly, nonatomic) BOOL firstPicked API_AVAILABLE(ios(13.0), macos(10.13));
/// What the photo library knows it by.
@property (readonly, nonatomic, nullable) NSString *originatingAssetID API_AVAILABLE(ios(13.0), macos(10.4));
/// What files that belong together have in common.
@property (readonly, nonatomic, nullable) NSString *groupUUID API_AVAILABLE(ios(13.0), macos(10.13));
/// Where it was taken.
@property (readonly, nonatomic, nullable) NSString *gpsString API_AVAILABLE(ios(13.0), macos(10.4));
/// What an image and its movie have in common.
@property (readonly, nonatomic, nullable) NSString *relatedUUID API_AVAILABLE(ios(13.0), macos(10.11));
/// What the images of a burst have in common.
@property (readonly, nonatomic, nullable) NSString *burstUUID API_AVAILABLE(ios(13.0), macos(10.4));
/// Whether the user likes it best of a burst.
@property (readonly, nonatomic) BOOL burstFavorite API_AVAILABLE(ios(13.0), macos(10.10));
/// Whether the user chose it from a burst.
@property (readonly, nonatomic) BOOL burstPicked API_AVAILABLE(ios(13.0), macos(10.10));
/// The files that go with it.
@property (readonly, nonatomic, nullable) NSArray<ICCameraItem *> *sidecarFiles API_AVAILABLE(ios(13.0), macos(10.4));
/// The raw image that was taken with it.
@property (readonly, nonatomic, nullable) ICCameraFile *pairedRawImage API_AVAILABLE(ios(13.0), macos(10.4));
/// When the file was made.
@property (readonly, nonatomic, nullable) NSDate *fileCreationDate API_AVAILABLE(ios(13.0), macos(10.4));
/// When the file was last changed.
@property (readonly, nonatomic, nullable) NSDate *fileModificationDate API_AVAILABLE(ios(13.0), macos(10.4));
/// When the image was taken, by what is in it.
@property (readonly, nonatomic, nullable) NSDate *exifCreationDate API_AVAILABLE(ios(13.0), macos(10.4));
/// When the image was last changed, by what is in it.
@property (readonly, nonatomic, nullable) NSDate *exifModificationDate API_AVAILABLE(ios(13.0), macos(10.4));
/// What tells its contents from others, if it was asked for.
@property (readonly, nonatomic, nullable) NSString *fingerprint;
/// What tells the contents of a file on this computer from others.
+ (NSString * _Nullable)fingerprintForFileAtURL:(nonnull NSURL *)url;
/// Fetches a thumbnail as data.
- (void)requestThumbnailDataWithOptions:(NSDictionary<ICCameraItemThumbnailOption,id> * _Nullable)options completion:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completion API_AVAILABLE(macos(10.15), ios(13.0));
/// Fetches what there is to know about the image.
- (void)requestMetadataDictionaryWithOptions:(NSDictionary<ICCameraItemMetadataOption,id> * _Nullable)options completion:(nonnull void (^)(NSDictionary * _Nullable __strong, NSError * _Nullable))completion API_AVAILABLE(macos(10.15), ios(13.0));
/// Fetches the file.
- (NSProgress * _Nullable)requestDownloadWithOptions:(NSDictionary<ICDownloadOption,id> * _Nullable)options completion:(nonnull void (^)(NSString * _Nullable __strong, NSError * _Nullable))completion API_AVAILABLE(macos(10.15), ios(13.0));
/// Reads a part of the file.
- (void)requestReadDataAtOffset:(off_t)offset length:(off_t)length completion:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completion API_AVAILABLE(macos(10.15), ios(13.0));
/// Finds a URL that the file can be read from.
- (void)requestSecurityScopedURLWithCompletion:(nonnull void (^)(NSURL * _Nullable __strong, NSError * _Nullable))completion API_AVAILABLE(macos(14.0), ios(17.0));
/// Finds what tells its contents from others.
- (void)requestFingerprintWithCompletion:(nonnull void (^)(NSString * _Nullable __strong, NSError * _Nullable))completion API_AVAILABLE(macos(15.0), ios(18.0));
@end

#ifdef __cplusplus
}
#endif
