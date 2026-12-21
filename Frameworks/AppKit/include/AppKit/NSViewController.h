#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSNib.h>
#import <AppKit/NSResponder.h>
#import <AppKit/NSStoryboard.h>
#import <AppKit/NSStoryboardSegue.h>

NS_ASSUME_NONNULL_BEGIN

@class NSView;

/// Manages a view that is loaded on first use, from a nib named for the
/// controller or from the storyboard the controller came from.
NS_SWIFT_UI_ACTOR
@interface NSViewController : NSResponder

/// Makes a controller whose view is in the nib of that name in the bundle;
/// with no name, the nib named for the controller's class, if there is one.
- (instancetype)initWithNibName:(nullable NSNibName)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil NS_DESIGNATED_INITIALIZER;
/// Makes a controller from an archive, as a storyboard's scene holds one.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The name of the nib the view is loaded from.
@property (nullable, readonly, copy) NSNibName nibName;
/// The bundle the nib is looked for in.
@property (nullable, readonly, strong) NSBundle *nibBundle;
/// The object the view shows.
@property (nullable, strong) id representedObject;
/// The controller's title.
@property (nullable, copy) NSString *title;
/// The view, loaded through -loadView the first time it is asked for.
@property (strong) NSView *view;
/// The view if it has been loaded, else nil.
@property (nullable, readonly, strong) NSView *viewIfLoaded;
/// Whether the view has been loaded.
@property (readonly, getter=isViewLoaded) BOOL viewLoaded NS_SWIFT_NAME(isViewLoaded);
/// The storyboard the controller came from.
@property (nullable, readonly, strong) NSStoryboard *storyboard;
/// The size the controller would like its view to have.
@property NSSize preferredContentSize;

/// Loads the view from the controller's nib with the controller as File's Owner.
- (void)loadView;
/// Loads the view if it has not been loaded yet.
- (void)loadViewIfNeeded;
/// Told after the view has been loaded.
- (void)viewDidLoad;
/// Told before the view appears.
- (void)viewWillAppear;
/// Told after the view appears.
- (void)viewDidAppear;
/// Told before the view disappears.
- (void)viewWillDisappear;
/// Told after the view disappears.
- (void)viewDidDisappear;
/// Told to update the view's constraints.
- (void)updateViewConstraints;
/// Told before the view lays out its subviews.
- (void)viewWillLayout;
/// Told after the view has laid out its subviews.
- (void)viewDidLayout;
/// Ends any editing in progress; yes when it succeeded.
- (BOOL)commitEditing;
/// Throws away any editing in progress.
- (void)discardEditing;

/// The controllers this one contains.
@property (copy) NSArray<__kindof NSViewController *> *childViewControllers NS_SWIFT_NAME(children);
/// The controller this one is a child of.
@property (nullable, readonly) NSViewController *parentViewController NS_SWIFT_NAME(parent);
/// Adds a child controller at the end.
- (void)addChildViewController:(NSViewController *)childViewController NS_SWIFT_NAME(addChild(_:));
/// Takes the controller out of its parent.
- (void)removeFromParentViewController NS_SWIFT_NAME(removeFromParent());
/// Adds a child controller at the index.
- (void)insertChildViewController:(NSViewController *)childViewController atIndex:(NSInteger)index NS_SWIFT_NAME(insertChild(_:at:));
/// Takes out the child controller at the index.
- (void)removeChildViewControllerAtIndex:(NSInteger)index NS_SWIFT_NAME(removeChild(at:));

/// Performs the storyboard segue of the identifier, from this controller.
- (void)performSegueWithIdentifier:(NSStoryboardSegueIdentifier)identifier sender:(nullable id)sender;
/// Told before a segue from this controller is performed.
- (void)prepareForSegue:(NSStoryboardSegue *)segue sender:(nullable id)sender;
/// Whether the segue of the identifier should be performed; yes by default.
- (BOOL)shouldPerformSegueWithIdentifier:(NSStoryboardSegueIdentifier)identifier sender:(nullable id)sender;

@end

NS_ASSUME_NONNULL_END
