#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Photos/PhotosTypes.h>

@class PHChange;
@class PHPhotoLibrary;
@class PHPersistentChangeToken;
@class PHPersistentChangeFetchResult;
@class PHAssetResourceUploadJobOptions;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.13), ios(8), tvos(10)) PHAuthorizationStatus : NSInteger;
typedef enum PHAuthorizationStatus PHAuthorizationStatus API_AVAILABLE(macos(10.13), ios(8), tvos(10));

enum API_AVAILABLE(macos(10.13), ios(8), tvos(10)) PHAuthorizationStatus : NSInteger {
    PHAuthorizationStatusNotDetermined API_AVAILABLE(macos(10.13), ios(8), tvos(10)) = 0,
    PHAuthorizationStatusRestricted API_AVAILABLE(macos(10.13), ios(8), tvos(10)),
    PHAuthorizationStatusDenied API_AVAILABLE(macos(10.13), ios(8), tvos(10)),
    PHAuthorizationStatusAuthorized API_AVAILABLE(macos(10.13), ios(8), tvos(10)),
    PHAuthorizationStatusLimited API_AVAILABLE(ios(14), macos(10.13), tvos(10))
};
enum __attribute__((enum_extensibility(open))) API_AVAILABLE(macos(10.13), ios(8), tvos(10)) PHAccessLevel : NSInteger;
typedef enum PHAccessLevel PHAccessLevel API_AVAILABLE(macos(10.13), ios(8), tvos(10));

enum API_AVAILABLE(macos(11), ios(14), tvos(14)) PHAccessLevel : NSInteger {
    PHAccessLevelAddOnly API_AVAILABLE(macos(10.13), ios(8), tvos(10)) = 1,
    PHAccessLevelReadWrite API_AVAILABLE(macos(10.13), ios(8), tvos(10)) = 2
};

API_AVAILABLE(ios(8.0), macos(10.13), tvos(10.0))
@protocol PHPhotoLibraryChangeObserver <NSObject>
- (void)photoLibraryDidChange:(nonnull PHChange *)changeInstance API_AVAILABLE(macos(10.13), ios(8), tvos(10));
@end

API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0))
@protocol PHPhotoLibraryAvailabilityObserver <NSObject>
- (void)photoLibraryDidBecomeUnavailable:(nonnull PHPhotoLibrary *)photoLibrary API_AVAILABLE(macos(10.15), ios(13), tvos(13));
@end

API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0))
@protocol PHPhotoLibraryPersistentChangesObserver <NSObject>
- (void)photoLibraryPersistentChangesDidUpdate:(nonnull PHPhotoLibrary *)photoLibrary API_AVAILABLE(macos(10.13), ios(8), tvos(10));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(8), tvos(10))
@interface PHPhotoLibrary : NSObject
+ (nonnull PHPhotoLibrary *)sharedPhotoLibrary API_AVAILABLE(macos(10.13), ios(8), tvos(10));
+ (PHAuthorizationStatus)authorizationStatusForAccessLevel:(PHAccessLevel)accessLevel API_AVAILABLE(macos(11), ios(14), tvos(14));
+ (void)requestAuthorizationForAccessLevel:(PHAccessLevel)accessLevel handler:(nonnull void (^)(PHAuthorizationStatus))handler API_AVAILABLE(macos(11), ios(14), tvos(14)) __attribute__((swift_async(not_swift_private, 2)));
+ (PHAuthorizationStatus)authorizationStatus API_DEPRECATED("No longer supported.", ios(8, 100000), macos(10.13, 100000), tvos(10, 100000));
+ (void)requestAuthorization:(nonnull void (^)(PHAuthorizationStatus))handler API_DEPRECATED("No longer supported.", ios(8, 100000), macos(10.13, 100000), tvos(10, 100000));
@property (readonly, getter=isUploadJobExtensionEnabled) BOOL uploadJobExtensionEnabled __attribute__((swift_name("uploadJobExtensionEnabled"))) API_AVAILABLE(ios(26.1), macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(tvos, watchos, visionos);
- (BOOL)setUploadJobExtensionEnabled:(BOOL)enable error:(NSError * _Nullable * _Nullable)error API_DEPRECATED("No longer supported.", ios(26.1, 27.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, visionos, watchos);
- (BOOL)enableUploadJobExtensionWithOptions:(nullable PHAssetResourceUploadJobOptions *)options error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(tvos, visionos, watchos);
- (BOOL)disableUploadJobExtensionWithError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(tvos, visionos, watchos);
@property (readonly, nullable) PHAssetResourceUploadJobOptions *uploadJobExtensionOptions API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(tvos, watchos, visionos);
- (BOOL)setUploadJobExtensionOptions:(nonnull PHAssetResourceUploadJobOptions *)options error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(tvos, visionos, watchos);
@property (readonly, atomic, strong, nullable) NSError *unavailabilityReason API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0));
- (void)registerAvailabilityObserver:(nonnull id<PHPhotoLibraryAvailabilityObserver>)observer API_AVAILABLE(macos(10.15), ios(13), tvos(13));
- (void)unregisterAvailabilityObserver:(nonnull id<PHPhotoLibraryAvailabilityObserver>)observer API_AVAILABLE(macos(10.15), ios(13), tvos(13));
- (void)performChanges:(nonnull dispatch_block_t)changeBlock completionHandler:(nullable void (^)(BOOL, NSError * _Nullable))completionHandler __attribute__((swift_async_error(zero_argument, 1))) API_AVAILABLE(macos(10.13), ios(8), tvos(10));
- (BOOL)performChangesAndWait:(nonnull dispatch_block_t)changeBlock error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.13), ios(8), tvos(10));
- (void)registerChangeObserver:(nonnull id<PHPhotoLibraryChangeObserver>)observer API_AVAILABLE(macos(10.13), ios(8), tvos(10));
- (void)unregisterChangeObserver:(nonnull id<PHPhotoLibraryChangeObserver>)observer API_AVAILABLE(macos(10.13), ios(8), tvos(10));
- (void)registerPersistentChangesObserver:(nonnull id<PHPhotoLibraryPersistentChangesObserver>)observer API_AVAILABLE(macos(27), ios(27), tvos(27), visionos(27));
- (void)unregisterPersistentChangesObserver:(nonnull id<PHPhotoLibraryPersistentChangesObserver>)observer API_AVAILABLE(macos(27), ios(27), tvos(27), visionos(27));
- (nullable PHPersistentChangeFetchResult *)fetchPersistentChangesSinceToken:(nonnull PHPersistentChangeToken *)token error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(13), ios(16), tvos(16));
@property (readonly, nonatomic) PHPersistentChangeToken * _Nonnull currentChangeToken API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0));
@end

#ifdef __cplusplus
}
#endif
