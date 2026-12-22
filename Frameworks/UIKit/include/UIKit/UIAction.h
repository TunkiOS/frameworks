#import <UIKit/UIMenuElement.h>
#import <UIKit/UIMenuLeaf.h>

NS_ASSUME_NONNULL_BEGIN

/// The name an action goes by, unique among the actions of a control or a menu.
typedef NSString *UIActionIdentifier NS_SWIFT_NAME(UIAction.Identifier) NS_TYPED_EXTENSIBLE_ENUM API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);

@class UIAction;

/// The block an action runs, given the action.
typedef void (^UIActionHandler)(__kindof UIAction *action) API_UNAVAILABLE(watchos);

/// A menu element, or a control's event handler, that runs a block.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos)
@interface UIAction : UIMenuElement <UIMenuLeaf>

/// The text the action shows.
@property (nonatomic, copy) NSString *title;
/// The picture next to the title.
@property (nullable, nonatomic, copy) UIImage *image;
/// The picture shown instead while the action is on.
@property (nullable, nonatomic, copy) UIImage *selectedImage API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos);
/// A longer title, for where the action is searched for or explained.
@property (nullable, nonatomic, copy) NSString *discoverabilityTitle;
/// The action's name: given when it was made, or generated.
@property (nonatomic, readonly) UIActionIdentifier identifier;
/// How the action behaves and looks.
@property (nonatomic) UIMenuElementAttributes attributes;
/// Whether the action shows a check mark.
@property (nonatomic) UIMenuElementState state;
/// What performed the action, such as a control, while its handler runs; nil at other times.
@property (nonatomic, readonly, nullable) id sender API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// Whether holding the action's keys performs it repeatedly.
@property (nonatomic) UIMenuElementRepeatBehavior repeatBehavior API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos);
/// What a popover shown by the action points at, while its handler runs.
@property (nonatomic, readonly, nullable) id<UIPopoverPresentationControllerSourceItem> presentationSourceItem API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);

/// Runs the handler with the sender, which `sender` gives while it runs; an
/// action has no target.
- (void)performWithSender:(nullable id)sender target:(nullable id)target API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos);

/// Gives a new action its title, image, identifier (generated when nil) and
/// handler; the class factories below call it.
- (void)_compatConfigureWithTitle:(NSString *)title
                            image:(nullable UIImage *)image
                       identifier:(nullable UIActionIdentifier)identifier
                          handler:(UIActionHandler)handler NS_SWIFT_NAME(_compatConfigure(title:image:identifier:handler:));

@end

/// The class factories, which Swift reaches through the initializer of the overlay.
@interface UIAction (UIActionFactories)

/// An action with an empty title, no image and a generated identifier.
+ (instancetype)actionWithHandler:(UIActionHandler)handler NS_SWIFT_UNAVAILABLE("Use init(title:image:identifier:discoverabilityTitle:attributes:state:handler:) instead.") API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// An action with a title, an image, and an identifier (generated when nil).
+ (instancetype)actionWithTitle:(NSString *)title
                          image:(nullable UIImage *)image
                     identifier:(nullable UIActionIdentifier)identifier
                        handler:(UIActionHandler)handler NS_SWIFT_UNAVAILABLE("Use init(title:image:identifier:discoverabilityTitle:attributes:state:handler:) instead.") API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);

@end

NS_ASSUME_NONNULL_END
