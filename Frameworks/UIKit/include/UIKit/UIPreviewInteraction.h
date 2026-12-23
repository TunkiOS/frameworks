#import <Foundation/Foundation.h>
#import <UIKit/UIView.h>
#import <UIKit/UIViewController.h>
#import <UIKit/UIGestureRecognizer.h>
#import <UIKit/UIViewAnimation.h>

NS_ASSUME_NONNULL_BEGIN

@protocol UIPreviewInteractionDelegate, UIViewControllerPreviewingDelegate;

/// Something shown under a peeked controller's preview: an action or a group
/// of actions, each with a title.
API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UIPreviewActionItem <NSObject>
/// The text shown.
@property (nonatomic, copy, readonly) NSString *title;
@end

/// How a preview action is drawn.
typedef NS_ENUM(NSInteger, UIPreviewActionStyle) {
    /// A plain action.
    UIPreviewActionStyleDefault = 0,
    /// An action shown with a check mark.
    UIPreviewActionStyleSelected,
    /// An action that destroys something, drawn to warn of it.
    UIPreviewActionStyleDestructive,
} API_DEPRECATED("Please use UIContextMenuInteraction.", ios(9.0, 17.1)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIPreviewAction.Style);

/// An action shown under a peeked controller, with the block that performs it.
API_DEPRECATED("Please use UIContextMenuInteraction.", ios(9.0, 13.0)) API_UNAVAILABLE(visionos, watchos) NS_SWIFT_UI_ACTOR
@interface UIPreviewAction : NSObject <NSCopying, UIPreviewActionItem>
/// The block run when the action is chosen, with the action and the previewed controller.
@property (nonatomic, copy, readonly) void (^handler)(id<UIPreviewActionItem> action, UIViewController *previewViewController) API_UNAVAILABLE(watchos);
/// Gives the action its title, style and block; the factory calls it.
- (void)_compatConfigureWithTitle:(NSString *)title style:(UIPreviewActionStyle)style handler:(void (^)(UIPreviewAction *action, UIViewController *previewViewController))handler;
@end

/// How a preview action is made.
@interface UIPreviewAction (UIPreviewActionFactories)
/// An action with a title, a style and a block.
+ (instancetype)actionWithTitle:(NSString *)title style:(UIPreviewActionStyle)style handler:(void (^)(UIPreviewAction *action, UIViewController *previewViewController))handler API_DEPRECATED("", ios(9.0, 13.0), macCatalyst(13.1, 13.1));
@end

/// A titled group of preview actions, shown as one item that opens them.
API_DEPRECATED("Please use UIContextMenuInteraction.", ios(9.0, 13.0)) API_UNAVAILABLE(visionos, watchos) NS_SWIFT_UI_ACTOR
@interface UIPreviewActionGroup : NSObject <NSCopying, UIPreviewActionItem>
/// Gives the group its title, style and actions; the factory calls it.
- (void)_compatConfigureWithTitle:(NSString *)title style:(UIPreviewActionStyle)style actions:(NSArray<UIPreviewAction *> *)actions;
/// The group's actions, in order.
@property (nonatomic, copy, readonly) NSArray<UIPreviewAction *> *_compatActions;
/// The group's style.
@property (nonatomic, readonly) UIPreviewActionStyle _compatStyle;
@end

/// How a preview action group is made.
@interface UIPreviewActionGroup (UIPreviewActionGroupFactories)
/// A group with a title, a style and its actions.
+ (instancetype)actionGroupWithTitle:(NSString *)title style:(UIPreviewActionStyle)style actions:(NSArray<UIPreviewAction *> *)actions API_DEPRECATED("", ios(9.0, 13.0), macCatalyst(13.1, 13.1));
@end

/// A press that previews and then commits, made from a view's touches by
/// their force.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UIPreviewInteraction : NSObject
/// An interaction over a view's touches.
- (instancetype)initWithView:(UIView *)view NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
/// The view whose touches are read.
@property (nonatomic, readonly, weak) UIView *view;
/// The object told of the press as it goes on.
@property (nonatomic, nullable, weak) id<UIPreviewInteractionDelegate> delegate;
/// Where the touch that began the press is, in a coordinate space (the view's for nil).
- (CGPoint)locationInCoordinateSpace:(nullable id<UICoordinateSpace>)coordinateSpace;
/// Ends the press at once, telling the delegate it was cancelled.
- (void)cancelInteraction;
@end

/// What a preview interaction tells about a press.
API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UIPreviewInteractionDelegate <NSObject>
/// The preview part of the press went on; the progress runs from 0 to 1.
- (void)previewInteraction:(UIPreviewInteraction *)previewInteraction didUpdatePreviewTransition:(CGFloat)transitionProgress ended:(BOOL)ended API_AVAILABLE(ios(10.0));
/// The press was cancelled.
- (void)previewInteractionDidCancel:(UIPreviewInteraction *)previewInteraction API_AVAILABLE(ios(10.0));
@optional
/// Whether the press may begin.
- (BOOL)previewInteractionShouldBegin:(UIPreviewInteraction *)previewInteraction API_AVAILABLE(ios(10.0));
/// The commit part of the press went on; the progress runs from 0 to 1.
- (void)previewInteraction:(UIPreviewInteraction *)previewInteraction didUpdateCommitTransition:(CGFloat)transitionProgress ended:(BOOL)ended API_AVAILABLE(ios(10.0));
@end

/// A controller's preview actions.
@interface UIViewController (UIPreviewActions)
/// The actions shown under the controller when it is peeked; none unless a subclass gives some.
@property (nonatomic, readonly) NSArray<id<UIPreviewActionItem>> *previewActionItems API_DEPRECATED("UIViewControllerPreviewing is deprecated. Please use UIContextMenuInteraction.", ios(9.0, 13.0)) API_UNAVAILABLE(visionos, watchos);
@end

NS_ASSUME_NONNULL_END
