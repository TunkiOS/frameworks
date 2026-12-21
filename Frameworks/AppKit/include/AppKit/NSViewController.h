#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSPopover.h>
#import <AppKit/NSUserInterfaceItemIdentification.h>
#import <AppKit/NSKeyValueBinding.h>
#import <AppKit/NSNib.h>
#import <AppKit/NSResponder.h>
#import <AppKit/NSStoryboard.h>
#import <AppKit/NSStoryboardSegue.h>

@class NSView, NSWindow;
@protocol NSViewControllerPresentationAnimator;

NS_ASSUME_NONNULL_BEGIN

/// The object in charge of one view: it makes or loads the view when first
/// asked for it, stands in the responder chain right after it, keeps the
/// object the view shows, holds child controllers, and presents other
/// controllers as sheets, windows, popovers or through an animator.
NS_SWIFT_UI_ACTOR
@interface NSViewController : NSResponder <NSEditor, NSSeguePerforming, NSUserInterfaceItemIdentification>

/// Makes a controller whose view comes from the nib of that name in the bundle; with no name, a plain view is made.
- (instancetype)initWithNibName:(nullable NSNibName)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil NS_DESIGNATED_INITIALIZER;
/// Makes a controller from an archive: its nib name and title.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The nib the view is loaded from, if any.
@property (nullable, readonly, copy) NSNibName nibName;
/// The bundle the nib is looked for in.
@property (nullable, readonly, strong) NSBundle *nibBundle;
/// The object the view shows.
@property (nullable, strong) id representedObject;
/// The controller's title; a window's content view controller gives the window its title.
@property (nullable, copy) NSString *title;
/// The view, loaded through -loadView when first asked for.
@property (strong) NSView *view;
/// The view if it has been loaded, without loading it.
@property (nullable, readonly, strong) NSView *viewIfLoaded;

/// Makes the view: from the controller's nib, with the controller as File's
/// Owner, when there is one, else an empty view.
- (void)loadView;
/// Loads the view unless it has been.
- (void)loadViewIfNeeded;
/// Called after the view is loaded; does nothing.
- (void)viewDidLoad;
/// Whether the view has been loaded.
@property (readonly, getter=isViewLoaded) BOOL viewLoaded;
/// Called before the view goes on screen; does nothing.
- (void)viewWillAppear;
/// Called after the view went on screen; does nothing.
- (void)viewDidAppear;
/// Called before the view leaves the screen; does nothing.
- (void)viewWillDisappear;
/// Called after the view left the screen; does nothing.
- (void)viewDidDisappear;
/// The size a container gives the view when it presents it.
@property NSSize preferredContentSize;
/// Called when constraints are updated; does nothing.
- (void)updateViewConstraints;
/// Called before the view lays out its subviews; does nothing.
- (void)viewWillLayout;
/// Called after the view laid out its subviews; does nothing.
- (void)viewDidLayout;
/// Ends editing; there is nothing pending, so it succeeds.
- (BOOL)commitEditing;
/// Drops editing in progress; there is none.
- (void)discardEditing;
/// Ends editing and tells the delegate it succeeded, through the selector given.
- (void)commitEditingWithDelegate:(nullable id)delegate didCommitSelector:(nullable SEL)didCommitSelector contextInfo:(nullable void *)contextInfo;
/// Ends editing; there is nothing pending, so it succeeds and gives no error.
- (BOOL)commitEditingAndReturnError:(NSError **)error NS_SWIFT_NAME(commitEditingWithoutPresentingError());
/// Presents the controller in a popover against the rectangle, its content optionally reaching under the arrow.
- (void)presentViewController:(NSViewController *)viewController asPopoverRelativeToRect:(NSRect)positioningRect ofView:(NSView *)positioningView preferredEdge:(NSRectEdge)preferredEdge behavior:(NSPopoverBehavior)behavior hasFullSizeContent:(BOOL)hasFullSizeContent API_AVAILABLE(macos(14.0));
/// Swaps one child's view for another's in their shared superview; the completion runs afterwards.
- (void)transitionFromViewController:(NSViewController *)fromViewController toViewController:(NSViewController *)toViewController options:(NSViewControllerTransitionOptions)options completionHandler:(void (^ _Nullable)(void))completion API_AVAILABLE(macos(10.10));
/// Where a service's view would like to be on screen; only kept.
@property NSPoint preferredScreenOrigin API_AVAILABLE(macos(10.10));

