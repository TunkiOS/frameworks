#import <UIKit/UIKit.h>

// Properties whose attributes the runtime reports differently from what a
// Swift implementation can write: weak or assign ownership, a custom getter
// name, or read-only properties with setters. The categories below declare
// them as the system's runtime reports them (property_getAttributes, observed
// on Mac Catalyst 27.0, pinned by runPropertyAttributeTests), and their
// accessors read or set what the Swift classes keep, through the private
// selectors declared here. Every reference those keep is weak or held by the
// receiver, so none of these reads a freed object.
//
// The system's runtime also names a backing instance variable for some of
// them (V_buttonGroup, V_printPageRenderer, V_view). Those name storage of its
// own, and a category has none, so they are left out.

@interface UIApplication (UnretainedStorage)
@property (nonatomic, setter=set_compatStatusBarStyle:) UIStatusBarStyle _compatStatusBarStyle;
@property (nonatomic, setter=set_compatStatusBarHidden:) BOOL _compatStatusBarHidden;
@property (nonatomic, setter=set_compatStatusBarOrientation:) UIInterfaceOrientation _compatStatusBarOrientation;
@end

@interface UIViewController (UnretainedStorage)
@property (nullable, nonatomic, readonly) UIViewController *_compatParentViewController;
@end

@interface UITabBarController (UnretainedStorage)
@property (nullable, nonatomic, setter=set_compatSelectedViewController:) UIViewController *_compatSelectedViewController;
@end

@interface UIBarButtonItem (UnretainedStorage)
@property (nullable, nonatomic, readonly) UIBarButtonItemGroup *_compatButtonGroup;
@end

@interface UIPrintFormatter (UnretainedStorage)
@property (nullable, nonatomic, setter=set_compatPrintPageRenderer:) UIPrintPageRenderer *_compatPrintPageRenderer;
@end

@interface UIFeedbackGenerator (UnretainedStorage)
@property (nullable, nonatomic, setter=set_compatFeedbackView:) UIView *_compatFeedbackView;
- (void)_compatWillMoveToView:(nullable UIView *)view;
- (void)_compatDidMoveToView:(nullable UIView *)view;
@end

@interface UIContextMenuInteraction (UnretainedStorage)
@property (nullable, nonatomic, readonly) UIView *_compatInteractionView;
- (void)_compatWillMoveToView:(nullable UIView *)view;
- (void)_compatDidMoveToView:(nullable UIView *)view;
@end

// The runtime reports the renderer and the generator's view as settable,
// though the headers declare them read-only; these categories declare them
// that way, and implement them. The generator and the menu interaction adopt
// UIInteraction here, where its members are written.

@interface UIPrintFormatter (UnretainedReferenceSetters)
@property (nullable, nonatomic, weak) UIPrintPageRenderer *printPageRenderer;
@end

@interface UIFeedbackGenerator (UnretainedReferences) <UIInteraction>
@property (nullable, nonatomic, weak) UIView *view;
@end

@interface UIContextMenuInteraction (UnretainedReferences) <UIInteraction>
@property (nullable, nonatomic, weak, readonly) UIView *view;
@end

@implementation UIApplication (UIApplicationStatusBarValues)
- (UIStatusBarStyle)statusBarStyle { return self._compatStatusBarStyle; }
- (void)setStatusBarStyle:(UIStatusBarStyle)statusBarStyle { self._compatStatusBarStyle = statusBarStyle; }
- (BOOL)isStatusBarHidden { return self._compatStatusBarHidden; }
- (void)setStatusBarHidden:(BOOL)statusBarHidden { self._compatStatusBarHidden = statusBarHidden; }
- (UIInterfaceOrientation)statusBarOrientation { return self._compatStatusBarOrientation; }
- (void)setStatusBarOrientation:(UIInterfaceOrientation)statusBarOrientation { self._compatStatusBarOrientation = statusBarOrientation; }
@end

@implementation UIViewController (UnretainedReferences)
- (UIViewController *)parentViewController { return self._compatParentViewController; }
@end

@implementation UITabBarController (UnretainedReferences)
- (UIViewController *)selectedViewController { return self._compatSelectedViewController; }
- (void)setSelectedViewController:(UIViewController *)selectedViewController { self._compatSelectedViewController = selectedViewController; }
@end

@implementation UIBarButtonItem (UIBarButtonItemGroup)
- (UIBarButtonItemGroup *)buttonGroup { return self._compatButtonGroup; }
@end

@implementation UIPrintFormatter (UnretainedReferenceSetters)
- (UIPrintPageRenderer *)printPageRenderer { return self._compatPrintPageRenderer; }
// QUIRK: a formatter answers setPrintPageRenderer:, which no header declares,
// and it only records the renderer: the renderer's printFormatters stay as
// they were. Observed on Mac Catalyst 27.0 by listing the property's
// attributes through the runtime and calling the private setter on the
// system's UIKit; pinned by testSetters (runPropertyAttributeTests).
- (void)setPrintPageRenderer:(UIPrintPageRenderer *)printPageRenderer { self._compatPrintPageRenderer = printPageRenderer; }
@end

@implementation UIFeedbackGenerator (UnretainedReferences)
- (UIView *)view { return self._compatFeedbackView; }
// QUIRK: a feedback generator answers setView:, which no header declares, and
// it only records the view: the view's interactions stay as they were. A menu
// interaction has no such setter. Observed on Mac Catalyst 27.0 by listing the
// property's attributes through the runtime and calling the private setter on
// the system's UIKit; pinned by testSetters (runPropertyAttributeTests).
- (void)setView:(UIView *)view { self._compatFeedbackView = view; }
- (void)willMoveToView:(UIView *)view { [self _compatWillMoveToView:view]; }
- (void)didMoveToView:(UIView *)view { [self _compatDidMoveToView:view]; }
@end

@implementation UIContextMenuInteraction (UnretainedReferences)
- (UIView *)view { return self._compatInteractionView; }
- (void)willMoveToView:(UIView *)view { [self _compatWillMoveToView:view]; }
- (void)didMoveToView:(UIView *)view { [self _compatDidMoveToView:view]; }
@end
