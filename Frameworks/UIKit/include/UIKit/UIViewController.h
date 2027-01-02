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
    UIModalPresentationPageSheet API_AVAILABLE(ios(3.2), macCatalyst(13.1)) = 1,
    /// A smaller sheet, centered, sized for a form.
    UIModalPresentationFormSheet API_AVAILABLE(ios(3.2), macCatalyst(13.1)) = 2,
    /// Covers only the view of the controller that defines the context.
    UIModalPresentationCurrentContext API_AVAILABLE(ios(3.2), macCatalyst(13.1)) = 3,
    /// Placed by a custom transition delegate.
    UIModalPresentationCustom API_AVAILABLE(ios(7.0), macCatalyst(13.1)) = 4,
    /// Covers the whole screen, leaving what is underneath in place.
    UIModalPresentationOverFullScreen API_AVAILABLE(ios(8.0), macCatalyst(13.1)) = 5,
    /// Covers the context's view, leaving what is underneath in place.
    UIModalPresentationOverCurrentContext API_AVAILABLE(ios(8.0), macCatalyst(13.1)) = 6,
    /// A bubble pointing at a view or bar item.
    UIModalPresentationPopover API_AVAILABLE(ios(8.0), macCatalyst(13.1)) = 7,
    /// No style; not a valid choice for presenting.
    UIModalPresentationNone API_AVAILABLE(ios(7.0), macCatalyst(13.1)) = -1,
    /// The system picks a style; the default.
    UIModalPresentationAutomatic API_AVAILABLE(ios(13.0), macCatalyst(13.1)) = -2,
} NS_SWIFT_NAME(UIModalPresentationStyle);

/// Owns a view and the logic around it: the view is made when first needed,
/// the controller is told as it appears and disappears, and controllers nest
/// as parents and children. It is the responder after its view, so actions
/// and touches the view does not take come to it. Appearance here is driven
/// by a window (the root controller) and by presentation; nothing animates.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(2.0), macCatalyst(13.1))
@interface UIViewController : UIResponder

/// Makes a controller with no nib, through `initWithNibName:bundle:`.
- (instancetype)init;
/// Makes a controller; the nib name and bundle are kept but no nib is read.
- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// A controller read from an archive or a storyboard: its title, styles, restoration identifier and nib name.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(2.0), macCatalyst(13.1));

/// The nib name given at creation.
@property (nullable, nonatomic, readonly, copy) NSString *nibName API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// The nib bundle given at creation.
@property (nullable, nonatomic, readonly, strong) NSBundle *nibBundle API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// A name for the controller's content, of the app's choosing.
@property (nullable, nonatomic, copy) NSString *title API_AVAILABLE(ios(2.0), macCatalyst(13.1));

// MARK: The view

/// The controller's view. Asking for it makes it, if there is none yet, with
/// `loadView` and then `viewDidLoad`; a view can also be set directly, and
/// setting nil lets the view go.
@property (null_resettable, nonatomic, strong) UIView *view API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Whether the view exists already.
@property (nonatomic, readonly, getter=isViewLoaded) BOOL viewLoaded API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// The view if it exists, without making it.
@property (nullable, nonatomic, readonly, strong) UIView *viewIfLoaded API_AVAILABLE(ios(9.0), macCatalyst(13.1));
/// Makes the view now if it is not made yet.
- (void)loadViewIfNeeded API_AVAILABLE(ios(9.0), macCatalyst(13.1));
/// Makes the controller's view and sets `view`; a subclass overrides it. The
/// default makes a plain view the size of the screen.
- (void)loadView API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Called once the view is made; does nothing unless overridden.
- (void)viewDidLoad API_AVAILABLE(ios(2.0), macCatalyst(13.1));

// MARK: Appearance

