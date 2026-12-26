#import <Foundation/Foundation.h>
#import <UIKit/NSTextAttachment.h>
#import <UIKit/UIButton.h>
#import <UIKit/UIImageView.h>

NS_ASSUME_NONNULL_BEGIN

/// An object whose image can grow with the text once the text has one of the accessibility sizes.
API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos)
@protocol UIAccessibilityContentSizeCategoryImageAdjusting <NSObject>
/// Whether the image grows; it does not unless asked to.
@property (nonatomic) BOOL adjustsImageSizeForAccessibilityContentSizeCategory NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
@end

@interface UIImageView (UIAccessibilityImageAdjusting) <UIAccessibilityContentSizeCategoryImageAdjusting>
/// Whether the view asks for more room at the accessibility text sizes; how the image fills it is up to the content mode.
/// A symbol image follows its symbol configuration instead.
@property (nonatomic) BOOL adjustsImageSizeForAccessibilityContentSizeCategory API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
@end

@interface UIButton (UIAccessibilityImageAdjusting) <UIAccessibilityContentSizeCategoryImageAdjusting>
/// Whether the button's image is larger at the accessibility text sizes; that of a button with a configuration is not.
@property (nonatomic) BOOL adjustsImageSizeForAccessibilityContentSizeCategory API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
@end

@interface NSTextAttachment (UIAccessibilityImageAdjusting) <UIAccessibilityContentSizeCategoryImageAdjusting>
/// Whether the attachment's image is meant to grow; kept, and the image is laid out at its own size.
@property (nonatomic) BOOL adjustsImageSizeForAccessibilityContentSizeCategory NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
@end

NS_ASSUME_NONNULL_END
