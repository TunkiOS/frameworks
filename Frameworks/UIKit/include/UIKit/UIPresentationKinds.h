#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIView.h>
#import <UIKit/UIViewController.h>
#import <UIKit/UIPresentationController.h>
#import <UIKit/UIViewControllerTransitioning.h>
#import <UIKit/UIStoryboardSegue.h>
#import <UIKit/UIBarButtonItem.h>
#import <UIKit/UISheetPresentationController.h>

@class UIColor, UITraitCollection, UIZoomTransitionOptions, UIZoomTransitionSourceViewProviderContext;
@class UIVisualEffect;
@protocol UIPopoverPresentationControllerDelegate, UIPopoverPresentationControllerSourceItem, UISheetPresentationControllerDelegate;
@protocol UISheetPresentationControllerDetentResolutionContext, UIPopoverControllerDelegate, UITimingCurveProvider;
@protocol UIPopoverBackgroundViewMethods;

NS_ASSUME_NONNULL_BEGIN

/// The sizes and changes a presentation controller hears about as a content container.
@interface UIPresentationController (UIKitPresentationContentContainer)
/// The size the presentation's content prefers; zero by default.
@property (nonatomic, readonly) CGSize preferredContentSize;
/// Called when the presented controller's preferred size changes; does nothing by default.
- (void)preferredContentSizeDidChangeForChildContentContainer:(id <UIContentContainer>)container;
/// Called when the presented view's fitting size changes; does nothing by default.
- (void)systemLayoutFittingSizeDidChangeForChildContentContainer:(id <UIContentContainer>)container;
/// The size the presented controller gets in a container of a size: the container's size by default.
- (CGSize)sizeForChildContentContainer:(id <UIContentContainer>)container withParentContainerSize:(CGSize)parentSize;
/// Called before the container's size changes: tells the presented controller.
- (void)viewWillTransitionToSize:(CGSize)size withTransitionCoordinator:(id <UIViewControllerTransitionCoordinator>)coordinator;
/// Called before the container's traits change: tells the presented controller.
- (void)willTransitionToTraitCollection:(UITraitCollection *)newCollection withTransitionCoordinator:(id <UIViewControllerTransitionCoordinator>)coordinator;
@end

/// What is behind the presented view.
@interface UIPresentationController (UIPresentationBackground)
/// The visual effect behind the presented view of a sheet or popover; nil, the default, for none.
@property (nonatomic, strong, nullable) UIVisualEffect *backgroundEffect API_AVAILABLE(ios(26.1));
@end

/// The directions a popover's arrow can point.
typedef NS_OPTIONS(NSUInteger, UIPopoverArrowDirection) {
    /// Up.
    UIPopoverArrowDirectionUp = 1UL << 0,
    /// Down.
    UIPopoverArrowDirectionDown = 1UL << 1,
    /// Left.
    UIPopoverArrowDirectionLeft = 1UL << 2,
    /// Right.
    UIPopoverArrowDirectionRight = 1UL << 3,
    /// Any of the four.
    UIPopoverArrowDirectionAny = UIPopoverArrowDirectionUp | UIPopoverArrowDirectionDown | UIPopoverArrowDirectionLeft | UIPopoverArrowDirectionRight,
    /// Not yet known: the popover is not shown.
    UIPopoverArrowDirectionUnknown = NSUIntegerMax
} API_UNAVAILABLE(watchos);

