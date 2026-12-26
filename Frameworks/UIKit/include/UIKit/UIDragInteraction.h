#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIInteraction.h>
#import <UIKit/UIViewPropertyAnimator.h>
#import <UIKit/UIDragSession.h>
#import <UIKit/UIDropInteraction.h>

NS_ASSUME_NONNULL_BEGIN

@protocol UIDragInteractionDelegate;
@class UIDragItem, UITargetedDragPreview;

/// Lets a delegate add animations to a lift, a cancel or a drop.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@protocol UIDragAnimating <NSObject>
/// Adds animations to run alongside the system's.
- (void)addAnimations:(void (^)(void))animations;
/// Adds a block to run when the animations end.
- (void)addCompletion:(void (^)(UIViewAnimatingPosition finalPosition))completion NS_SWIFT_DISABLE_ASYNC;
@end

/// How long a touch must be held before the items lift.
typedef NS_ENUM(NSUInteger, UIDragLiftBehavior) {
    /// The system's usual delay.
    UIDragLiftBehaviorDefault   = 0,
    /// A longer delay, for views where a long press means something else too.
    UIDragLiftBehaviorExtended  = 1,
} API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_NAME(UIDragInteraction.LiftBehavior);

/// Lets items be dragged out of a view; its delegate gives the items.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UIDragInteraction : NSObject <UIInteraction>
/// An interaction whose delegate, not retained, gives the items.
- (instancetype)initWithDelegate:(id<UIDragInteractionDelegate>)delegate NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

/// The object that gives the items.
@property (nonatomic, nullable, readonly, weak) id<UIDragInteractionDelegate> delegate;
/// Whether other gestures may go on being recognized while the items lift; NO at first.
@property (nonatomic, assign) BOOL allowsSimultaneousRecognitionDuringLift;
/// Whether a pointer may start a drag before the lift delay is over; NO at first.
@property (nonatomic, assign) BOOL allowsPointerDragBeforeLiftDelay API_AVAILABLE(ios(27.0));
/// How long a touch is held before the lift; the default at first.
@property (nonatomic, assign) UIDragLiftBehavior liftBehavior API_AVAILABLE(ios(27.0));
/// Whether the interaction starts drags; `enabledByDefault` at first.
@property (nonatomic, getter=isEnabled) BOOL enabled;
/// Whether interactions start enabled: YES except on a phone.
@property (class, nonatomic, readonly, getter=isEnabledByDefault) BOOL enabledByDefault;
/// The view the interaction was added to; not retained. Declared again
/// here, without the protocol's weak, so that Swift can give it as a
/// computed property.
@property (nonatomic, nullable, readonly) __kindof UIView *view;

/// Starts a drag at the location, in the view's coordinates, with the items
/// the delegate gives, without lifting them first; NO when disabled, in no
/// view, already dragging or given no items. A touch on the view needs none
/// of these: held long enough, it lifts, drags and drops the items.
- (BOOL)_compatBeginDragAtLocation:(CGPoint)location;
/// Moves the drag to the location, in the window's coordinates, telling the
/// drop interactions under it; NO when there is no drag.
- (BOOL)_compatMoveDragToLocation:(CGPoint)location;
/// Drops the items where the drag is, returning what the drop did.
- (UIDropOperation)_compatDropDrag;
/// Calls the drag off.
- (void)_compatCancelDrag;
/// The drag in progress; nil when there is none.
@property (nonatomic, readonly, nullable) id<UIDragSession> _compatActiveSession;
@end

/// What a drag interaction's delegate is asked and told during a drag.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@protocol UIDragInteractionDelegate <NSObject>
@required
/// The items to drag from the session's location; none to drag nothing.
- (NSArray<UIDragItem *> *)dragInteraction:(UIDragInteraction *)interaction itemsForBeginningSession:(id<UIDragSession>)session;
@optional
/// The preview an item lifts with; nil for none.
- (nullable UITargetedDragPreview *)dragInteraction:(UIDragInteraction *)interaction previewForLiftingItem:(UIDragItem *)item session:(id<UIDragSession>)session NS_SWIFT_NAME(dragInteraction(_:previewForLifting:session:));
/// Lets the delegate add animations to the lift.
- (void)dragInteraction:(UIDragInteraction *)interaction willAnimateLiftWithAnimator:(id<UIDragAnimating>)animator session:(id<UIDragSession>)session NS_SWIFT_NAME(dragInteraction(_:willAnimateLiftWith:session:));
/// The drag is about to begin.
- (void)dragInteraction:(UIDragInteraction *)interaction sessionWillBegin:(id<UIDragSession>)session;
/// Whether the items may be moved; YES when not implemented.
- (BOOL)dragInteraction:(UIDragInteraction *)interaction sessionAllowsMoveOperation:(id<UIDragSession>)session;
/// Whether only this application may take the items; NO when not implemented.
- (BOOL)dragInteraction:(UIDragInteraction *)interaction sessionIsRestrictedToDraggingApplication:(id<UIDragSession>)session;
/// Whether previews keep their full size; NO when not implemented.
- (BOOL)dragInteraction:(UIDragInteraction *)interaction prefersFullSizePreviewsForSession:(id<UIDragSession>)session;
/// The drag moved.
- (void)dragInteraction:(UIDragInteraction *)interaction sessionDidMove:(id<UIDragSession>)session;
/// The drag is about to end with the operation.
- (void)dragInteraction:(UIDragInteraction *)interaction session:(id<UIDragSession>)session willEndWithOperation:(UIDropOperation)operation;
/// The drag ended with the operation.
- (void)dragInteraction:(UIDragInteraction *)interaction session:(id<UIDragSession>)session didEndWithOperation:(UIDropOperation)operation;
/// The destination finished taking the items.
- (void)dragInteraction:(UIDragInteraction *)interaction sessionDidTransferItems:(id<UIDragSession>)session;
/// Items to add to a drag in progress from a tap at the point; none to add nothing.
- (NSArray<UIDragItem *> *)dragInteraction:(UIDragInteraction *)interaction itemsForAddingToSession:(id<UIDragSession>)session withTouchAtPoint:(CGPoint)point;
/// Which of the drags in progress a tap at the point adds to; nil for none.
- (nullable id<UIDragSession>)dragInteraction:(UIDragInteraction *)interaction sessionForAddingItems:(NSArray<id<UIDragSession>> *)sessions withTouchAtPoint:(CGPoint)point;
/// Items from another interaction are about to join the session.
- (void)dragInteraction:(UIDragInteraction *)interaction session:(id<UIDragSession>)session willAddItems:(NSArray<UIDragItem *> *)items forInteraction:(UIDragInteraction *)addingInteraction;
/// The preview an item returns with when the drag is called off; nil for none.
- (nullable UITargetedDragPreview *)dragInteraction:(UIDragInteraction *)interaction previewForCancellingItem:(UIDragItem *)item withDefault:(UITargetedDragPreview *)defaultPreview;
/// Lets the delegate add animations to an item's return.
- (void)dragInteraction:(UIDragInteraction *)interaction item:(UIDragItem *)item willAnimateCancelWithAnimator:(id<UIDragAnimating>)animator NS_SWIFT_NAME(dragInteraction(_:item:willAnimateCancelWith:));
@end

NS_ASSUME_NONNULL_END
