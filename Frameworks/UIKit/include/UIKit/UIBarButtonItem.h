#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIBarItem.h>
#import <UIKit/UIContextMenuConfiguration.h>

@class UIImage, UIView, UIColor, UIFont, UIAction, UIMenu, UIMenuElement, UIBarButtonItemGroup;

NS_ASSUME_NONNULL_BEGIN

/// How readily a bar button item stays shown when its bar runs out of room:
/// a higher number stays longer.
typedef NSInteger UIBarButtonItemVisibilityPriority NS_TYPED_EXTENSIBLE_ENUM API_AVAILABLE(ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);

/// How a bar button item is drawn: plainly, or prominently (the done style).
typedef NS_ENUM(NSInteger, UIBarButtonItemStyle) {
    /// A plain item.
    UIBarButtonItemStylePlain,
    /// A prominent item, for the main action.
    UIBarButtonItemStyleProminent API_AVAILABLE(ios(26.0)) = 2,
    /// The old bordered style, drawn as plain.
    UIBarButtonItemStyleBordered API_DEPRECATED_WITH_REPLACEMENT("UIBarButtonItemStylePlain", ios(2.0, 8.0)) API_UNAVAILABLE(visionos, watchos) = 1,
    /// The old name of the prominent style.
    UIBarButtonItemStyleDone API_DEPRECATED_WITH_REPLACEMENT("UIBarButtonItemStyleProminent", ios(2.0, 26.0)) = UIBarButtonItemStyleProminent,
} API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIBarButtonItem.Style);

/// The items the system provides, each with its own title or image.
typedef NS_ENUM(NSInteger, UIBarButtonSystemItem) {
    /// Done, in the prominent style.
    UIBarButtonSystemItemDone,
    /// Cancel.
    UIBarButtonSystemItemCancel,
    /// Edit.
    UIBarButtonSystemItemEdit,
    /// Save, in the prominent style.
    UIBarButtonSystemItemSave,
    /// A plus sign.
    UIBarButtonSystemItemAdd,
    /// Empty room that stretches to share what a toolbar has left.
    UIBarButtonSystemItemFlexibleSpace,
    /// Empty room of the item's width.
    UIBarButtonSystemItemFixedSpace,
    /// Compose.
    UIBarButtonSystemItemCompose,
    /// Reply.
    UIBarButtonSystemItemReply,
    /// Share.
    UIBarButtonSystemItemAction,
    /// Organize.
    UIBarButtonSystemItemOrganize,
    /// Bookmarks.
    UIBarButtonSystemItemBookmarks,
    /// Search.
    UIBarButtonSystemItemSearch,
    /// Refresh.
    UIBarButtonSystemItemRefresh,
    /// Stop.
    UIBarButtonSystemItemStop,
    /// Camera.
    UIBarButtonSystemItemCamera,
    /// Trash.
    UIBarButtonSystemItemTrash,
    /// Play.
    UIBarButtonSystemItemPlay,
    /// Pause.
    UIBarButtonSystemItemPause,
    /// Rewind.
    UIBarButtonSystemItemRewind,
    /// Fast forward.
    UIBarButtonSystemItemFastForward,
    /// Undo.
    UIBarButtonSystemItemUndo API_AVAILABLE(ios(3.0)),
    /// Redo.
    UIBarButtonSystemItemRedo API_AVAILABLE(ios(3.0)),
    /// A page curl, no longer drawn.
    UIBarButtonSystemItemPageCurl API_DEPRECATED("", ios(4.0, 11.0)) API_UNAVAILABLE(visionos, watchos),
    /// Close.
    UIBarButtonSystemItemClose API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(tvos, watchos),
    /// Writing tools.
    UIBarButtonSystemItemWritingTools API_AVAILABLE(ios(18.2), visionos(26.0)) API_UNAVAILABLE(tvos, watchos),
} API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIBarButtonItem.SystemItem);

/// A button in a navigation bar or a toolbar: a title, an image, a system
/// item or a custom view, which sends its action to its target (or up the
/// responder chain), performs its primary action, or shows its menu.
NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(watchos)
@interface UIBarButtonItem : UIBarItem