/// The presentation controller of a popover: where it points from, its arrow and the views around it.
API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UIPopoverPresentationController : UIPresentationController
/// The object told about the popover.
@property (nullable, nonatomic, weak) id <UIPopoverPresentationControllerDelegate> delegate;
/// The directions the arrow may point; any by default.
@property (nonatomic, assign) UIPopoverArrowDirection permittedArrowDirections;
/// The view the popover points at.
@property (nullable, nonatomic, strong) UIView *sourceView;
/// The rectangle of the source view the popover points at; null until set.
@property (nonatomic, assign) CGRect sourceRect;
/// Whether the popover may cover the source rectangle; NO by default.
@property (nonatomic, assign) BOOL canOverlapSourceViewRect API_AVAILABLE(ios(9.0));
/// The item the popover points at, a view or a bar item.
@property (nullable, nonatomic, strong) id <UIPopoverPresentationControllerSourceItem> sourceItem API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
/// The bar button the popover points at.
@property (nullable, nonatomic, strong) UIBarButtonItem *barButtonItem API_DEPRECATED_WITH_REPLACEMENT("sourceItem", ios(8.0, API_TO_BE_DEPRECATED), visionos(1.0, API_TO_BE_DEPRECATED)) API_UNAVAILABLE(watchos);
/// The direction the arrow points; unknown until the popover is shown.
@property (nonatomic, readonly) UIPopoverArrowDirection arrowDirection;
/// Views the user can use while the popover is up.
@property (nullable, nonatomic, copy) NSArray<UIView *> *passthroughViews;
/// The popover's background color; nil for the default.
@property (nullable, nonatomic, copy) UIColor *backgroundColor API_UNAVAILABLE(visionos);
/// The margins kept between the popover and the edges of the screen.
@property (nonatomic, readwrite) UIEdgeInsets popoverLayoutMargins API_UNAVAILABLE(visionos);
/// The class of the popover's background view; nil for the default.
@property (nullable, nonatomic, readwrite, strong) Class <UIPopoverBackgroundViewMethods> popoverBackgroundViewClass;
/// The sheet presentation controller the popover becomes in a compact environment.
@property (nonatomic, readonly, strong) UISheetPresentationController *adaptiveSheetPresentationController API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos, visionos);
@end

/// The medium detent's name.
extern const UISheetPresentationControllerDetentIdentifier UISheetPresentationControllerDetentIdentifierMedium API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos, visionos);
/// The large detent's name.
extern const UISheetPresentationControllerDetentIdentifier UISheetPresentationControllerDetentIdentifierLarge API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos, visionos);
/// The value a custom detent returns to be left out.
extern const CGFloat UISheetPresentationControllerDetentInactive API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos, visionos) NS_REFINED_FOR_SWIFT;
/// The value that asks for the system's corner radius.
extern const CGFloat UISheetPresentationControllerAutomaticDimension API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos) NS_REFINED_FOR_SWIFT;

/// Where a sheet goes when it is not edge to edge.
typedef NS_ENUM(NSInteger, UISheetPresentationControllerPlacement) {
    /// The system decides.
    UISheetPresentationControllerPlacementAutomatic,
    /// Along the leading edge.
    UISheetPresentationControllerPlacementLeading API_UNAVAILABLE(tvos, visionos),
    /// In the middle.
    UISheetPresentationControllerPlacementCenter API_UNAVAILABLE(tvos, visionos),
    /// Along the trailing edge.
    UISheetPresentationControllerPlacementTrailing API_UNAVAILABLE(tvos, visionos),
} NS_SWIFT_NAME(UISheetPresentationController.Placement) API_AVAILABLE(ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);

/// A height a sheet rests at: medium, large or one a block works out.
API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos, visionos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(UISheetPresentationController.Detent)
@interface UISheetPresentationControllerDetent : NSObject
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// About half the screen's height; a new detent each time.
+ (instancetype)mediumDetent;
/// The full height; a new detent each time.
+ (instancetype)largeDetent;
/// A height a block works out; with no identifier, a unique one is made.
+ (instancetype)customDetentWithIdentifier:(nullable UISheetPresentationControllerDetentIdentifier)identifier resolver:(CGFloat (^)(id <UISheetPresentationControllerDetentResolutionContext> context))resolver API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos, visionos) NS_REFINED_FOR_SWIFT;
/// The detent's name.
@property (nonatomic, strong, readonly) UISheetPresentationControllerDetentIdentifier identifier API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos, visionos);
/// The visual effect behind the sheet while it rests at the detent; nil, the default, for the presentation controller's.
@property (nonatomic, strong, nullable) UIVisualEffect *backgroundEffect API_AVAILABLE(ios(26.1));
/// The height of the detent in a context.
- (CGFloat)resolvedValueInContext:(id <UISheetPresentationControllerDetentResolutionContext>)context API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos, visionos) NS_REFINED_FOR_SWIFT;
@end

