#import <Foundation/Foundation.h>
#import <UIKit/UIView.h>

NS_ASSUME_NONNULL_BEGIN

/// An object that adds a kind of behaviour, such as a gesture or a menu, to
/// the view it is added to.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(11.0), tvos(13.0)) API_UNAVAILABLE(watchos)
@protocol UIInteraction <NSObject>
/// The view the interaction is added to; nil when it is in none.
@property (nonatomic, nullable, weak, readonly) __kindof UIView *view;
/// Called before the interaction is added to a view, or taken from one (with nil).
- (void)willMoveToView:(nullable UIView *)view;
/// Called after the interaction was added to a view, or taken from one (with nil).
- (void)didMoveToView:(nullable UIView *)view;
@end

/// The interactions a view holds.
@interface UIView (Interactions)
/// Adds an interaction, first taking it from any view that held it, and tells it about each move.
- (void)addInteraction:(id<UIInteraction>)interaction API_AVAILABLE(ios(11.0), tvos(13.0)) API_UNAVAILABLE(watchos);
/// Takes an interaction out of the view, telling it about the move; does nothing if the view does not hold it.
- (void)removeInteraction:(id<UIInteraction>)interaction API_AVAILABLE(ios(11.0), tvos(13.0)) API_UNAVAILABLE(watchos);
/// The interactions the view holds, in the order they were added.
@property (nonatomic, copy) NSArray<id<UIInteraction>> *interactions API_AVAILABLE(ios(11.0), tvos(13.0)) API_UNAVAILABLE(watchos);
@end

NS_ASSUME_NONNULL_END
