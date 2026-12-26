#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UITabBarController.h>
#import <UIKit/UITabBarItem.h>
#import <UIKit/UIBarButtonItem.h>
#import <UIKit/UITab.h>
#import <UIKit/UITabAccessory.h>
#import <UIKit/UITabBarControllerSidebar.h>

NS_ASSUME_NONNULL_BEGIN

@class UIView, UIImage;

/// Changes to a tab bar controller made at once or with animation.
@interface UITabBarController (UITabBarControllerUpdates)
/// The sidebar, made with the controller and kept for its life.
@property (nonatomic, readonly, strong) UITabBarControllerSidebar *sidebar API_AVAILABLE(ios(18.0), visionos(2.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos);
/// Runs the block, which changes tabs, as one update.
- (void)performBatchUpdates:(void (NS_NOESCAPE ^)(void))updates API_AVAILABLE(ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
/// Sets the accessory above the tab bar, fading it in when animated.
- (void)setBottomAccessory:(nullable UITabAccessory *)bottomAccessory animated:(BOOL)animated API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(watchos, tvos);
/// Sets the identifier of the tab shown prominently, which takes its place at once.
- (void)setProminentTabIdentifier:(nullable NSString *)identifier animated:(BOOL)animated API_AVAILABLE(ios(27.0), visionos(27.0)) API_UNAVAILABLE(tvos, watchos);
@end

/// Where an item is drawn: the zero rectangle while it is in no bar on screen.
@interface UIBarButtonItem (UIBarItemFrames)
/// The item's frame in the view's coordinates.
- (CGRect)frameInView:(nullable UIView *)referenceView API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos);
@end

/// Where an item is drawn.
@interface UITabBarItem (UIBarItemFrames)
/// The item's frame in the view's coordinates.
- (CGRect)frameInView:(nullable UIView *)referenceView API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos);
@end

/// The images a tab bar item draws as they are, from before rendering modes.
@interface UITabBarItem (UITabBarItemFinishedImages)
/// Sets images drawn without tinting for the selected and unselected item.
- (void)setFinishedSelectedImage:(nullable UIImage *)selectedImage withFinishedUnselectedImage:(nullable UIImage *)unselectedImage API_DEPRECATED("Use initWithTitle:image:selectedImage: or the image and selectedImage properties along with UIImageRenderingModeAlwaysOriginal", ios(5.0, 7.0)) API_UNAVAILABLE(tvos, visionos, watchos);
/// The image drawn as it is when selected.
- (nullable UIImage *)finishedSelectedImage API_DEPRECATED("", ios(5.0, 7.0)) API_UNAVAILABLE(tvos, visionos, watchos);
/// The image drawn as it is when not selected.
- (nullable UIImage *)finishedUnselectedImage API_DEPRECATED("", ios(5.0, 7.0)) API_UNAVAILABLE(tvos, visionos, watchos);
@end

/// Where a tab's item is drawn.
@interface UITab (UIBarItemFrames)
/// The tab's frame in the view's coordinates.
- (CGRect)frameInView:(nullable UIView *)referenceView;
@end

NS_ASSUME_NONNULL_END
