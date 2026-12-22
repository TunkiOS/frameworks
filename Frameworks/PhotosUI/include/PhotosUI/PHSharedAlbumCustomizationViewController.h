#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>
#import <Photos/Photos.h>

@class PHSharedAlbumCustomizationViewController;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0)) API_UNAVAILABLE(tvos, watchos)
@protocol PHSharedAlbumCustomizationViewControllerDelegate <NSObject>
- (void)sharedAlbumCustomizationViewController:(nonnull PHSharedAlbumCustomizationViewController *)customizationViewController didCompleteWithError:(nullable NSError *)error API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos, watchos);
@end

API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos, watchos)
@interface PHSharedAlbumCustomizationViewController : NSViewController
- (nonnull instancetype)initWithAlbumIdentifier:(nonnull NSString *)albumIdentifier photoLibrary:(nonnull PHPhotoLibrary *)photoLibrary __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic, weak, nullable) id<PHSharedAlbumCustomizationViewControllerDelegate> delegate;
@property (readonly, copy, nonatomic) NSString * _Nonnull albumIdentifier;
- (nonnull instancetype)init __attribute__((unavailable)) API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos, watchos);
- (nonnull instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil __attribute__((unavailable)) API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos, watchos);
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder __attribute__((unavailable)) API_AVAILABLE(ios(27), macos(27), visionos(27)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