/// The presentation controller of a sheet: its detents, grabber, corners and the detent it rests at.
API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UISheetPresentationController : UIPresentationController
/// The object told about the sheet.
@property (nonatomic, weak, nullable) id <UISheetPresentationControllerDelegate> delegate;
/// The view the sheet comes from, which it is centred over as far as the window has room.
@property (nonatomic, strong, nullable) UIView *sourceView;
/// Where the sheet goes; automatic by default.
@property (nonatomic) UISheetPresentationControllerPlacement preferredPlacement API_AVAILABLE(ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
/// Whether the sheet is sized like a page; YES for a page sheet by default.
@property (nonatomic) BOOL prefersPageSizing API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(tvos, watchos);
/// Whether the sheet sits on the bottom edge in a compact height; NO by default.
@property (nonatomic) BOOL prefersEdgeAttachedInCompactHeight;
/// Whether an edge-attached sheet takes its width from the preferred content size; NO by default.
@property (nonatomic) BOOL widthFollowsPreferredContentSizeWhenEdgeAttached;
/// Whether the sheet shows a grabber; NO by default.
@property (nonatomic) BOOL prefersGrabberVisible API_UNAVAILABLE(visionos);
/// The corner radius the sheet prefers; the system's by default.
@property (nonatomic) CGFloat preferredCornerRadius API_UNAVAILABLE(visionos) NS_REFINED_FOR_SWIFT;
/// The heights the sheet rests at; large only by default. The list may not be empty.
@property (nonatomic, copy) NSArray<UISheetPresentationControllerDetent *> *detents API_UNAVAILABLE(visionos);
/// Works out the custom detents' heights again.
- (void)invalidateDetents API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos, visionos);
/// The detent the sheet rests at; nil for the smallest.
@property (nonatomic, copy, nullable) UISheetPresentationControllerDetentIdentifier selectedDetentIdentifier API_UNAVAILABLE(visionos);
/// The largest detent at which the view behind is not dimmed; nil to dim at every detent.
@property (nonatomic, copy, nullable) UISheetPresentationControllerDetentIdentifier largestUndimmedDetentIdentifier API_UNAVAILABLE(visionos);
/// Whether scrolling at the edge of the content grows the sheet; YES by default.
@property (nonatomic) BOOL prefersScrollingExpandsWhenScrolledToEdge API_UNAVAILABLE(visionos);
/// Runs changes to the sheet's properties, animating them.
- (void)animateChanges:(void (NS_NOESCAPE ^)(void))changes;
@end

