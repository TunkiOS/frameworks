#import <Foundation/Foundation.h>
#import <UIKit/UIResponder.h>
#import <UIKit/UIView.h>

NS_ASSUME_NONNULL_BEGIN

/// How a presented controller's view covers the screen.
typedef NS_ENUM(NSInteger, UIModalPresentationStyle) {
    UIModalPresentationFullScreen = 0,
    UIModalPresentationPageSheet = 1,
    UIModalPresentationFormSheet = 2,
    UIModalPresentationCurrentContext = 3,
    UIModalPresentationCustom = 4,
    UIModalPresentationOverFullScreen = 5,
    UIModalPresentationOverCurrentContext = 6,
    UIModalPresentationPopover = 7,
    UIModalPresentationNone = -1,
    UIModalPresentationAutomatic = -2,
} NS_SWIFT_NAME(UIModalPresentationStyle);

/// Owns a view and the logic around it: the view is made when first needed,
/// the controller is told as it appears and disappears, and controllers nest
/// as parents and children. It is the responder after its view, so actions
/// and touches the view does not take come to it. Appearance here is driven
/// by a window (the root controller) and by presentation; nothing animates.
NS_SWIFT_UI_ACTOR
@interface UIViewController : UIResponder

- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a controller; the nib name and bundle are kept but no nib is read.
- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil NS_DESIGNATED_INITIALIZER;

@property (nullable, nonatomic, readonly, copy) NSString *nibName;
@property (nullable, nonatomic, readonly, strong) NSBundle *nibBundle;
/// A name for the controller's content, of the app's choosing.
@property (nullable, nonatomic, copy) NSString *title;

// MARK: The view

/// The controller's view. Asking for it makes it, if there is none yet, with
/// `loadView` and then `viewDidLoad`; a view can also be set directly.
@property (null_resettable, nonatomic, strong) UIView *view;
/// Whether the view exists already, and the view if it does.
@property (nonatomic, readonly, getter=isViewLoaded) BOOL viewLoaded;
@property (nullable, nonatomic, readonly, strong) UIView *viewIfLoaded;
/// Makes the view now if it is not made yet.
- (void)loadViewIfNeeded;
/// Makes the controller's view and sets `view`; a subclass overrides it. The
/// default makes a plain view the size of the screen.
- (void)loadView;
/// Called once the view is made.
- (void)viewDidLoad;

// MARK: Appearance

/// Called as the view is about to be, has been, is about to stop being, or
/// has stopped being on screen; an override calls super.
- (void)viewWillAppear:(BOOL)animated;
- (void)viewDidAppear:(BOOL)animated;
- (void)viewWillDisappear:(BOOL)animated;
- (void)viewDidDisappear:(BOOL)animated;
/// Called around each layout of the controller's view.
- (void)viewWillLayoutSubviews;
- (void)viewDidLayoutSubviews;
/// Whether the view has appeared and not yet begun to disappear.
@property (nonatomic, readonly, getter=isViewAppeared) BOOL viewAppeared;

// MARK: Containment

/// The controller this one is a child of (not retained), and the children of this one.
@property (nullable, nonatomic, readonly) UIViewController *parentViewController NS_SWIFT_NAME(parent);
@property (nonatomic, readonly, copy) NSArray<__kindof UIViewController *> *childViewControllers NS_SWIFT_NAME(children);
/// Makes a controller a child (taking it from its old parent) and tells it
/// it will move to this parent. The child's view is the caller's to place.
- (void)addChildViewController:(UIViewController *)childController NS_SWIFT_NAME(addChild(_:));
/// Takes the controller out of its parent, then tells it it did move to none.
- (void)removeFromParentViewController NS_SWIFT_NAME(removeFromParent());
/// Called as a controller is about to move, and after it moved, to a parent
/// (nil for none); the caller of `addChild:` calls the second one.
- (void)willMoveToParentViewController:(nullable UIViewController *)parent NS_SWIFT_NAME(willMove(toParent:));
- (void)didMoveToParentViewController:(nullable UIViewController *)parent NS_SWIFT_NAME(didMove(toParent:));

// MARK: Presentation

/// How this controller covers the screen when it is presented.
@property (nonatomic) UIModalPresentationStyle modalPresentationStyle;
/// The controller presented from this one, and the one this one is presented from.
@property (nullable, nonatomic, readonly, strong) UIViewController *presentedViewController NS_SWIFT_NAME(presentedViewController);
@property (nullable, nonatomic, readonly) UIViewController *presentingViewController NS_SWIFT_NAME(presentingViewController);
/// Presents a controller: its view is put over the window, and it appears.
/// Nothing animates, so the completion runs right away.
- (void)presentViewController:(UIViewController *)viewControllerToPresent animated:(BOOL)flag completion:(void (^_Nullable)(void))completion;
/// Dismisses what this controller presented, with everything above it, or
/// this controller itself if it was presented and presented nothing.
- (void)dismissViewControllerAnimated:(BOOL)flag completion:(void (^_Nullable)(void))completion;
/// Whether the controller is in the middle of being presented, dismissed,
/// added to a parent, or removed from one.
@property (nonatomic, readonly, getter=isBeingPresented) BOOL beingPresented;
@property (nonatomic, readonly, getter=isBeingDismissed) BOOL beingDismissed;
@property (nonatomic, readonly, getter=isMovingToParentViewController) BOOL movingToParentViewController;
@property (nonatomic, readonly, getter=isMovingFromParentViewController) BOOL movingFromParentViewController;

// MARK: Code that shows controllers, and the tests

/// Runs the appearance or disappearance calls for the controller and its
/// children, as a window or a presentation does.
- (void)_compatAppearAnimated:(BOOL)animated;
- (void)_compatDisappearAnimated:(BOOL)animated;
/// The children that take part in this controller's appearance: all of them
/// by default; a container that shows only some of its children returns those.
- (NSArray<UIViewController *> *)_compatAppearingChildren;

@end

NS_ASSUME_NONNULL_END
