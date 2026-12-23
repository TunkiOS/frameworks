#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIInteraction.h>
#import <UIKit/UIGeometry.h>
#import <UIKit/UIEdgeInsets.h>
#import <UIKit/UICommand.h>
#import <UIKit/UIHoverStyle.h>
#import <UIKit/UITargetedPreview.h>
#import <UIKit/UIScene.h>

NS_ASSUME_NONNULL_BEGIN

@protocol UIPointerInteractionDelegate, UIPointerInteractionAnimating;

/// A part of a view in which the pointer has one style.
API_AVAILABLE(ios(13.4)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UIPointerRegion : NSObject <NSCopying>
/// Makes an empty object for the class's own factories to fill in.
- (instancetype)initWithCompatTag:(NSInteger)tag NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(_compatTag:));
/// The part of the view, in its coordinates.
@property (nonatomic, readonly) CGRect rect;
/// An object that tells regions apart; regions with equal rectangles and
/// identifiers are equal.
@property (nonatomic, readonly, nullable) id<NSObject> identifier NS_REFINED_FOR_SWIFT;
/// The axes along which the pointer stays in the region once inside; none at first.
@property (nonatomic) UIAxis latchingAxes;
/// A region of the rectangle with the identifier.
+ (instancetype)regionWithRect:(CGRect)rect identifier:(nullable id<NSObject>)identifier NS_SWIFT_NAME(_compatRegion(rect:identifier:));
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

@class UIPointerEffect, UIPointerShape, UIPointerAccessory;

/// How the pointer looks over a region: an effect on a view, a shape, or hidden.
API_AVAILABLE(ios(13.4)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UIPointerStyle : UIHoverStyle <NSCopying>
/// Shapes drawn around the pointer; none at first.
@property (nonatomic, copy) NSArray<UIPointerAccessory *> *accessories API_AVAILABLE(ios(15.0));
/// A style that gives the pointer the shape, held to the axes.
+ (instancetype)styleWithShape:(UIPointerShape *)shape constrainedAxes:(UIAxis)axes NS_SWIFT_NAME(_compatStyle(shape:constrainedAxes:));
/// A style that hides the pointer.
+ (instancetype)hiddenPointerStyle;
/// The system's own pointer.
+ (instancetype)systemPointerStyle API_AVAILABLE(ios(15.0));
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/// The pointer style factory that narrows UIHoverStyle's: it takes a pointer
/// effect and shape. Declared apart so that UIHoverStyle's implementation of
/// the selector serves both classes.
@interface UIPointerStyle (PointerEffects)
/// A style that applies the effect, with the pointer in the shape or the preview's.
+ (instancetype)styleWithEffect:(UIPointerEffect *)effect shape:(nullable UIPointerShape *)shape NS_SWIFT_NAME(_compatStyle(effect:shape:)) API_AVAILABLE(ios(13.4), macCatalyst(13.4));
@end

/// What the pointer does to a view under it.
API_AVAILABLE(ios(13.4)) API_UNAVAILABLE(watchos, tvos) NS_REFINED_FOR_SWIFT NS_SWIFT_UI_ACTOR
@interface UIPointerEffect : NSObject <NSCopying, UIHoverEffect>
/// Makes an empty object for the class's own factories to fill in.
- (instancetype)initWithCompatTag:(NSInteger)tag NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(_compatTag:));
/// The view the effect applies to.
@property (nonatomic, copy, readonly) UITargetedPreview *preview;
/// The system's choice of effect for the view.
+ (instancetype)effectWithPreview:(UITargetedPreview *)preview NS_SWIFT_NAME(_compatEffect(preview:));
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/// The pointer becomes a lit shape behind the view.
API_AVAILABLE(ios(13.4)) API_UNAVAILABLE(watchos, tvos) NS_REFINED_FOR_SWIFT NS_SWIFT_UI_ACTOR
@interface UIPointerHighlightEffect : UIPointerEffect
@end

/// The pointer disappears into the view, which rises.
API_AVAILABLE(ios(13.4)) API_UNAVAILABLE(watchos, tvos) NS_REFINED_FOR_SWIFT NS_SWIFT_UI_ACTOR
@interface UIPointerLiftEffect : UIPointerEffect
@end