/// A transition the system presents a controller with.
API_AVAILABLE(ios(18.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIViewController.Transition)
@interface UIViewControllerTransition : NSObject
/// A zoom from a view the block gives.
+ (instancetype)zoomWithOptions:(nullable UIZoomTransitionOptions *)options sourceViewProvider:(UIView * _Nullable (^)(UIZoomTransitionSourceViewProviderContext *))sourceViewProvider NS_REFINED_FOR_SWIFT;
/// A zoom from a bar button the block gives.
+ (instancetype)zoomWithOptions:(nullable UIZoomTransitionOptions *)options sourceBarButtonItemProvider:(UIBarButtonItem * _Nullable (^)(UIZoomTransitionSourceViewProviderContext *))sourceBarButtonItemProvider API_AVAILABLE(ios(26.0)) NS_REFINED_FOR_SWIFT;
/// A slide up from the bottom.
+ (instancetype)coverVerticalTransition NS_REFINED_FOR_SWIFT;
/// A flip about the vertical axis.
+ (instancetype)flipHorizontalTransition NS_REFINED_FOR_SWIFT;
/// A fade.
+ (instancetype)crossDissolveTransition NS_REFINED_FOR_SWIFT;
/// A page curl.
+ (instancetype)partialCurlTransition NS_REFINED_FOR_SWIFT;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/// An interactive transition driven by a percentage: the animator's animations follow the value given, then
/// finish or go back.
API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIPercentDrivenInteractiveTransition : NSObject <UIViewControllerInteractiveTransitioning>
/// The animator's duration; zero before the transition starts.
@property (readonly) CGFloat duration;
/// How far the transition has gone, from 0 to 1.
@property (readonly) CGFloat percentComplete;
/// How fast the rest of the transition runs once released; 1 by default.
@property (nonatomic, assign) CGFloat completionSpeed;
/// The curve of the rest of the transition once released.
@property (nonatomic, assign) UIViewAnimationCurve completionCurve;
/// The timing curve of the rest of the transition once released; nil for the completion curve.
@property (nullable, nonatomic, strong) id <UITimingCurveProvider> timingCurve API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);
/// Whether the transition starts interactive; YES by default.
@property (nonatomic) BOOL wantsInteractiveStart API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);
/// Stops the transition where it is, to drive it.
- (void)pauseInteractiveTransition API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);
/// Moves the transition to a fraction of the way.
- (void)updateInteractiveTransition:(CGFloat)percentComplete;
/// Takes the transition back to where it started.
- (void)cancelInteractiveTransition;
/// Takes the transition to its end.
- (void)finishInteractiveTransition;
@end

/// What a popover background view class says about its arrow and content.
API_UNAVAILABLE(watchos)
@protocol UIPopoverBackgroundViewMethods
/// The width of the arrow's base.
+ (CGFloat)arrowBase API_UNAVAILABLE(visionos);
/// The insets of the content inside the background.
+ (UIEdgeInsets)contentViewInsets;
/// The arrow's height.
+ (CGFloat)arrowHeight API_UNAVAILABLE(visionos);
@end

/// The background of a popover, which a subclass draws: the arrow's members must be overridden.
API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(watchos)
@interface UIPopoverBackgroundView : UIView <UIPopoverBackgroundViewMethods>
/// A background view at a frame.
- (instancetype)initWithFrame:(CGRect)frame NS_DESIGNATED_INITIALIZER;
/// A background view from an archive: an empty one, as views are not read from archives here.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Where the arrow is along its edge; a subclass keeps it.
@property (nonatomic, readwrite) CGFloat arrowOffset API_UNAVAILABLE(visionos);
/// The direction the arrow points; a subclass keeps it.
@property (nonatomic, readwrite) UIPopoverArrowDirection arrowDirection;
/// Whether the content gets the default inset look; YES by default.
@property (class, nonatomic, readonly) BOOL wantsDefaultContentAppearance API_DEPRECATED("No longer supported", ios(6.0, 13.0)) API_UNAVAILABLE(visionos, watchos);
@end

