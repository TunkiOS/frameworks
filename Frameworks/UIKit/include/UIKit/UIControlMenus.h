#import <Foundation/Foundation.h>
#import <UIKit/UIControl.h>
#import <UIKit/UIContextMenuInteraction.h>

NS_ASSUME_NONNULL_BEGIN

@class UIContextMenuConfiguration, UITargetedPreview;

/// The menu a control shows, through the context menu interaction it delegates.
@interface UIControl (UIControlMenus) <UIContextMenuInteractionDelegate>
/// The interaction that shows the control's menu; nil for a control that has none yet.
@property (nonatomic, readonly, strong, nullable) UIContextMenuInteraction *contextMenuInteraction API_AVAILABLE(ios(14.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// The configuration of the control's menu; a button with a menu gives one, other controls none.
- (nullable UIContextMenuConfiguration *)contextMenuInteraction:(UIContextMenuInteraction *)interaction configurationForMenuAtLocation:(CGPoint)location API_AVAILABLE(ios(14.0), macCatalyst(14.0));
/// No preview: the control is not drawn as a preview here.
- (nullable UITargetedPreview *)contextMenuInteraction:(UIContextMenuInteraction *)interaction previewForHighlightingMenuWithConfiguration:(UIContextMenuConfiguration *)configuration NS_SWIFT_NAME(contextMenuInteraction(_:previewForHighlightingMenuWithConfiguration:)) API_AVAILABLE(ios(14.0), macCatalyst(14.0));
/// No preview: the control is not drawn as a preview here.
- (nullable UITargetedPreview *)contextMenuInteraction:(UIContextMenuInteraction *)interaction previewForDismissingMenuWithConfiguration:(UIContextMenuConfiguration *)configuration NS_SWIFT_NAME(contextMenuInteraction(_:previewForDismissingMenuWithConfiguration:)) API_AVAILABLE(ios(14.0), macCatalyst(14.0));
/// The menu is about to show: the control sends its menu event.
- (void)contextMenuInteraction:(UIContextMenuInteraction *)interaction willDisplayMenuForConfiguration:(UIContextMenuConfiguration *)configuration animator:(nullable id<UIContextMenuInteractionAnimating>)animator API_AVAILABLE(ios(14.0), macCatalyst(14.0));
/// The menu is going away; nothing more to do.
- (void)contextMenuInteraction:(UIContextMenuInteraction *)interaction willEndForConfiguration:(UIContextMenuConfiguration *)configuration animator:(nullable id<UIContextMenuInteractionAnimating>)animator API_AVAILABLE(ios(14.0), macCatalyst(14.0));
/// The point in the control's bounds the menu is attached to.
- (CGPoint)menuAttachmentPointForConfiguration:(UIContextMenuConfiguration *)configuration API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, tvos);
/// Turns the interaction on or off, making and adding one when it is first turned on.
- (void)_compatSetContextMenuInteractionEnabled:(BOOL)enabled;
/// Shows the menu as a tap would, when the control has one; whether it was shown.
- (BOOL)_compatShowMenu;
@end

NS_ASSUME_NONNULL_END
