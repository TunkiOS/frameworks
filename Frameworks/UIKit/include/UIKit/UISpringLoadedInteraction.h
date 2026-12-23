#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIInteraction.h>

NS_ASSUME_NONNULL_BEGIN

/// Where a spring-loaded interaction is in its activation.
typedef NS_ENUM(NSInteger, UISpringLoadedInteractionEffectState) {
    /// No drag is over the view.
    UISpringLoadedInteractionEffectStateInactive,
    /// A drag is over the view and may activate it.
    UISpringLoadedInteractionEffectStatePossible,
    /// The view is about to activate.
    UISpringLoadedInteractionEffectStateActivating,
    /// The view activated.
    UISpringLoadedInteractionEffectStateActivated,
} API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos);

@protocol UISpringLoadedInteractionBehavior, UISpringLoadedInteractionEffect, UISpringLoadedInteractionContext;

/// Activates a view, as a tap would, when a drag stays over it for a moment.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UISpringLoadedInteraction : NSObject <UIInteraction>
+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
/// An interaction with the behavior and effect given, the system's for nil,
/// that calls the handler when it activates.
- (instancetype)initWithInteractionBehavior:(nullable id<UISpringLoadedInteractionBehavior>)interactionBehavior interactionEffect:(nullable id<UISpringLoadedInteractionEffect>)interactionEffect activationHandler:(void(^)(UISpringLoadedInteraction *interaction, id<UISpringLoadedInteractionContext> context))handler NS_DESIGNATED_INITIALIZER;
/// An interaction with the system's behavior and effect.
- (instancetype)initWithActivationHandler:(void(^)(UISpringLoadedInteraction *interaction, id<UISpringLoadedInteractionContext> context))handler;
/// Decides whether the interaction may go on.
@property (nonatomic, strong, readonly) id<UISpringLoadedInteractionBehavior> interactionBehavior;
/// Shows the interaction's state.
@property (nonatomic, strong, readonly) id<UISpringLoadedInteractionEffect> interactionEffect;
/// The view the interaction was added to; not retained. Declared again
/// here, without the protocol's weak, so that Swift can give it as a
/// computed property.
@property (nonatomic, nullable, readonly) __kindof UIView *view;

/// Tells the interaction a drag is at the location, in the view's
/// coordinates, at the time in seconds. It activates once the drag has
/// stayed over the view for its delay. A drag interaction calls this as its
/// drag moves.
- (void)_compatDragAtLocation:(CGPoint)location time:(NSTimeInterval)time;
/// Tells the interaction that the drag left its view or ended.
- (void)_compatDragEnded;
@end

/// Decides whether a spring-loaded interaction may begin or go on.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@protocol UISpringLoadedInteractionBehavior <NSObject>
@required
/// Whether the interaction may go on in the context.
- (BOOL)shouldAllowInteraction:(UISpringLoadedInteraction *)interaction withContext:(id<UISpringLoadedInteractionContext>)context;
@optional
/// The interaction activated or was called off.
- (void)interactionDidFinish:(UISpringLoadedInteraction *)interaction;
@end

/// Shows a spring-loaded interaction's state.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@protocol UISpringLoadedInteractionEffect <NSObject>
@required
/// The interaction's state changed.
- (void)interaction:(UISpringLoadedInteraction *)interaction didChangeWithContext:(id<UISpringLoadedInteractionContext>)context;
@end

/// The state of a spring-loaded interaction and where the drag is.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@protocol UISpringLoadedInteractionContext <NSObject>
/// Where the interaction is in its activation.
@property (nonatomic, readonly) UISpringLoadedInteractionEffectState state;
/// The view the effect applies to; the interaction's view at first.
@property (nonatomic, strong, nullable) UIView *targetView;
/// An object the handler can use to know what activated; nil at first.
@property (nonatomic, strong, nullable) id targetItem;
/// Where the drag is, in the view's coordinates.
- (CGPoint)locationInView:(nullable UIView *)view;
@end

/// An object that can be spring-loaded.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@protocol UISpringLoadedInteractionSupporting <NSObject>
/// Whether a drag staying over it activates it.
@property (nonatomic, assign, getter=isSpringLoaded) BOOL springLoaded;
@end

NS_ASSUME_NONNULL_END
