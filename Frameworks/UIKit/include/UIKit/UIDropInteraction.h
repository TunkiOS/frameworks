#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIInteraction.h>
#import <UIKit/UIDragSession.h>

NS_ASSUME_NONNULL_BEGIN

@protocol UIDragAnimating, UIDropInteractionDelegate;
@class UIDragItem, UITargetedDragPreview, UIDropProposal;

/// Lets a view take items dropped on it; its delegate decides what is taken.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UIDropInteraction : NSObject <UIInteraction>
/// An interaction whose delegate, not retained, handles the drops.
- (instancetype)initWithDelegate:(id<UIDropInteractionDelegate>)delegate NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

/// The object that handles the drops.
@property (nonatomic, nullable, readonly, weak) id<UIDropInteractionDelegate> delegate;
/// Whether more than one drag may be over the view at once; NO at first.
@property (nonatomic, assign) BOOL allowsSimultaneousDropSessions;
/// The view the interaction was added to; not retained. Declared again
/// here, without the protocol's weak, so that Swift can give it as a
/// computed property.
@property (nonatomic, nullable, readonly) __kindof UIView *view;
@end

/// What a drop does with the items.
typedef NS_ENUM(NSUInteger, UIDropOperation) {
    /// Nothing; the drop is called off.
    UIDropOperationCancel   = 0,
    /// Nothing, and the user is shown that the drop is not allowed here.
    UIDropOperationForbidden = 1,
    /// The items are copied.
    UIDropOperationCopy      = 2,
    /// The items are moved; treated as a copy when the session does not allow moving.
    UIDropOperationMove      = 3,
} API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos);

/// What a drop interaction's delegate is asked and told during a drag over its view.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@protocol UIDropInteractionDelegate <NSObject>
@optional
/// Whether the view takes part in the session at all; YES when not implemented.
- (BOOL)dropInteraction:(UIDropInteraction *)interaction canHandleSession:(id<UIDropSession>)session;
/// The drag came over the view.
- (void)dropInteraction:(UIDropInteraction *)interaction sessionDidEnter:(id<UIDropSession>)session;
/// The drag moved over the view: what a drop there would do. A cancel
/// proposal when not implemented.
- (UIDropProposal *)dropInteraction:(UIDropInteraction *)interaction sessionDidUpdate:(id<UIDropSession>)session;
/// The drag left the view, or was called off over it.
- (void)dropInteraction:(UIDropInteraction *)interaction sessionDidExit:(id<UIDropSession>)session;
/// The items were dropped on the view: load them now.
- (void)dropInteraction:(UIDropInteraction *)interaction performDrop:(id<UIDropSession>)session;
/// The drop's animations finished.
- (void)dropInteraction:(UIDropInteraction *)interaction concludeDrop:(id<UIDropSession>)session;
/// The session ended; sent to every interaction that took part.
- (void)dropInteraction:(UIDropInteraction *)interaction sessionDidEnd:(id<UIDropSession>)session;
/// The preview an item is drawn with as it drops; nil for none.
- (nullable UITargetedDragPreview *)dropInteraction:(UIDropInteraction *)interaction previewForDroppingItem:(UIDragItem *)item withDefault:(UITargetedDragPreview *)defaultPreview;
/// Lets the delegate add animations to an item's drop.
- (void)dropInteraction:(UIDropInteraction *)interaction item:(UIDragItem *)item willAnimateDropWithAnimator:(id<UIDragAnimating>)animator NS_SWIFT_NAME(dropInteraction(_:item:willAnimateDropWith:));
@end

NS_ASSUME_NONNULL_END
