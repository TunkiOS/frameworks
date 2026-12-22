#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>
#import <Photos/Photos.h>
#import <PhotosUI/PhotosUI.h>

@class PHSharedAlbumPostingViewController;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0)) API_UNAVAILABLE(tvos, watchos)
@protocol PHSharedAlbumPostingViewControllerDelegate <NSObject>
- (void)sharedAlbumPostingViewController:(nonnull PHSharedAlbumPostingViewController *)postingViewController didCompleteWithError:(nullable NSError *)error API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos, watchos);
@end

API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos, watchos)
@interface PHSharedAlbumPostingViewController : NSViewController
- (nonnull instancetype)initWithItems:(nonnull NSArray<PHPickerResult *> *)items defaultAlbumIdentifier:(nullable NSString *)defaultAlbumIdentifier photoLibrary:(nonnull PHPhotoLibrary *)photoLibrary __attribute__((objc_designated_initializer)) __attribute__((swift_private)) API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic, weak, nullable) id<PHSharedAlbumPostingViewControllerDelegate> delegate;
@property (readonly, copy, nonatomic, nullable) NSString *albumIdentifier;
- (nonnull instancetype)init __attribute__((unavailable)) API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos, watchos);
- (nonnull instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil __attribute__((unavailable)) API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos, watchos);
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder __attribute__((unavailable)) API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
