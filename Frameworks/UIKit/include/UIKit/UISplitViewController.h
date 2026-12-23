#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIViewController.h>
#import <UIKit/UIPresentationController.h>
#import <UIKit/UIOrientation.h>

@class UIBarButtonItem, UIPopoverController, UISplitViewController;

NS_ASSUME_NONNULL_BEGIN

/// How the side columns sit next to the secondary column.
typedef NS_ENUM(NSInteger, UISplitViewControllerDisplayMode) {
    /// The controller picks a mode for the space it has.
    UISplitViewControllerDisplayModeAutomatic,
    /// Only the secondary column shows.
    UISplitViewControllerDisplayModeSecondaryOnly,
    /// One side column beside the secondary column.
    UISplitViewControllerDisplayModeOneBesideSecondary,
    /// One side column over the secondary column.
    UISplitViewControllerDisplayModeOneOverSecondary API_UNAVAILABLE(visionos),
    /// Two side columns beside the secondary column.
    UISplitViewControllerDisplayModeTwoBesideSecondary API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos),
    /// Two side columns over the secondary column.
    UISplitViewControllerDisplayModeTwoOverSecondary API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(visionos, watchos),
    /// Two side columns that push the secondary column aside.
    UISplitViewControllerDisplayModeTwoDisplaceSecondary API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(visionos, watchos),
    /// The old name of the secondary-only mode.
    UISplitViewControllerDisplayModePrimaryHidden API_DEPRECATED_WITH_REPLACEMENT("UISplitViewControllerDisplayModeSecondaryOnly", ios(8.0, 14.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos) = UISplitViewControllerDisplayModeSecondaryOnly,
    /// The old name of the one-beside mode.
    UISplitViewControllerDisplayModeAllVisible API_DEPRECATED_WITH_REPLACEMENT("UISplitViewControllerDisplayModeOneBesideSecondary", ios(8.0, 14.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos) = UISplitViewControllerDisplayModeOneBesideSecondary,
    /// The old name of the one-over mode.
    UISplitViewControllerDisplayModePrimaryOverlay API_DEPRECATED_WITH_REPLACEMENT("UISplitViewControllerDisplayModeOneOverSecondary", ios(8.0, 14.0)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(watchos) = UISplitViewControllerDisplayModeOneOverSecondary,
} API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UISplitViewController.DisplayMode);

/// The side of the screen the primary column is on.
typedef NS_ENUM(NSInteger, UISplitViewControllerPrimaryEdge) {
    /// The leading side.
    UISplitViewControllerPrimaryEdgeLeading,
    /// The trailing side.
    UISplitViewControllerPrimaryEdgeTrailing,
} API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UISplitViewController.PrimaryEdge);

/// What is drawn behind the primary column.
typedef NS_ENUM(NSInteger, UISplitViewControllerBackgroundStyle) {
    /// Nothing.
    UISplitViewControllerBackgroundStyleNone,
    /// The sidebar background.
    UISplitViewControllerBackgroundStyleSidebar,
} API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UISplitViewController.BackgroundStyle);

/// Whether a split view controller uses the classic interface or columns.
typedef NS_ENUM(NSInteger, UISplitViewControllerStyle) {
    /// The classic interface, set through a list of controllers.
    UISplitViewControllerStyleUnspecified API_DEPRECATED_WITH_REPLACEMENT("UISplitViewControllerStyleDoubleColumn", visionos(1.0, 1.0)),
    /// A primary and a secondary column.
    UISplitViewControllerStyleDoubleColumn,
    /// A primary, a supplementary and a secondary column.
    UISplitViewControllerStyleTripleColumn,
} API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UISplitViewController.Style);

/// The columns of a column-style split view controller.
typedef NS_ENUM(NSInteger, UISplitViewControllerColumn) {
    /// The leading side column.
    UISplitViewControllerColumnPrimary,
    /// The middle column of the triple-column style.
    UISplitViewControllerColumnSupplementary,
    /// The main column.
    UISplitViewControllerColumnSecondary,
    /// The controller shown alone when the split view is collapsed.
    UISplitViewControllerColumnCompact,
    /// The trailing inspector column.
    UISplitViewControllerColumnInspector API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(tvos, visionos, watchos),
} API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UISplitViewController.Column);

/// How side columns share the width with the secondary column.
typedef NS_ENUM(NSInteger, UISplitViewControllerSplitBehavior) {
    /// The controller picks.
    UISplitViewControllerSplitBehaviorAutomatic,
    /// Side by side.
    UISplitViewControllerSplitBehaviorTile,
    /// Over the secondary column.
    UISplitViewControllerSplitBehaviorOverlay API_UNAVAILABLE(visionos),
    /// Pushing the secondary column aside.
    UISplitViewControllerSplitBehaviorDisplace API_UNAVAILABLE(visionos),
} API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UISplitViewController.SplitBehavior);

