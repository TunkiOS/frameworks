#import <Foundation/Foundation.h>
#import <UIKit/UIResponder.h>
#import <UIKit/UIView.h>

NS_ASSUME_NONNULL_BEGIN

/// How a presented controller's view covers the screen. Here every style
/// puts the view over the whole window; only full screen also makes the
/// presenting controller disappear.
typedef NS_ENUM(NSInteger, UIModalPresentationStyle) {
    /// Covers the whole screen; the controller underneath disappears.
    UIModalPresentationFullScreen = 0,
    /// A sheet that partly covers what is underneath.
    UIModalPresentationPageSheet = 1,
    /// A smaller sheet, centered, sized for a form.
    UIModalPresentationFormSheet = 2,
    /// Covers only the view of the controller that defines the context.
    UIModalPresentationCurrentContext = 3,
    /// Placed by a custom transition delegate.
    UIModalPresentationCustom = 4,
    /// Covers the whole screen, leaving what is underneath in place.
    UIModalPresentationOverFullScreen = 5,
    /// Covers the context's view, leaving what is underneath in place.
    UIModalPresentationOverCurrentContext = 6,
    /// A bubble pointing at a view or bar item.
    UIModalPresentationPopover = 7,
    /// No style; not a valid choice for presenting.
    UIModalPresentationNone = -1,
    /// The system picks a style; the default.
    UIModalPresentationAutomatic = -2,
} NS_SWIFT_NAME(UIModalPresentationStyle);

/// Owns a view and the logic around it: the view is made when first needed,
/// the controller is told as it appears and disappears, and controllers nest
/// as parents and children. It is the responder after its view, so actions
/// and touches the view does not take come to it. Appearance here is driven
/// by a window (the root controller) and by presentation; nothing animates.
NS_SWIFT_UI_ACTOR
@interface UIViewController : UIResponder

/// Makes a controller with no nib.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a controller; the nib name and bundle are kept but no nib is read.
- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil NS_DESIGNATED_INITIALIZER;
/// A controller read from an archive or a storyboard: its title, styles, restoration identifier and nib name.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The nib name given at creation.
@property (nullable, nonatomic, readonly, copy) NSString *nibName;
/// The nib bundle given at creation.
@property (nullable, nonatomic, readonly, strong) NSBundle *nibBundle;
/// A name for the controller's content, of the app's choosing.
@property (nullable, nonatomic, copy) NSString *title;

// MARK: The view

/// The controller's view. Asking for it makes it, if there is none yet, with
/// `loadView` and then `viewDidLoad`; a view can also be set directly, and
/// setting nil lets the view go.
@property (null_resettable, nonatomic, strong) UIView *view;
/// Whether the view exists already.
@property (nonatomic, readonly, getter=isViewLoaded) BOOL viewLoaded;
/// The view if it exists, without making it.
@property (nullable, nonatomic, readonly, strong) UIView *viewIfLoaded;
/// Makes the view now if it is not made yet.
- (void)loadViewIfNeeded;
/// Makes the controller's view and sets `view`; a subclass overrides it. The
/// default makes a plain view the size of the screen.
- (void)loadView;
/// Called once the view is made; does nothing unless overridden.
- (void)viewDidLoad;

// MARK: Appearance

/// Called as the view is about to be on screen; an override calls super.
/// The appearance hooks do nothing here unless overridden.
- (void)viewWillAppear:(BOOL)animated;
/// Called once the view is on screen.
- (void)viewDidAppear:(BOOL)animated;
/// Called as the view is about to leave the screen.
- (void)viewWillDisappear:(BOOL)animated;
/// Called once the view has left the screen.
- (void)viewDidDisappear:(BOOL)animated;
/// Called before each layout of the controller's view; does nothing
/// unless overridden.
- (void)viewWillLayoutSubviews;
/// Called after each layout of the controller's view; does nothing unless
/// overridden.
- (void)viewDidLayoutSubviews;
/// Whether the view has appeared and not yet begun to disappear.
@property (nonatomic, readonly, getter=isViewAppeared) BOOL viewAppeared;

// MARK: Containment

/// The controller this one is a child of; not retained.
@property (nullable, nonatomic, readonly) UIViewController *parentViewController NS_SWIFT_NAME(parent);
/// The children of this controller, in the order they were added.
@property (nonatomic, readonly) NSArray<__kindof UIViewController *> *childViewControllers NS_SWIFT_NAME(children);
/// Makes a controller a child (taking it from its old parent) and tells it
/// it will move to this parent. The child's view is the caller's to place.
- (void)addChildViewController:(UIViewController *)childController NS_SWIFT_NAME(addChild(_:));
/// Takes the controller out of its parent, then tells it it did move to none.
- (void)removeFromParentViewController NS_SWIFT_NAME(removeFromParent());
/// Called as a controller is about to move to a parent (nil for none);
/// does nothing unless overridden.
- (void)willMoveToParentViewController:(nullable UIViewController *)parent NS_SWIFT_NAME(willMove(toParent:));
/// Called after a controller moved to a parent (nil for none); the caller
/// of `addChild:` sends it. Does nothing unless overridden.
- (void)didMoveToParentViewController:(nullable UIViewController *)parent NS_SWIFT_NAME(didMove(toParent:));

// MARK: Presentation

/// How this controller covers the screen when it is presented; automatic
/// by default.
@property (nonatomic, assign) UIModalPresentationStyle modalPresentationStyle;
/// The controller presented from this one.
@property (nullable, nonatomic, readonly) UIViewController *presentedViewController NS_SWIFT_NAME(presentedViewController);
/// The controller this one is presented from; not retained.
@property (nullable, nonatomic, readonly) UIViewController *presentingViewController NS_SWIFT_NAME(presentingViewController);
/// Presents a controller: its view is put over the window, and it appears.
/// Nothing animates, so the completion runs right away. A controller that
/// is already presenting, or one that is already presented, is refused.
- (void)presentViewController:(UIViewController *)viewControllerToPresent animated:(BOOL)flag completion:(void (^_Nullable)(void))completion;
/// Dismisses what this controller presented, with everything above it, or
/// this controller itself if it was presented and presented nothing.
- (void)dismissViewControllerAnimated:(BOOL)flag completion:(void (^_Nullable)(void))completion;
/// Whether the controller is in the middle of being presented.
@property (nonatomic, readonly, getter=isBeingPresented) BOOL beingPresented;
/// Whether the controller is in the middle of being dismissed.
@property (nonatomic, readonly, getter=isBeingDismissed) BOOL beingDismissed;
/// Whether the controller was just added to a parent and has not finished
/// appearing there.
@property (nonatomic, readonly, getter=isMovingToParentViewController) BOOL movingToParentViewController;
/// Whether the controller is being taken out of its parent.
@property (nonatomic, readonly, getter=isMovingFromParentViewController) BOOL movingFromParentViewController;

// MARK: Code that shows controllers, and the tests

/// Runs the appearance calls for the controller and its children, as a
/// window or a presentation does: every will-appear, then every did-appear.
- (void)_compatAppearAnimated:(BOOL)animated;
/// Runs the disappearance calls for the controller and its children in the
/// same way.
- (void)_compatDisappearAnimated:(BOOL)animated;
/// The children that take part in this controller's appearance: all of them
/// by default; a container that shows only some of its children returns those.
- (NSArray<UIViewController *> *)_compatAppearingChildren;

@end

NS_ASSUME_NONNULL_END