/// The old popover: a controller shown in a popover, now done through a popover presentation.
API_DEPRECATED("UIPopoverController is deprecated. Popovers are now implemented as UIViewController presentations. Use a modal presentation style of UIModalPresentationPopover and UIPopoverPresentationController.", ios(3.2, 9.0)) API_UNAVAILABLE(visionos, watchos) NS_SWIFT_UI_ACTOR
@interface UIPopoverController : NSObject
/// A popover for a controller.
- (instancetype)initWithContentViewController:(UIViewController *)viewController;
/// The object told about the popover.
@property (nullable, nonatomic, weak) id <UIPopoverControllerDelegate> delegate;
/// The controller shown in the popover.
@property (nonatomic, strong) UIViewController *contentViewController;
/// Changes the controller shown.
- (void)setContentViewController:(UIViewController *)viewController animated:(BOOL)animated;
/// The size of the popover's content; zero for the controller's own.
@property (nonatomic) CGSize popoverContentSize NS_SWIFT_NAME(contentSize);
/// Changes the size of the popover's content.
- (void)setPopoverContentSize:(CGSize)size animated:(BOOL)animated NS_SWIFT_NAME(setContentSize(_:animated:));
/// Whether the popover is up.
@property (nonatomic, readonly, getter=isPopoverVisible) BOOL popoverVisible NS_SWIFT_NAME(isVisible);
/// The direction the arrow points; unknown while the popover is not up.
@property (nonatomic, readonly) UIPopoverArrowDirection popoverArrowDirection NS_SWIFT_NAME(arrowDirection);
/// Views the user can use while the popover is up.
@property (nullable, nonatomic, copy) NSArray<__kindof UIView *> *passthroughViews;
/// Presents the content controller as a popover pointing at a rectangle of a view.
- (void)presentPopoverFromRect:(CGRect)rect inView:(UIView *)view permittedArrowDirections:(UIPopoverArrowDirection)arrowDirections animated:(BOOL)animated NS_SWIFT_NAME(present(from:in:permittedArrowDirections:animated:));
/// Presents the content controller as a popover pointing at a bar button.
- (void)presentPopoverFromBarButtonItem:(UIBarButtonItem *)item permittedArrowDirections:(UIPopoverArrowDirection)arrowDirections animated:(BOOL)animated NS_SWIFT_NAME(present(from:permittedArrowDirections:animated:));
/// Dismisses the popover.
- (void)dismissPopoverAnimated:(BOOL)animated NS_SWIFT_NAME(dismiss(animated:));
/// The popover's background color.
@property (nullable, nonatomic, copy) UIColor *backgroundColor API_AVAILABLE(ios(7.0));
/// The margins kept between the popover and the edges of the screen.
@property (nonatomic, readwrite) UIEdgeInsets popoverLayoutMargins NS_SWIFT_NAME(layoutMargins) API_AVAILABLE(ios(5.0));
/// The class of the popover's background view.
@property (nullable, nonatomic, readwrite, strong) Class popoverBackgroundViewClass NS_SWIFT_NAME(backgroundViewClass) API_AVAILABLE(ios(5.0));
@end

/// The old popover segue, which shows its destination in a popover controller.
API_DEPRECATED("Access destinationViewController.popoverPresentationController from your segue's performHandler or override of -perform", ios(5.0, 9.0)) API_UNAVAILABLE(visionos, watchos) NS_SWIFT_UI_ACTOR
@interface UIStoryboardPopoverSegue : UIStoryboardSegue
/// The popover controller the destination is shown in.
@property (nonatomic, strong, readonly) UIPopoverController *popoverController;
@end

@class UIFocusUpdateContext, UIFocusAnimationCoordinator;
@protocol UIFocusEnvironment, UIFocusItemContainer;

/// A presentation controller as focus sees it: it leads focus to the controller it presents.
@interface UIPresentationController (UIKitPresentationFocus)
/// The presented controller.
@property (nonatomic, copy, readonly) NSArray<id<UIFocusEnvironment>> *preferredFocusEnvironments;
/// The view the container sits in.
@property (nonatomic, weak, readonly, nullable) id<UIFocusEnvironment> parentFocusEnvironment;
/// None: the presented controller's view holds the items.
@property (nonatomic, readonly, nullable) id<UIFocusItemContainer> focusItemContainer;
/// Asks for focus to be looked at again; with no focus engine here nothing moves.
- (void)setNeedsFocusUpdate;
/// Looks at focus now; with no focus engine here nothing moves.
- (void)updateFocusIfNeeded;
/// Whether focus may move as the context describes; yes.
- (BOOL)shouldUpdateFocusInContext:(UIFocusUpdateContext *)context;
/// Called after focus moved; does nothing.
- (void)didUpdateFocusInContext:(UIFocusUpdateContext *)context withAnimationCoordinator:(UIFocusAnimationCoordinator *)coordinator;
@end

NS_ASSUME_NONNULL_END