/// How the pointer tints a hovered view.
typedef NS_ENUM(NSInteger, UIPointerEffectTintMode) {
    /// No tint.
    UIPointerEffectTintModeNone = 0,
    /// A tint over the view.
    UIPointerEffectTintModeOverlay,
    /// A tint behind the view.
    UIPointerEffectTintModeUnderlay,
} API_AVAILABLE(ios(13.4)) API_UNAVAILABLE(watchos, tvos) NS_REFINED_FOR_SWIFT;

/// The pointer keeps its shape and the view under it follows it a little.
API_AVAILABLE(ios(13.4)) API_UNAVAILABLE(watchos, tvos) NS_REFINED_FOR_SWIFT NS_SWIFT_UI_ACTOR
@interface UIPointerHoverEffect : UIPointerEffect
/// How the view is tinted; an overlay at first.
@property (nonatomic) UIPointerEffectTintMode preferredTintMode;
/// Whether the view casts a shadow; NO at first.
@property (nonatomic) BOOL prefersShadow;
/// Whether the view grows; YES at first.
@property (nonatomic) BOOL prefersScaledContent;
@end

/// The outline the pointer takes.
API_AVAILABLE(ios(13.4)) API_UNAVAILABLE(watchos, tvos) NS_REFINED_FOR_SWIFT NS_SWIFT_UI_ACTOR
@interface UIPointerShape : NSObject <NSCopying>
/// Makes an empty object for the class's own factories to fill in.
- (instancetype)initWithCompatTag:(NSInteger)tag NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(_compatTag:));
/// The path, in the coordinates of the region's view.
+ (instancetype)shapeWithPath:(UIBezierPath *)path NS_SWIFT_NAME(_compatShape(path:));
/// The rectangle with the system's corner radius.
+ (instancetype)shapeWithRoundedRect:(CGRect)rect NS_SWIFT_NAME(_compatShape(roundedRect:));
/// The rectangle with the corner radius.
+ (instancetype)shapeWithRoundedRect:(CGRect)rect cornerRadius:(CGFloat)cornerRadius NS_SWIFT_NAME(_compatShape(roundedRect:cornerRadius:));
/// A text beam of the length along the axis.
+ (instancetype)beamWithPreferredLength:(CGFloat)length axis:(UIAxis)axis;
/// What the shape is: 0 for a path, 1 for a rounded rectangle, 2 for a beam.
@property (nonatomic, readonly) NSInteger _compatKind;
/// The path of a path shape.
@property (nonatomic, readonly, nullable) UIBezierPath *_compatPath;
/// The rectangle of a rounded rectangle.
@property (nonatomic, readonly) CGRect _compatRect;
/// The corner radius of a rounded rectangle; the smallest positive number
/// when it is the system's.
@property (nonatomic, readonly) CGFloat _compatCornerRadius;
/// The length of a beam.
@property (nonatomic, readonly) CGFloat _compatBeamLength;
/// The axis of a beam.
@property (nonatomic, readonly) UIAxis _compatBeamAxis;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/// A position of the offset and angle.
static inline UIPointerAccessoryPosition UIPointerAccessoryPositionMake(CGFloat offset, CGFloat angle) API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos) {
    return (UIPointerAccessoryPosition){ .offset = offset, .angle = angle };
}

