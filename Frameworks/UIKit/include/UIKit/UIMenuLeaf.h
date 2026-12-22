#import <UIKit/UIMenuElement.h>

NS_ASSUME_NONNULL_BEGIN

@class UIImage;
@protocol UIPopoverPresentationControllerSourceItem;

/// A menu element that does something when chosen, rather than holding
/// other elements: an action or a command.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UIMenuLeaf <NSObject>

/// The text the element shows.
@property (nonatomic, copy) NSString *title;
/// A second line of text under the title.
@property (nullable, nonatomic, copy) NSString *subtitle;
/// The picture next to the title.
@property (nullable, nonatomic, copy) UIImage *image;
/// The picture shown instead while the element is on.
@property (nullable, nonatomic, copy) UIImage *selectedImage API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos);
/// Whether the image is shown.
@property (nonatomic) UIMenuElementImageVisibility preferredImageVisibility API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(watchos);
/// A longer title, for where the element is searched for or explained.
@property (nullable, nonatomic, copy) NSString *discoverabilityTitle;
/// How the element behaves and looks.
@property (nonatomic) UIMenuElementAttributes attributes;
/// Whether the element shows a check mark.
@property (nonatomic) UIMenuElementState state;
/// Whether holding the element's keys performs it repeatedly.
@property (nonatomic) UIMenuElementRepeatBehavior repeatBehavior;
/// What performed the element, while it is being performed.
@property (nonatomic, readonly, nullable) id sender;
/// What a popover shown by the element points at, while it is being performed.
@property (nonatomic, readonly, nullable) id<UIPopoverPresentationControllerSourceItem> presentationSourceItem API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos);

/// Performs the element for a sender, sending a command's action to the target.
- (void)performWithSender:(nullable id)sender target:(nullable id)target;

@end

NS_ASSUME_NONNULL_END