/// When the button that changes the display mode is shown.
typedef NS_ENUM(NSInteger, UISplitViewControllerDisplayModeButtonVisibility) {
    /// When the controller thinks it is useful.
    UISplitViewControllerDisplayModeButtonVisibilityAutomatic,
    /// Never.
    UISplitViewControllerDisplayModeButtonVisibilityNever,
    /// Always.
    UISplitViewControllerDisplayModeButtonVisibilityAlways
} API_AVAILABLE(ios(14.5)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UISplitViewController.DisplayModeButtonVisibility);

/// Lets another object take part in a split view controller's changes.
/// Every method is optional.
NS_SWIFT_UI_ACTOR API_UNAVAILABLE(watchos)
@protocol UISplitViewControllerDelegate
@optional
/// Called before the display mode changes.
- (void)splitViewController:(UISplitViewController *)svc willChangeToDisplayMode:(UISplitViewControllerDisplayMode)displayMode API_AVAILABLE(ios(8.0));
/// The mode the display mode button switches to.
- (UISplitViewControllerDisplayMode)targetDisplayModeForActionInSplitViewController:(UISplitViewController *)svc API_AVAILABLE(ios(8.0));
/// Yes when the delegate showed the controller itself.
- (BOOL)splitViewController:(UISplitViewController *)splitViewController showViewController:(UIViewController *)vc sender:(nullable id)sender API_AVAILABLE(ios(8.0));
/// Yes when the delegate showed the detail controller itself.
- (BOOL)splitViewController:(UISplitViewController *)splitViewController showDetailViewController:(UIViewController *)vc sender:(nullable id)sender NS_SWIFT_NAME(splitViewController(_:showDetail:sender:)) API_AVAILABLE(ios(8.0));
/// The controller to keep as the primary one when collapsing.
- (nullable UIViewController *)primaryViewControllerForCollapsingSplitViewController:(UISplitViewController *)splitViewController API_AVAILABLE(ios(8.0));
/// The controller to use as the primary one when expanding.
- (nullable UIViewController *)primaryViewControllerForExpandingSplitViewController:(UISplitViewController *)splitViewController API_AVAILABLE(ios(8.0));
/// Yes when the delegate merged the secondary controller into the primary one itself.
- (BOOL)splitViewController:(UISplitViewController *)splitViewController collapseSecondaryViewController:(UIViewController *)secondaryViewController ontoPrimaryViewController:(UIViewController *)primaryViewController NS_SWIFT_NAME(splitViewController(_:collapseSecondary:onto:)) API_AVAILABLE(ios(8.0));
/// The secondary controller to show when expanding.
- (nullable UIViewController *)splitViewController:(UISplitViewController *)splitViewController separateSecondaryViewControllerFromPrimaryViewController:(UIViewController *)primaryViewController NS_SWIFT_NAME(splitViewController(_:separateSecondaryFrom:)) API_AVAILABLE(ios(8.0));
/// The orientations the split view controller supports.
- (UIInterfaceOrientationMask)splitViewControllerSupportedInterfaceOrientations:(UISplitViewController *)splitViewController API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(tvos);
/// The orientation to present the split view controller in.
- (UIInterfaceOrientation)splitViewControllerPreferredInterfaceOrientationForPresentation:(UISplitViewController *)splitViewController NS_SWIFT_NAME(splitViewControllerPreferredInterfaceOrientationForPresentation(_:)) API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(tvos);
/// The old call made when the primary controller is hidden.
- (void)splitViewController:(UISplitViewController *)svc willHideViewController:(UIViewController *)aViewController withBarButtonItem:(UIBarButtonItem *)barButtonItem forPopoverController:(UIPopoverController *)pc API_DEPRECATED("Use splitViewController:willChangeToDisplayMode: and displayModeButtonItem instead", ios(2.0, 8.0)) API_UNAVAILABLE(visionos, tvos, watchos);
/// The old call made when the primary controller shows again.
- (void)splitViewController:(UISplitViewController *)svc willShowViewController:(UIViewController *)aViewController invalidatingBarButtonItem:(UIBarButtonItem *)barButtonItem NS_SWIFT_NAME(splitViewController(_:willShow:invalidating:)) API_DEPRECATED("Use splitViewController:willChangeToDisplayMode: and displayModeButtonItem instead", ios(2.0, 8.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
/// The old call made when the primary controller shows in a popover.
- (void)splitViewController:(UISplitViewController *)svc popoverController:(UIPopoverController *)pc willPresentViewController:(UIViewController *)aViewController API_DEPRECATED_WITH_REPLACEMENT("splitViewController:willChangeToDisplayMode:", ios(2.0, 8.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
/// The old question of whether to hide the primary controller in an orientation.
- (BOOL)splitViewController:(UISplitViewController *)svc shouldHideViewController:(UIViewController *)vc inOrientation:(UIInterfaceOrientation)orientation API_DEPRECATED_WITH_REPLACEMENT("preferredDisplayMode", ios(5.0, 8.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
/// The column to show when collapsing.
- (UISplitViewControllerColumn)splitViewController:(UISplitViewController *)svc topColumnForCollapsingToProposedTopColumn:(UISplitViewControllerColumn)proposedTopColumn API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// The display mode to use when expanding.
- (UISplitViewControllerDisplayMode)splitViewController:(UISplitViewController *)svc displayModeForExpandingToProposedDisplayMode:(UISplitViewControllerDisplayMode)proposedDisplayMode API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// Called after collapsing.
- (void)splitViewControllerDidCollapse:(UISplitViewController *)svc API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// Called after expanding.
- (void)splitViewControllerDidExpand:(UISplitViewController *)svc API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// Called before a column shows.
- (void)splitViewController:(UISplitViewController *)svc willShowColumn:(UISplitViewControllerColumn)column API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// Called before a column hides.
- (void)splitViewController:(UISplitViewController *)svc willHideColumn:(UISplitViewControllerColumn)column API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// Called after a column showed.
- (void)splitViewController:(UISplitViewController *)svc didShowColumn:(UISplitViewControllerColumn)column API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// Called after a column hid.
- (void)splitViewController:(UISplitViewController *)svc didHideColumn:(UISplitViewControllerColumn)column API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// Called when the user starts the gesture that shows a side column.
- (void)splitViewControllerInteractivePresentationGestureWillBegin:(UISplitViewController *)svc API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// Called when that gesture ends.
- (void)splitViewControllerInteractivePresentationGestureDidEnd:(UISplitViewController *)svc API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
@end

/// A container that shows its children in columns side by side when there is
/// room, and one at a time when collapsed.
NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(3.2)) API_UNAVAILABLE(watchos)
@interface UISplitViewController : UIViewController

/// Reading a controller from an archive is not written yet.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// A classic-style split view controller.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// A classic-style split view controller; the nib is not read.
- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil NS_DESIGNATED_INITIALIZER;
/// A split view controller of a style.
- (instancetype)initWithStyle:(UISplitViewControllerStyle)style NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);

/// The style given at creation.
@property (nonatomic, readonly) UISplitViewControllerStyle style API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// The delegate, which is not retained.
@property (nullable, nonatomic, weak) id<UISplitViewControllerDelegate> delegate;
/// Whether a button that shows only the secondary column is offered.
@property (nonatomic) BOOL showsSecondaryOnlyButton API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(visionos, watchos);
/// The split behavior wanted; needs a column style.
@property (nonatomic) UISplitViewControllerSplitBehavior preferredSplitBehavior API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// The split behavior in use; needs a column style.
@property (nonatomic, readonly) UISplitViewControllerSplitBehavior splitBehavior API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);

/// Puts a controller in a column, in a navigation controller when it is not one.
- (void)setViewController:(nullable UIViewController *)vc forColumn:(UISplitViewControllerColumn)column API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// The controller in a column, as it was given.
- (nullable __kindof UIViewController *)viewControllerForColumn:(UISplitViewControllerColumn)column API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// Hides a side column.
- (void)hideColumn:(UISplitViewControllerColumn)column API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// Shows a column.
- (void)showColumn:(UISplitViewControllerColumn)column API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// Whether a column is on screen.
- (BOOL)isShowingColumn:(UISplitViewControllerColumn)column API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);

/// The children, primary first.
@property (nonatomic, copy) NSArray<__kindof UIViewController *> *viewControllers;
/// Whether a gesture shows and hides the primary column.
@property (nonatomic) BOOL presentsWithGesture API_AVAILABLE(ios(5.1)) API_UNAVAILABLE(visionos);
/// Whether only one column shows.
@property (nonatomic, readonly, getter=isCollapsed) BOOL collapsed API_AVAILABLE(ios(8.0));
/// The display mode wanted.
@property (nonatomic) UISplitViewControllerDisplayMode preferredDisplayMode API_AVAILABLE(ios(8.0));
/// The display mode in use.
@property (nonatomic, readonly) UISplitViewControllerDisplayMode displayMode API_AVAILABLE(ios(8.0));
/// A new item that changes the display mode when tapped.
@property (nonatomic, readonly) UIBarButtonItem *displayModeButtonItem API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(visionos);
/// When the display mode button shows; needs a column style.
@property (nonatomic) UISplitViewControllerDisplayModeButtonVisibility displayModeButtonVisibility API_AVAILABLE(ios(14.5)) API_UNAVAILABLE(visionos, watchos);

/// The primary column's share of the width wanted, or the automatic value.
@property (nonatomic, assign) CGFloat preferredPrimaryColumnWidthFraction API_AVAILABLE(ios(8.0));
/// The primary column's width wanted, or the automatic value.
@property (nonatomic, assign) CGFloat preferredPrimaryColumnWidth API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// The narrowest the primary column gets, or the automatic value.
@property (nonatomic, assign) CGFloat minimumPrimaryColumnWidth API_AVAILABLE(ios(8.0));
/// The widest the primary column gets, or the automatic value.
@property (nonatomic, assign) CGFloat maximumPrimaryColumnWidth API_AVAILABLE(ios(8.0));
/// The primary column's width.
@property (nonatomic, readonly) CGFloat primaryColumnWidth API_AVAILABLE(ios(8.0));
/// The supplementary column's share of the width wanted, or the automatic value.
@property (nonatomic, assign) CGFloat preferredSupplementaryColumnWidthFraction API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// The supplementary column's width wanted, or the automatic value.
@property (nonatomic, assign) CGFloat preferredSupplementaryColumnWidth API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// The narrowest the supplementary column gets, or the automatic value.
@property (nonatomic, assign) CGFloat minimumSupplementaryColumnWidth API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// The widest the supplementary column gets, or the automatic value.
@property (nonatomic, assign) CGFloat maximumSupplementaryColumnWidth API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// The supplementary column's width.
@property (nonatomic, readonly) CGFloat supplementaryColumnWidth API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// The secondary column's share of the width wanted, or the automatic value.
@property (nonatomic, assign) CGFloat preferredSecondaryColumnWidthFraction API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// The secondary column's width wanted, or the automatic value.
@property (nonatomic, assign) CGFloat preferredSecondaryColumnWidth API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// The narrowest the secondary column gets, or the automatic value.
@property (nonatomic, assign) CGFloat minimumSecondaryColumnWidth API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// The inspector column's share of the width wanted, or the automatic value.
@property (nonatomic, assign) CGFloat preferredInspectorColumnWidthFraction API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(tvos, visionos, watchos);
/// The inspector column's width wanted, or the automatic value.
@property (nonatomic, assign) CGFloat preferredInspectorColumnWidth API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(tvos, visionos, watchos);
/// The narrowest the inspector column gets, or the automatic value.
@property (nonatomic, assign) CGFloat minimumInspectorColumnWidth API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(tvos, visionos, watchos);
/// The widest the inspector column gets, or the automatic value.
@property (nonatomic, assign) CGFloat maximumInspectorColumnWidth API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(tvos, visionos, watchos);

/// The side the primary column is on.
@property (nonatomic) UISplitViewControllerPrimaryEdge primaryEdge API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// Shows a controller in the primary column, unless the delegate does.
- (void)showViewController:(UIViewController *)vc sender:(nullable id)sender API_AVAILABLE(ios(8.0));
/// Shows a controller in the secondary column, unless the delegate does.
- (void)showDetailViewController:(UIViewController *)vc sender:(nullable id)sender API_AVAILABLE(ios(8.0));
/// What is drawn behind the primary column.
@property (nonatomic) UISplitViewControllerBackgroundStyle primaryBackgroundStyle API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(tvos, watchos);

@end

/// A controller's place in a split view controller.
@interface UIViewController (UISplitViewController)
/// The nearest split view controller above this one, if any.
@property (nullable, nonatomic, readonly, strong) UISplitViewController *splitViewController;
/// Merges a secondary controller into this one when a split view collapses.
- (void)collapseSecondaryViewController:(UIViewController *)secondaryViewController forSplitViewController:(UISplitViewController *)splitViewController API_AVAILABLE(ios(8.0));
/// The secondary controller this one gives up when a split view expands.
- (nullable UIViewController *)separateSecondaryViewControllerForSplitViewController:(UISplitViewController *)splitViewController API_AVAILABLE(ios(8.0));
@end

NS_ASSUME_NONNULL_END