/// A shape drawn beside the pointer, such as an arrow.
API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UIPointerAccessory : NSObject <NSCopying>
/// Makes an empty object for the class's own factories to fill in.
- (instancetype)initWithCompatTag:(NSInteger)tag NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(_compatTag:));
/// The accessory's outline.
@property (nonatomic, copy, readonly) UIPointerShape *shape NS_REFINED_FOR_SWIFT;
/// Where the accessory sits.
@property (nonatomic, readonly) UIPointerAccessoryPosition position NS_REFINED_FOR_SWIFT;
/// Whether the accessory turns to point along its angle; YES at first.
@property (nonatomic) BOOL orientationMatchesAngle;
/// An accessory of the shape at the position.
+ (instancetype)accessoryWithShape:(UIPointerShape *)shape position:(UIPointerAccessoryPosition)position NS_SWIFT_NAME(_compatAccessory(shape:position:));
/// An arrow at the position, pointing away from the pointer.
+ (instancetype)arrowAccessoryWithPosition:(UIPointerAccessoryPosition)position NS_REFINED_FOR_SWIFT;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/// Where the pointer is when an interaction asks for a region.
API_AVAILABLE(ios(13.4)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UIPointerRegionRequest : NSObject
/// The pointer's location, in the view's coordinates.
@property (nonatomic, readonly) CGPoint location;
/// The modifier keys held.
@property (nonatomic, readonly) UIKeyModifierFlags modifiers;
@end

/// Changes the pointer's style as it moves over a view's regions; its
/// delegate gives the regions and styles.
API_AVAILABLE(ios(13.4)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UIPointerInteraction : NSObject <UIInteraction>
/// The object that gives the regions and styles; not retained.
@property (nonatomic, weak, readonly, nullable) id<UIPointerInteractionDelegate> delegate;
/// Whether the interaction applies; YES at first.
@property (nonatomic, getter=isEnabled) BOOL enabled;
/// The view the interaction was added to; not retained. Declared again
/// here, without the protocol's weak, so that Swift can give it as a
/// computed property.
@property (nonatomic, nullable, readonly) __kindof UIView *view;
/// An interaction with the delegate.
- (instancetype)initWithDelegate:(nullable id<UIPointerInteractionDelegate>)delegate NS_DESIGNATED_INITIALIZER;
/// Asks the delegate for the region under the pointer again.
- (void)invalidate;

/// Tells the interaction the pointer is at the location, in the view's
/// coordinates, with the modifiers held: it asks for the region there and,
/// when the region changes, tells the delegate it left the old one and
/// entered the new. A platform layer calls this as the pointer moves.
- (void)_compatPointerMovedToLocation:(CGPoint)location modifiers:(UIKeyModifierFlags)modifiers;
/// Tells the interaction the pointer left the view.
- (void)_compatPointerExited;
/// The region the pointer is in; nil when it is in none.
@property (nonatomic, readonly, nullable) UIPointerRegion *_compatCurrentRegion;
/// The style for the region the pointer is in; nil for the system's.
@property (nonatomic, readonly, nullable) UIPointerStyle *_compatCurrentStyle;
@end

/// Lets the delegate add animations to the pointer's moves between regions.
API_AVAILABLE(ios(13.4)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@protocol UIPointerInteractionAnimating <NSObject>
/// Adds animations to run alongside the pointer's.
- (void)addAnimations:(void (^)(void))animations;
/// Adds a block to run when the animations end.
- (void)addCompletion:(void (^)(BOOL finished))completion NS_SWIFT_DISABLE_ASYNC;
@end

/// Gives a pointer interaction its regions and styles and hears about the
/// pointer's moves.
API_AVAILABLE(ios(13.4)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@protocol UIPointerInteractionDelegate <NSObject>
@optional
/// The region for the pointer's location; the default is the view's bounds.
/// Nil means the pointer is in no region here.
- (nullable UIPointerRegion *)pointerInteraction:(UIPointerInteraction *)interaction regionForRequest:(UIPointerRegionRequest *)request defaultRegion:(UIPointerRegion *)defaultRegion;
/// The style in the region; nil for the system's pointer.
- (nullable UIPointerStyle *)pointerInteraction:(UIPointerInteraction *)interaction styleForRegion:(UIPointerRegion *)region;
/// The pointer is about to enter the region.
- (void)pointerInteraction:(UIPointerInteraction *)interaction willEnterRegion:(UIPointerRegion *)region animator:(id<UIPointerInteractionAnimating>)animator;
/// The pointer is about to leave the region.
- (void)pointerInteraction:(UIPointerInteraction *)interaction willExitRegion:(UIPointerRegion *)region animator:(id<UIPointerInteractionAnimating>)animator NS_SWIFT_NAME(pointerInteraction(_:willExit:animator:));
@end

/// Whether a scene holds the pointer.
API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UIPointerLockState : NSObject
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// Whether the pointer is held by the scene.
@property (nonatomic, readonly, getter=isLocked) BOOL locked;
@end

/// The pointer lock of a scene.
@interface UIScene (PointerLockState)
/// The scene's pointer lock, which is never locked here.
@property (nonatomic, readonly, nullable) UIPointerLockState *pointerLockState API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(tvos, watchos);
@end

NS_ASSUME_NONNULL_END
