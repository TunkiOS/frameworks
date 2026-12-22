#import <Foundation/Foundation.h>
#import <UIKit/UIControl.h>
#import <UIKit/UIEdgeInsets.h>
#import <UIKit/UIBarCommon.h>

@class UIImage;

NS_ASSUME_NONNULL_BEGIN

/// What the items of navigation bars, toolbars and tab bars share: a title,
/// an image and its insets, a tag, whether it is enabled, and title text
/// attributes for each control state.
NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(watchos)
@interface UIBarItem : NSObject

/// An item with no title or image, enabled.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Reading an item from an archive is not written yet; this stops the program.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// Whether the item can be used; it is at first.
@property (nonatomic, getter=isEnabled) BOOL enabled;
/// The title shown, or nil.
@property (nullable, nonatomic, copy) NSString *title;
/// The image shown, or nil.
@property (nullable, nonatomic, strong) UIImage *image;
/// The image for a compact bar, kept for the program.
@property (nullable, nonatomic, strong) UIImage *landscapeImagePhone API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(tvos);
/// The image for the large content viewer, kept for the program.
@property (nullable, nonatomic, strong) UIImage *largeContentSizeImage API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos);
/// Insets applied to the image; zero at first.
@property (nonatomic) UIEdgeInsets imageInsets;
/// Insets for the compact image.
@property (nonatomic) UIEdgeInsets landscapeImagePhoneInsets API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(tvos);
/// Insets for the large content image.
@property (nonatomic) UIEdgeInsets largeContentSizeImageInsets API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos);
/// A number for the program's own use.
@property (nonatomic) NSInteger tag;

/// Sets the title's text attributes for one control state; a state without
/// its own attributes answers nil.
- (void)setTitleTextAttributes:(nullable NSDictionary<NSAttributedStringKey, id> *)attributes forState:(UIControlState)state API_AVAILABLE(ios(5.0));
/// The title's text attributes set for exactly this control state.
- (nullable NSDictionary<NSAttributedStringKey, id> *)titleTextAttributesForState:(UIControlState)state API_AVAILABLE(ios(5.0));

@end

NS_ASSUME_NONNULL_END
