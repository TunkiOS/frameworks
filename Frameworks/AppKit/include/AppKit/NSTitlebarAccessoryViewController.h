#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSViewController.h>
#import <AppKit/NSWindow.h>
#import <AppKit/NSAnimation.h>
#import <AppKit/NSSplitViewController.h>

NS_ASSUME_NONNULL_BEGIN

/// A view controller whose view a window shows in or under its title bar, at
/// the side its layout attribute names.
NS_SWIFT_UI_ACTOR
@interface NSTitlebarAccessoryViewController : NSViewController

/// Where the view goes: the bottom (under the title bar), the left or the right, or the leading or trailing side.
@property NSLayoutAttribute layoutAttribute;
/// The least height the view keeps in full screen.
@property CGFloat fullScreenMinHeight;
/// Whether the view is hidden.
@property (getter=isHidden) BOOL hidden;
/// Whether the window sizes the view to fit.
@property BOOL automaticallyAdjustsSize;
/// Called before the view goes on screen; does nothing.
- (void)viewWillAppear;
/// Called after the view went on screen; does nothing.
- (void)viewDidAppear;
/// Called after the view left the screen; does nothing.
- (void)viewDidDisappear;
/// The edge effect the controller would like the window's scroll views to show under it.
@property (strong) NSScrollEdgeEffectStyle *preferredScrollEdgeEffectStyle API_AVAILABLE(macos(26.1)) API_UNAVAILABLE(macCatalyst);

@end

/// The accessories of a window's title bar.
@interface NSWindow (NSTitlebarAccessories)

/// The accessories, in order; setting them replaces the old ones.
@property (copy) NSArray<__kindof NSTitlebarAccessoryViewController *> *titlebarAccessoryViewControllers;
/// Puts an accessory last.
- (void)addTitlebarAccessoryViewController:(NSTitlebarAccessoryViewController *)childViewController;
/// Puts an accessory at the index.
- (void)insertTitlebarAccessoryViewController:(NSTitlebarAccessoryViewController *)childViewController atIndex:(NSInteger)index;
/// Takes out the accessory at the index.
- (void)removeTitlebarAccessoryViewControllerAtIndex:(NSInteger)index;

@end

/// An accessory as an animatable property container and an animation delegate.
@interface NSTitlebarAccessoryViewController (NSTitlebarAccessoryAnimatablePropertyContainer) <NSAnimationDelegate, NSAnimatablePropertyContainer>
@end

NS_ASSUME_NONNULL_END