/// Called as the view is about to be on screen; an override calls super.
/// The appearance hooks do nothing here unless overridden.
- (void)viewWillAppear:(BOOL)animated API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Called once the view is on screen.
- (void)viewDidAppear:(BOOL)animated API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Called as the view is about to leave the screen.
- (void)viewWillDisappear:(BOOL)animated API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Called once the view has left the screen.
- (void)viewDidDisappear:(BOOL)animated API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Called before each layout of the controller's view; does nothing
/// unless overridden.
- (void)viewWillLayoutSubviews API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// Called after each layout of the controller's view; does nothing unless
/// overridden.
- (void)viewDidLayoutSubviews API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// Whether the view has appeared and not yet begun to disappear.
@property (nonatomic, readonly, getter=isViewAppeared) BOOL viewAppeared;

// MARK: Containment

/// The children of this controller, in the order they were added.
@property (nonatomic, readonly) NSArray<__kindof UIViewController *> *childViewControllers NS_SWIFT_NAME(children) API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// Makes a controller a child (taking it from its old parent) and tells it
/// it will move to this parent. The child's view is the caller's to place.
- (void)addChildViewController:(UIViewController *)childController NS_SWIFT_NAME(addChild(_:)) API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// Takes the controller out of its parent, then tells it it did move to none.
- (void)removeFromParentViewController NS_SWIFT_NAME(removeFromParent()) API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// Called as a controller is about to move to a parent (nil for none);
/// does nothing unless overridden.
- (void)willMoveToParentViewController:(nullable UIViewController *)parent NS_SWIFT_NAME(willMove(toParent:)) API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// Called after a controller moved to a parent (nil for none); the caller
/// of `addChild:` sends it. Does nothing unless overridden.
- (void)didMoveToParentViewController:(nullable UIViewController *)parent NS_SWIFT_NAME(didMove(toParent:)) API_AVAILABLE(ios(5.0), macCatalyst(13.1));

// MARK: Presentation

/// How this controller covers the screen when it is presented; automatic
/// by default.
@property (nonatomic, assign) UIModalPresentationStyle modalPresentationStyle API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// The controller presented from this one.
@property (nullable, nonatomic, readonly) UIViewController *presentedViewController NS_SWIFT_NAME(presentedViewController) API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// The controller this one is presented from; not retained.
@property (nullable, nonatomic, readonly) UIViewController *presentingViewController NS_SWIFT_NAME(presentingViewController) API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// Presents a controller: its view is put over the window, and it appears.
/// Nothing animates, so the completion runs right away. A controller that
/// is already presenting, or one that is already presented, is refused.
- (void)presentViewController:(UIViewController *)viewControllerToPresent animated:(BOOL)flag completion:(void (^_Nullable)(void))completion API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// Dismisses what this controller presented, with everything above it, or
/// this controller itself if it was presented and presented nothing.
- (void)dismissViewControllerAnimated:(BOOL)flag completion:(void (^_Nullable)(void))completion API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// Whether the controller is in the middle of being presented.
@property (nonatomic, readonly, getter=isBeingPresented) BOOL beingPresented API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// Whether the controller is in the middle of being dismissed.
@property (nonatomic, readonly, getter=isBeingDismissed) BOOL beingDismissed API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// Whether the controller was just added to a parent and has not finished
/// appearing there.
@property (nonatomic, readonly, getter=isMovingToParentViewController) BOOL movingToParentViewController API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// Whether the controller is being taken out of its parent.
@property (nonatomic, readonly, getter=isMovingFromParentViewController) BOOL movingFromParentViewController API_AVAILABLE(ios(5.0), macCatalyst(13.1));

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
/// Whether the controller has appeared or is about to, and was not told
/// that it goes.
- (BOOL)_compatIsShown;

@end

/// The references a controller keeps without retaining them. The accessors
/// are written in Objective-C (UnretainedReferences.m), so that the runtime
/// reports the property as weak.
@interface UIViewController (UnretainedReferences)
/// The controller this one is a child of; not retained, and nil once it is
/// freed.
@property (nullable, nonatomic, weak, readonly) UIViewController *parentViewController NS_SWIFT_NAME(parent) API_AVAILABLE(ios(2.0), macCatalyst(13.1));
@end

NS_ASSUME_NONNULL_END