/// A plain item with nothing in it.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Reading an item from an archive is not written yet; this stops the program.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// An item showing an image, with a style, target and action.
- (instancetype)initWithImage:(nullable UIImage *)image style:(UIBarButtonItemStyle)style target:(nullable id)target action:(nullable SEL)action;
/// The same, with an image for compact bars.
- (instancetype)initWithImage:(nullable UIImage *)image landscapeImagePhone:(nullable UIImage *)landscapeImagePhone style:(UIBarButtonItemStyle)style target:(nullable id)target action:(nullable SEL)action API_AVAILABLE(ios(5.0));
/// An item showing a title, with a style, target and action.
- (instancetype)initWithTitle:(nullable NSString *)title style:(UIBarButtonItemStyle)style target:(nullable id)target action:(nullable SEL)action;
/// A system item; Done and Save take the prominent style.
- (instancetype)initWithBarButtonSystemItem:(UIBarButtonSystemItem)systemItem target:(nullable id)target action:(nullable SEL)action;
/// An item that shows a view of the program's.
- (instancetype)initWithCustomView:(UIView *)customView;
/// A system item that performs an action.
- (instancetype)initWithBarButtonSystemItem:(UIBarButtonSystemItem)systemItem primaryAction:(nullable UIAction *)primaryAction API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// An item that performs an action, taking its title and image.
- (instancetype)initWithPrimaryAction:(nullable UIAction *)primaryAction API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// A system item that shows a menu.
- (instancetype)initWithBarButtonSystemItem:(UIBarButtonSystemItem)systemItem menu:(nullable UIMenu *)menu API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// A titled item that shows a menu.
- (instancetype)initWithTitle:(nullable NSString *)title menu:(nullable UIMenu *)menu API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// An item with an image that shows a menu.
- (instancetype)initWithImage:(nullable UIImage *)image menu:(nullable UIMenu *)menu API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// An item that performs an action and has a menu too.
- (instancetype)initWithPrimaryAction:(nullable UIAction *)primaryAction menu:(nullable UIMenu *)menu API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos);
/// A system item with an action and a menu.
- (instancetype)initWithBarButtonSystemItem:(UIBarButtonSystemItem)systemItem primaryAction:(nullable UIAction *)primaryAction menu:(nullable UIMenu *)menu API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos);
/// An item with every part given.
- (instancetype)initWithTitle:(nullable NSString *)title image:(nullable UIImage *)image target:(nullable id)target action:(nullable SEL)action menu:(nullable UIMenu *)menu API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos);

/// Empty room of a width, for toolbars.
+ (instancetype)fixedSpaceItemOfWidth:(CGFloat)width NS_SWIFT_NAME(fixedSpace(_:)) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// Empty room that stretches, for toolbars.
+ (instancetype)flexibleSpaceItem NS_SWIFT_NAME(flexibleSpace()) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// Empty room of no width.
+ (instancetype)fixedSpaceItem API_AVAILABLE(ios(26.0));

/// The style; plain at first.
@property (nonatomic, readwrite, assign) UIBarButtonItemStyle style;
/// The width, for a fixed space or a custom view; zero for the item's own.
@property (nonatomic, readwrite, assign) CGFloat width;
/// Titles the item may show, to size it for the longest.
@property (nonatomic, readwrite, copy, nullable) NSSet<NSString *> *possibleTitles;
/// The program's view shown in the item's place.
@property (nonatomic, readwrite, strong, nullable) __kindof UIView *customView;
/// The message sent when the item is used.
@property (nonatomic, readwrite, assign, nullable) SEL action;
/// What receives the action; nil sends it up the responder chain. Not retained.
@property (nonatomic, readwrite, weak, nullable) id target;
/// An action performed when the item is used; setting one takes its title
/// and image, and the target-action pair no longer applies.
@property (nonatomic, readwrite, copy, nullable) UIAction *primaryAction API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// A menu the item shows.
@property (nonatomic, readwrite, copy, nullable) UIMenu *menu API_AVAILABLE(ios(14.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// The order of the menu's elements (`UIContextMenuConfigurationElementOrder`).
@property (nonatomic) UIContextMenuConfigurationElementOrder preferredMenuElementOrder API_AVAILABLE(ios(16.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// Whether choosing from the menu changes the item's selection.
@property (nonatomic, readwrite, assign) BOOL changesSelectionAsPrimaryAction API_AVAILABLE(ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// Whether the item shows as selected.
@property (nonatomic, readwrite, assign, getter=isSelected) BOOL selected API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos);
/// Whether the bar leaves the item out.
@property (nonatomic, readwrite, assign, getter=isHidden) BOOL hidden API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
/// Whether symbol images animate.
@property (nonatomic, readwrite, assign, getter=isSymbolAnimationEnabled) BOOL symbolAnimationEnabled API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// How the item stands in for itself in an overflow menu.
@property (nonatomic, readwrite, copy, nullable) UIMenuElement *menuRepresentation API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
/// Whether the item leaves out the background it would share with its neighbours.
@property (nonatomic) BOOL hidesSharedBackground API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(tvos, watchos);
/// Whether the item shares a background with its neighbours.
@property (nonatomic) BOOL sharesBackground API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(tvos, watchos);
/// A name for the item.
@property (nonatomic, copy, nullable) NSString *identifier API_AVAILABLE(ios(26.0));

/// A group of this item alone that the bar keeps in place.
- (UIBarButtonItemGroup *)creatingFixedGroup API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
/// A group of this item alone that the user may move.
- (UIBarButtonItemGroup *)creatingMovableGroupWithCustomizationIdentifier:(NSString *)customizationIdentifier NS_SWIFT_NAME(creatingMovableGroup(customizationIdentifier:)) API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
/// A group of this item alone that the user may add or remove.
- (UIBarButtonItemGroup *)creatingOptionalGroupWithCustomizationIdentifier:(NSString *)customizationIdentifier inDefaultCustomization:(BOOL)inDefaultCustomization API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);

/// Sets the background image for a control state and bar metrics.
- (void)setBackgroundImage:(nullable UIImage *)backgroundImage forState:(UIControlState)state barMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(5.0));
/// The background image set for exactly this state and metrics.
- (nullable UIImage *)backgroundImageForState:(UIControlState)state barMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(5.0));
/// Sets the background image for a state, a style and metrics.
- (void)setBackgroundImage:(nullable UIImage *)backgroundImage forState:(UIControlState)state style:(UIBarButtonItemStyle)style barMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(6.0));
/// The background image for a state, style and metrics.
- (nullable UIImage *)backgroundImageForState:(UIControlState)state style:(UIBarButtonItemStyle)style barMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(6.0));

