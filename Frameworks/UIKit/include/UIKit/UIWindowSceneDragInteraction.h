#import <Foundation/Foundation.h>
#import <UIKit/UIInteraction.h>
#import <UIKit/UIGestureRecognizer.h>

NS_ASSUME_NONNULL_BEGIN

/// Lets a drag in the view move its window scene, as dragging a title bar
/// does. There are no movable scene windows here, so the drag moves nothing.
API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UIWindowSceneDragInteraction : NSObject <UIInteraction>
/// The recognizer of the drag, for other recognizers to wait on.
@property (nonatomic, readonly) UIGestureRecognizer *gestureForFailureRelationships API_UNAVAILABLE(macCatalyst);
/// The view the interaction was added to; not retained. Declared again
/// here, without the protocol's weak, so that Swift can give it as a
/// computed property.
@property (nonatomic, nullable, readonly) __kindof UIView *view;
@end

NS_ASSUME_NONNULL_END
