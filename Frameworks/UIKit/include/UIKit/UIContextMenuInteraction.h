#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIInteraction.h>
#import <UIKit/UIContextMenuConfiguration.h>

NS_ASSUME_NONNULL_BEGIN

@class UITargetedPreview;
@protocol UIContextMenuInteractionDelegate;

/// What happens to a context menu's preview when it is chosen.
typedef NS_ENUM(NSInteger, UIContextMenuInteractionCommitStyle) {
    /// The menu goes away.
    UIContextMenuInteractionCommitStyleDismiss = 0,
    /// The preview grows into the content it shows.
    UIContextMenuInteractionCommitStylePop,
} API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos);

/// How a context menu is drawn.
typedef NS_ENUM(NSInteger, UIContextMenuInteractionAppearance) {
    /// Not known yet.
    UIContextMenuInteractionAppearanceUnknown = 0,
    /// Over the whole window, with a preview.
    UIContextMenuInteractionAppearanceRich,
    /// A small menu beside the pointer, with no preview.
    UIContextMenuInteractionAppearanceCompact,
} API_AVAILABLE(ios(14.0), tvos(17.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIContextMenuInteraction.appearance);

/// Shows a menu for a view when it is long-pressed or right-clicked, from a
/// configuration its delegate gives.
API_AVAILABLE(ios(13.0), tvos(17.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIContextMenuInteraction : NSObject

/// The object that gives the configurations; not retained.
@property (nonatomic, weak, readonly) id<UIContextMenuInteractionDelegate> delegate;
/// How the menu is drawn.
@property (nonatomic, readonly) UIContextMenuInteractionAppearance menuAppearance API_AVAILABLE(ios(14.0));
/// Makes an interaction for the delegate.
- (instancetype)initWithDelegate:(id<UIContextMenuInteractionDelegate>)delegate NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

/// Where the menu was asked for, in the view's coordinates (the window's
/// for nil); the largest numbers when no menu is shown.
- (CGPoint)locationInView:(nullable UIView *)view;
/// Replaces the menu being shown with the one the block makes from it.
- (void)updateVisibleMenuWithBlock:(UIMenu *(NS_NOESCAPE ^)(UIMenu *visibleMenu))block API_AVAILABLE(ios(14.0));
/// Puts the menu away, telling the delegate.
- (void)dismissMenu;

/// Asks the delegate for a configuration for the location in the view and,
/// if it gives one, makes its menu, tells the delegate it will be shown, shows
/// it over the view's window and returns YES. The touches that open a menu call
/// this, and a platform layer may.
- (BOOL)_compatPresentMenuAtLocation:(CGPoint)location;
/// The menu being shown; nil when none is.
@property (nonatomic, readonly, nullable) UIMenu *_compatVisibleMenu;

@end

/// The menu interaction is added to a view. The conformance is declared in a
/// category so that the protocol's members, its weak view above all, can be
/// written in Objective-C (UnretainedReferences.m).
@interface UIContextMenuInteraction (UIContextMenuInteractionAdoption) <UIInteraction>
@end

/// Lets the delegate add animations to a context menu's appearing or going away.
API_AVAILABLE(ios(13.0), tvos(17.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UIContextMenuInteractionAnimating <NSObject>

/// The controller being previewed.
@property (nonatomic, readonly, nullable) UIViewController *previewViewController;
/// Adds animations to run alongside the menu's own.
- (void)addAnimations:(void (^)(void))animations;
/// Adds a block to run when the animations end.
- (void)addCompletion:(void (^)(void))completion NS_SWIFT_DISABLE_ASYNC;

@end

/// Lets the delegate choose what happens to a preview that is chosen.
API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UIContextMenuInteractionCommitAnimating <UIContextMenuInteractionAnimating>

/// What happens to the preview.
@property (nonatomic) UIContextMenuInteractionCommitStyle preferredCommitStyle;

@end

/// Gives a context menu interaction its configurations and hears about its menu.
API_AVAILABLE(ios(13.0), tvos(17.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UIContextMenuInteractionDelegate <NSObject>

/// The configuration for a menu asked for at the location, or nil for none.
- (nullable UIContextMenuConfiguration *)contextMenuInteraction:(UIContextMenuInteraction *)interaction configurationForMenuAtLocation:(CGPoint)location;

@optional

/// The preview to draw while an item is highlighted.
- (nullable UITargetedPreview *)contextMenuInteraction:(UIContextMenuInteraction *)interaction configuration:(UIContextMenuConfiguration *)configuration highlightPreviewForItemWithIdentifier:(id<NSCopying>)identifier API_AVAILABLE(ios(16.0), tvos(17.0));
/// The preview to draw while the menu goes away.
- (nullable UITargetedPreview *)contextMenuInteraction:(UIContextMenuInteraction *)interaction configuration:(UIContextMenuConfiguration *)configuration dismissalPreviewForItemWithIdentifier:(id<NSCopying>)identifier API_AVAILABLE(ios(16.0), tvos(17.0));
/// The preview was chosen.
- (void)contextMenuInteraction:(UIContextMenuInteraction *)interaction willPerformPreviewActionForMenuWithConfiguration:(UIContextMenuConfiguration *)configuration animator:(id<UIContextMenuInteractionCommitAnimating>)animator API_UNAVAILABLE(tvos);
/// The menu is about to be shown.
- (void)contextMenuInteraction:(UIContextMenuInteraction *)interaction willDisplayMenuForConfiguration:(UIContextMenuConfiguration *)configuration animator:(nullable id<UIContextMenuInteractionAnimating>)animator;
/// The menu is about to go away.
- (void)contextMenuInteraction:(UIContextMenuInteraction *)interaction willEndForConfiguration:(UIContextMenuConfiguration *)configuration animator:(nullable id<UIContextMenuInteractionAnimating>)animator;
/// The preview to draw while the menu is highlighted.
- (nullable UITargetedPreview *)contextMenuInteraction:(UIContextMenuInteraction *)interaction previewForHighlightingMenuWithConfiguration:(UIContextMenuConfiguration *)configuration NS_SWIFT_NAME(contextMenuInteraction(_:previewForHighlightingMenuWithConfiguration:)) API_DEPRECATED_WITH_REPLACEMENT("contextMenuInteraction:configuration:highlightPreviewForItemWithIdentifier:", ios(13.0, 16.0), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos);
/// The preview to draw while the menu goes away.
- (nullable UITargetedPreview *)contextMenuInteraction:(UIContextMenuInteraction *)interaction previewForDismissingMenuWithConfiguration:(UIContextMenuConfiguration *)configuration NS_SWIFT_NAME(contextMenuInteraction(_:previewForDismissingMenuWithConfiguration:)) API_DEPRECATED_WITH_REPLACEMENT("contextMenuInteraction:configuration:dismissalPreviewForItemWithIdentifier:", ios(13.0, 16.0), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos);

@end

NS_ASSUME_NONNULL_END
