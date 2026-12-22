#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>
#import <Photos/Photos.h>

@class PHSharedAlbumCreationViewController;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos, watchos) PHSharedAlbumCreationSharingPolicy : NSInteger;
typedef enum PHSharedAlbumCreationSharingPolicy PHSharedAlbumCreationSharingPolicy API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos, watchos);

enum API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos, watchos) PHSharedAlbumCreationSharingPolicy : NSInteger {
    PHSharedAlbumCreationSharingPolicyPrivate API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos, watchos),
    PHSharedAlbumCreationSharingPolicyPublic API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos, watchos)
};

__attribute__((swift_private)) API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos, watchos)
@interface PHSharedAlbumCreationConfiguration : NSObject
- (nonnull instancetype)initWithPhotoLibrary:(nonnull PHPhotoLibrary *)photoLibrary __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic) PHPhotoLibrary * _Nonnull photoLibrary;
@property (copy, nonatomic, nullable) NSString *defaultTitle;
@property (nonatomic) PHSharedAlbumCreationSharingPolicy defaultPolicy;
- (nonnull instancetype)init __attribute__((unavailable)) API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos, watchos);
@end

__attribute__((swift_private)) API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos, watchos)
@interface PHSharedAlbumCreationResult : NSObject
@property (readonly, nonatomic) NSString * _Nonnull albumIdentifier;
@property (readonly, nonatomic) NSURL * _Nonnull albumURL;
- (nonnull instancetype)init __attribute__((unavailable)) API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos, watchos);
@end

API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0)) API_UNAVAILABLE(tvos, watchos)
@protocol PHSharedAlbumCreationViewControllerDelegate <NSObject>
- (void)sharedAlbumCreationViewController:(nonnull PHSharedAlbumCreationViewController *)creationViewController didCompleteWithError:(nullable NSError *)error API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos, watchos);
@end

API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos, watchos)
@interface PHSharedAlbumCreationViewController : NSViewController
- (nonnull instancetype)initWithConfiguration:(nonnull PHSharedAlbumCreationConfiguration *)configuration __attribute__((objc_designated_initializer)) __attribute__((swift_private)) API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic, weak, nullable) id<PHSharedAlbumCreationViewControllerDelegate> delegate;
@property (readonly, copy, nonatomic, nullable) PHSharedAlbumCreationResult *creationResult;
- (nonnull instancetype)init __attribute__((unavailable)) API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos, watchos);
- (nonnull instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil __attribute__((unavailable)) API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos, watchos);
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder __attribute__((unavailable)) API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