/// The item's own tint, nil to take the bar's.
@property (nullable, nonatomic, strong) UIColor *tintColor API_AVAILABLE(ios(5.0));

/// Moves the background up or down for some metrics.
- (void)setBackgroundVerticalPositionAdjustment:(CGFloat)adjustment forBarMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(5.0));
/// The background's vertical adjustment for the metrics; zero if none was set.
- (CGFloat)backgroundVerticalPositionAdjustmentForBarMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(5.0));
/// Moves the title for some metrics.
- (void)setTitlePositionAdjustment:(UIOffset)adjustment forBarMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(5.0));
/// The title's adjustment for the metrics; zero if none was set.
- (UIOffset)titlePositionAdjustmentForBarMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(5.0));
/// Sets the back button's background for a state and metrics.
- (void)setBackButtonBackgroundImage:(nullable UIImage *)backgroundImage forState:(UIControlState)state barMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(tvos);
/// The back button's background for exactly this state and metrics.
- (nullable UIImage *)backButtonBackgroundImageForState:(UIControlState)state barMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(tvos);
/// Moves the back button's title for some metrics.
- (void)setBackButtonTitlePositionAdjustment:(UIOffset)adjustment forBarMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(tvos);
/// The back button title's adjustment for the metrics.
- (UIOffset)backButtonTitlePositionAdjustmentForBarMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(tvos);
/// Moves the back button's background up or down for some metrics.
- (void)setBackButtonBackgroundVerticalPositionAdjustment:(CGFloat)adjustment forBarMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(tvos);
/// The back button background's vertical adjustment for the metrics.
- (CGFloat)backButtonBackgroundVerticalPositionAdjustmentForBarMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(tvos);

/// Code that stands in for the user using the item: performs its primary
/// action, or sends its action to the target or up the responder chain from
/// `sender`'s responder. Returns whether something handled it.
- (BOOL)_compatPerformFromSender:(nullable id)sender;
/// Shows the item's menu beside a rectangle of the view that draws the item. A
/// bar calls this where a long press or, without an action, a tap lands.
- (BOOL)_compatShowMenuFromView:(UIView *)view rect:(CGRect)rect NS_SWIFT_NAME(_compatShowMenu(from:rect:));

@end

/// Bar button items shown together, which a bar may collapse into one
/// representative item when room is short.
NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(watchos)
@interface UIBarButtonItemGroup : NSObject

