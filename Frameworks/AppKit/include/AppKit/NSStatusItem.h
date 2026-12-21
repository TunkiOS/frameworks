#import <Foundation/Foundation.h>
#import <AppKit/NSEvent.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSAttributedString;
@class NSStatusBarButton;
@class NSStatusBar;
@class NSStatusItem;
@class NSStatusItemExpandedInterfaceSession;
@class NSImage;
@class NSMenu;
@class NSView;

NS_ASSUME_NONNULL_BEGIN

/// The name a status item's place in the bar is saved under.
typedef NSString *NSStatusItemAutosaveName NS_SWIFT_BRIDGED_TYPEDEF NS_SWIFT_NAME(NSStatusItem.AutosaveName);

/// The length that sizes a status item to what it shows.
static const CGFloat NSVariableStatusItemLength NS_SWIFT_NAME(NSStatusItem.variableLength) = -1.0;
/// The length that makes a status item as wide as the bar is thick.
static const CGFloat NSSquareStatusItemLength NS_SWIFT_NAME(NSStatusItem.squareLength) = -2.0;

/// What the user may do with a status item.
typedef NS_OPTIONS(NSUInteger, NSStatusItemBehavior) {
    /// The user may take the item out of the bar.
    NSStatusItemBehaviorRemovalAllowed = (1 << 1),
    /// Taking the item out of the bar quits the app; it implies that removal is allowed.
    NSStatusItemBehaviorTerminationOnRemoval = (1 << 2),
} NS_SWIFT_NAME(NSStatusItem.Behavior);

/// The object told when a status item's expanded interface opens and closes.
@protocol NSStatusItemExpandedInterfaceDelegate <NSObject>
@required
/// The item's expanded interface opened.
- (void)statusItem:(NSStatusItem *)statusItem didBeginExpandedInterfaceSession:(NSStatusItemExpandedInterfaceSession *)expandedInterfaceSession;
/// The item's expanded interface closed.
- (void)statusItemDidEndExpandedInterfaceSession:(NSStatusItem *)statusItem animated:(BOOL)animated;
@end

/// An item in a status bar: a button, or a view of the app's, with an
/// optional menu.
@interface NSStatusItem : NSObject

/// The bar the item was made in.
@property (readonly, weak) NSStatusBar *statusBar;
/// The room the item takes: a width in points, or the variable or square length.
@property CGFloat length;
/// The menu a click on the item opens.
@property (nullable, strong) NSMenu *menu;
/// The button the item shows, or nil while the item shows a view of its own.
@property (nullable, readonly, strong) NSStatusBarButton *button;
/// What the user may do with the item.
@property (assign) NSStatusItemBehavior behavior;
/// Whether the item is shown.
@property (assign, getter=isVisible) BOOL visible;
/// The name the item's place is saved under; setting nil brings back the one it was given.
@property (null_resettable, copy) NSStatusItemAutosaveName autosaveName;
/// The object told about the item's expanded interface.
@property (nullable, weak) id<NSStatusItemExpandedInterfaceDelegate> expandedInterfaceDelegate;
/// The expanded interface open now, or nil.
@property (nullable, readonly, strong) NSStatusItemExpandedInterfaceSession *expandedInterfaceSession;
/// A view the item shows in place of its button.
@property (nullable, strong) NSView *view;
/// The object the button's action goes to.
@property (nullable, weak) id target;
/// The button's action.
@property (nullable) SEL action;

@end

/// The item's older way of being set up, which now goes through its button.
@interface NSStatusItem (NSStatusItemDeprecated)

/// The action sent on a double click.
@property (nullable) SEL doubleAction;
/// The button's title.
@property (nullable, copy) NSString *title;
/// The button's title with attributes.
@property (nullable, copy) NSAttributedString *attributedTitle;
/// The button's image.
@property (nullable, strong) NSImage *image;
/// The button's image while pressed.
@property (nullable, strong) NSImage *alternateImage;
/// Whether the button is enabled.
@property (getter=isEnabled) BOOL enabled;
/// Whether the item is highlighted while clicked.
@property BOOL highlightMode;
/// The button's tool tip.
@property (nullable, copy) NSString *toolTip;
/// Sets the mouse events that send the action; returns the events set before.
- (NSInteger)sendActionOn:(NSEventMask)mask;
/// Draws the bar's background for the item; nothing is drawn here.
- (void)drawStatusBarBackgroundInRect:(NSRect)rect withHighlight:(BOOL)highlight;
/// Opens the menu from the item.
- (void)popUpStatusItemMenu:(NSMenu *)menu;

@end

NS_ASSUME_NONNULL_END
