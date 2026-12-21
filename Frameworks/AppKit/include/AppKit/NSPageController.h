#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSViewController.h>

@protocol NSPageControllerDelegate;

NS_ASSUME_NONNULL_BEGIN

/// A view controller that pages through a list of objects, one at a time:
/// like a browser's history, a book, or a strip of pages. The delegate gives
/// the controller that shows each object.
NS_SWIFT_UI_ACTOR
@interface NSPageController : NSViewController

/// The object that gives the controllers for the objects and hears of transitions. Not retained.
@property (nullable, weak) id<NSPageControllerDelegate> delegate;
/// The controller showing the selected object, if the delegate gives controllers.
@property (nullable, readonly, strong) NSViewController *selectedViewController;
/// How pages follow each other: a history, a book, or a strip.
@property NSPageControllerTransitionStyle transitionStyle;
/// The objects paged through.
@property (copy) NSArray *arrangedObjects;
/// The index of the object shown.
@property NSInteger selectedIndex;
/// Drops the objects after the selected one, adds the object and shows it.
- (void)navigateForwardToObject:(id)object;
/// Ends a transition in progress; transitions here end at once.
- (void)completeTransition;
/// Shows the object before the selected one.
- (void)navigateBack:(nullable id)sender;
/// Shows the object after the selected one.
- (void)navigateForward:(nullable id)sender;
/// Shows the object at the index the sender's integer value names.
- (void)takeSelectedIndexFrom:(nullable id)sender;

@end

NS_ASSUME_NONNULL_END