/// A group of items; each item leaves the group it was in.
- (instancetype)initWithBarButtonItems:(NSArray<UIBarButtonItem *> *)barButtonItems representativeItem:(nullable UIBarButtonItem *)representativeItem NS_DESIGNATED_INITIALIZER;
/// Reading a group from an archive is not written yet; this stops the program.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// A group the bar keeps in place.
+ (UIBarButtonItemGroup *)fixedGroupWithRepresentativeItem:(nullable UIBarButtonItem *)representativeItem items:(NSArray<UIBarButtonItem *> *)items API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
/// A group the user may move.
+ (UIBarButtonItemGroup *)movableGroupWithCustomizationIdentifier:(NSString *)customizationIdentifier representativeItem:(nullable UIBarButtonItem *)representativeItem items:(NSArray<UIBarButtonItem *> *)items API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
/// A group the user may add or take away.
+ (UIBarButtonItemGroup *)optionalGroupWithCustomizationIdentifier:(NSString *)customizationIdentifier inDefaultCustomization:(BOOL)inDefaultCustomization representativeItem:(nullable UIBarButtonItem *)representativeItem items:(NSArray<UIBarButtonItem *> *)items API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
/// A group holding one fixed space.
+ (UIBarButtonItemGroup *)groupWithFixedSpace NS_SWIFT_NAME(fixedSpace()) API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(tvos, watchos);

/// The items, in order; setting them takes each from the group it was in.
@property (nonatomic, readwrite, copy) NSArray<UIBarButtonItem *> *barButtonItems;
/// The item shown in place of the others when they do not fit.
@property (nonatomic, readwrite, strong, nullable) UIBarButtonItem *representativeItem;
/// Whether the representative item stands in for the group now; never, as
/// bars here show every item.
@property (nonatomic, readonly, assign, getter=isDisplayingRepresentativeItem) BOOL displayingRepresentativeItem;
/// Whether the group stays even when room is short.
@property (nonatomic, readwrite, assign) BOOL alwaysAvailable API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
/// How the group stands in for itself in an overflow menu.
@property (nonatomic, readwrite, copy, nullable) UIMenuElement *menuRepresentation API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
/// Whether the bar leaves the group out.
@property (nonatomic, readwrite, assign, getter=isHidden) BOOL hidden API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);

@end

/// The group an item is in.
@interface UIBarButtonItem (UIBarButtonItemGroup)
/// The group holding the item, not retained.
@property (nonatomic, weak, readonly, nullable) UIBarButtonItemGroup *buttonGroup API_AVAILABLE(ios(9.0));
@end

/// A count, a short text or a dot shown on a bar button item.
NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
API_AVAILABLE(ios(26.0), macCatalyst(26.0))
@interface UIBarButtonItemBadge : NSObject <NSCopying>
/// A badge showing a text.
+ (instancetype)badgeWithString:(NSString *)stringValue NS_SWIFT_NAME(badgeWithString(_:)) API_AVAILABLE(ios(26.0), macCatalyst(26.0));
/// A badge that is a dot, with no text.
+ (instancetype)indicatorBadge API_AVAILABLE(ios(26.0), macCatalyst(26.0));
/// A dot badge.
- (instancetype)init NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(26.0), macCatalyst(26.0));
/// The text shown, nil for a dot.
@property (nonatomic, readonly, copy, nullable) NSString *stringValue API_AVAILABLE(ios(26.0), macCatalyst(26.0));
/// The badge's fill, nil for the system's.
@property (nonatomic, strong, nullable) UIColor *backgroundColor API_AVAILABLE(ios(26.0), macCatalyst(26.0));
/// The text's color, nil for the system's.
@property (nonatomic, strong, nullable) UIColor *foregroundColor API_AVAILABLE(ios(26.0), macCatalyst(26.0));
/// The text's font, nil for the system's.
@property (nonatomic, strong, nullable) UIFont *font API_AVAILABLE(ios(26.0), macCatalyst(26.0));
/// A badge showing a count that may be negative; `badgeWithCount:` calls it.
+ (instancetype)_compatBadgeWithSignedCount:(NSInteger)count NS_SWIFT_NAME(_compatBadge(signedCount:)) API_AVAILABLE(ios(26.0), macCatalyst(26.0));
@end

/// The count badge. It is declared apart from the class so that Objective-C implements it: the
/// method takes its count as a signed number in the system's UIKit, which the declared type does
/// not say and a Swift implementation cannot give.
API_AVAILABLE(ios(26.0), macCatalyst(26.0))
@interface UIBarButtonItemBadge (UIBarButtonItemBadgeCount)
/// A badge showing a number, written for the current locale.
+ (instancetype)badgeWithCount:(NSUInteger)count NS_SWIFT_NAME(badgeWithCount(_:)) API_AVAILABLE(ios(26.0), macCatalyst(26.0));
@end

/// A badge on a bar button item.
@interface UIBarButtonItem (Badging)
/// The item's badge, nil for none.
@property (nonatomic, readwrite, nullable, strong) UIBarButtonItemBadge *badge NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(tvos, watchos);
@end

NS_ASSUME_NONNULL_END
