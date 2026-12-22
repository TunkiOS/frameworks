#pragma once
#include <os/availability.h>
#import <ImageCaptureCore/ICCameraItem.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.4), ios(13.0))
@interface ICCameraFile : ICCameraItem
@property (readonly, nonatomic) NSInteger width API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic) NSInteger height API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic, nullable) NSString *originalFilename API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic, nullable) NSString *createdFilename API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic) off_t fileSize API_AVAILABLE(ios(13.0), macos(10.4));
@property (readwrite, nonatomic) ICEXIFOrientationType orientation API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic) double duration API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic) BOOL highFramerate API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic) BOOL timeLapse API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic) BOOL firstPicked API_AVAILABLE(ios(13.0), macos(10.13));
@property (readonly, nonatomic, nullable) NSString *originatingAssetID API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic, nullable) NSString *groupUUID API_AVAILABLE(ios(13.0), macos(10.13));
@property (readonly, nonatomic, nullable) NSString *gpsString API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic, nullable) NSString *relatedUUID API_AVAILABLE(ios(13.0), macos(10.11));
@property (readonly, nonatomic, nullable) NSString *burstUUID API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic) BOOL burstFavorite API_AVAILABLE(ios(13.0), macos(10.10));
@property (readonly, nonatomic) BOOL burstPicked API_AVAILABLE(ios(13.0), macos(10.10));
@property (readonly, nonatomic, nullable) NSArray<ICCameraItem *> *sidecarFiles API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic, nullable) ICCameraFile *pairedRawImage API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic, nullable) NSDate *fileCreationDate API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic, nullable) NSDate *fileModificationDate API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic, nullable) NSDate *exifCreationDate API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic, nullable) NSDate *exifModificationDate API_AVAILABLE(ios(13.0), macos(10.4));
@property (readonly, nonatomic, nullable) NSString *fingerprint;
+ (NSString * _Nullable)fingerprintForFileAtURL:(nonnull NSURL *)url;
- (void)requestThumbnailDataWithOptions:(NSDictionary<ICCameraItemThumbnailOption,id> * _Nullable)options completion:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completion API_AVAILABLE(macos(10.15), ios(13.0));
- (void)requestMetadataDictionaryWithOptions:(NSDictionary<ICCameraItemMetadataOption,id> * _Nullable)options completion:(nonnull void (^)(NSDictionary * _Nullable __strong, NSError * _Nullable))completion API_AVAILABLE(macos(10.15), ios(13.0));
- (NSProgress * _Nullable)requestDownloadWithOptions:(NSDictionary<ICDownloadOption,id> * _Nullable)options completion:(nonnull void (^)(NSString * _Nullable __strong, NSError * _Nullable))completion API_AVAILABLE(macos(10.15), ios(13.0));
- (void)requestReadDataAtOffset:(off_t)offset length:(off_t)length completion:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completion API_AVAILABLE(macos(10.15), ios(13.0));
- (void)requestSecurityScopedURLWithCompletion:(nonnull void (^)(NSURL * _Nullable __strong, NSError * _Nullable))completion API_AVAILABLE(macos(14.0), ios(17.0));
- (void)requestFingerprintWithCompletion:(nonnull void (^)(NSString * _Nullable __strong, NSError * _Nullable))completion API_AVAILABLE(macos(15.0), ios(18.0));
@end

#ifdef __cplusplus
}
#endif