/// Presents the controller through the animator, which shows it.
- (void)presentViewController:(NSViewController *)viewController animator:(id<NSViewControllerPresentationAnimator>)animator NS_SWIFT_NAME(present(_:animator:));
/// Takes away a controller this one presented, through the way it was shown.
- (void)dismissViewController:(NSViewController *)viewController NS_SWIFT_NAME(dismiss(_:));
/// Takes this controller away from the one that presented it, or closes its window.
- (void)dismissController:(nullable id)sender NS_SWIFT_NAME(dismiss(_:));
/// The controllers this one presented that are still shown.
@property (nullable, readonly) NSArray<__kindof NSViewController *> *presentedViewControllers;
/// The controller that presented this one. Not retained.
@property (nullable, readonly, assign) NSViewController *presentingViewController NS_SWIFT_NAME(presentingViewController);
/// Presents the controller in a sheet on this one's window.
- (void)presentViewControllerAsSheet:(NSViewController *)viewController NS_SWIFT_NAME(presentAsSheet(_:));
/// Presents the controller in a window of its own.
- (void)presentViewControllerAsModalWindow:(NSViewController *)viewController NS_SWIFT_NAME(presentAsModalWindow(_:));
/// Presents the controller in a popover against a rectangle of the view.
- (void)presentViewController:(NSViewController *)viewController asPopoverRelativeToRect:(NSRect)positioningRect ofView:(NSView *)positioningView preferredEdge:(NSRectEdge)preferredEdge behavior:(NSPopoverBehavior)behavior NS_SWIFT_NAME(present(_:asPopoverRelativeTo:of:preferredEdge:behavior:));

/// The controller this one is a child of.
@property (nullable, readonly) NSViewController *parentViewController NS_SWIFT_NAME(parent);
/// The children, in order; setting them replaces the old ones.
@property (copy) NSArray<__kindof NSViewController *> *childViewControllers NS_SWIFT_NAME(children);
/// Puts a child last.
- (void)addChildViewController:(NSViewController *)childViewController NS_SWIFT_NAME(addChild(_:));
/// Leaves the parent.
- (void)removeFromParentViewController NS_SWIFT_NAME(removeFromParent());
/// Puts a child at the index, taking it from its parent first.
- (void)insertChildViewController:(NSViewController *)childViewController atIndex:(NSInteger)index NS_SWIFT_NAME(insertChild(_:at:));
/// Takes out the child at the index.
- (void)removeChildViewControllerAtIndex:(NSInteger)index NS_SWIFT_NAME(removeChild(at:));
/// Called when a child's preferred size changed; does nothing.
- (void)preferredContentSizeDidChangeForViewController:(NSViewController *)viewController;
/// Called before the view is resized by its container; does nothing.
- (void)viewWillTransitionToSize:(NSSize)newSize;
/// The smallest size the view should have.
@property (readonly) NSSize preferredMinimumSize;
/// The largest size the view should have.
@property (readonly) NSSize preferredMaximumSize;

/// The storyboard the controller came from.
@property (nullable, readonly, strong) NSStoryboard *storyboard;
/// Performs the storyboard segue of the identifier, from this controller.
- (void)performSegueWithIdentifier:(NSStoryboardSegueIdentifier)identifier sender:(nullable id)sender;
/// Told before a segue from this controller is performed.
- (void)prepareForSegue:(NSStoryboardSegue *)segue sender:(nullable id)sender;
/// Whether the segue of the identifier should be performed; yes by default.
- (BOOL)shouldPerformSegueWithIdentifier:(NSStoryboardSegueIdentifier)identifier sender:(nullable id)sender;

/// The context of the app extension the controller serves; nil, as no extension runs it here.
@property (readonly, retain, nullable) NSExtensionContext *extensionContext;
/// The view the controller's content was presented from, as the presenter sets it.
@property (strong, nullable) NSView *sourceItemView;

@end

/// A view controller as the principal object of an app extension.
@interface NSViewController (NSExtensionAdditions) <NSExtensionRequestHandling>
/// Keeps the context the extension's request came with.
- (void)beginRequestWithExtensionContext:(NSExtensionContext *)context;
@end

NS_ASSUME_NONNULL_END
