#import <Foundation/Foundation.h>
#import <UIKit/UIView.h>
#import <UIKit/UIShape.h>

NS_ASSUME_NONNULL_BEGIN

/// How a view responds when a pointer or a gaze hovers over it.
API_AVAILABLE(ios(17.0), visionos(1.0)) API_UNAVAILABLE(watchos, tvos) NS_REFINED_FOR_SWIFT NS_SWIFT_UI_ACTOR
@protocol UIHoverEffect <NSObject, NSCopying>
@end

/// The view is lit up while hovered.
API_AVAILABLE(ios(17.0), visionos(1.0)) API_UNAVAILABLE(watchos, tvos) NS_REFINED_FOR_SWIFT NS_SWIFT_UI_ACTOR
@interface UIHoverHighlightEffect : NSObject <UIHoverEffect>
/// Makes an empty object for the class's own factories to fill in.
- (instancetype)initWithCompatTag:(NSInteger)tag NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(_compatTag:));
/// The effect.
+ (instancetype)effect NS_SWIFT_NAME(effect());
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/// The view rises while hovered.
API_AVAILABLE(ios(17.0), visionos(1.0)) API_UNAVAILABLE(watchos, tvos) NS_REFINED_FOR_SWIFT NS_SWIFT_UI_ACTOR
@interface UIHoverLiftEffect : NSObject <UIHoverEffect>
/// Makes an empty object for the class's own factories to fill in.
- (instancetype)initWithCompatTag:(NSInteger)tag NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(_compatTag:));
/// The effect.
+ (instancetype)effect NS_SWIFT_NAME(effect());
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/// The system chooses the effect from the view.
API_AVAILABLE(ios(17.0), visionos(1.0)) API_UNAVAILABLE(watchos, tvos) NS_REFINED_FOR_SWIFT NS_SWIFT_UI_ACTOR
@interface UIHoverAutomaticEffect : NSObject <UIHoverEffect>
/// Makes an empty object for the class's own factories to fill in.
- (instancetype)initWithCompatTag:(NSInteger)tag NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(_compatTag:));
/// The effect.
+ (instancetype)effect NS_SWIFT_NAME(effect());
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/// A hover effect and the shape it is drawn in.
API_AVAILABLE(ios(17.0), visionos(1.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UIHoverStyle : NSObject <NSCopying>
/// Makes an empty object for the class's own factories to fill in.
- (instancetype)initWithCompatTag:(NSInteger)tag NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(_compatTag:));
/// The effect.
@property (nonatomic, strong) id<UIHoverEffect> effect NS_REFINED_FOR_SWIFT;
/// The shape the effect is drawn in; nil for the view's own.
@property (nonatomic, strong, nullable) UIShape *shape NS_REFINED_FOR_SWIFT;
/// Whether the style applies; YES at first.
@property (nonatomic, getter=isEnabled) BOOL enabled;
/// A style with the effect and shape.
+ (instancetype)styleWithEffect:(id<UIHoverEffect>)effect shape:(nullable UIShape *)shape NS_SWIFT_NAME(_compatStyle(effect:shape:));
/// A style with the automatic effect and the shape.
+ (instancetype)styleWithShape:(nullable UIShape *)shape NS_SWIFT_NAME(_compatStyle(shape:));
/// A style with the automatic effect and the view's own shape.
+ (instancetype)automaticStyle NS_REFINED_FOR_SWIFT;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/// A view's hover style.
API_AVAILABLE(ios(17.0), visionos(1.0)) API_UNAVAILABLE(watchos, tvos)
@interface UIView (UIHoverStyle)
/// How the view responds to hovering; nil for no effect.
@property (nonatomic, copy, nullable) UIHoverStyle *hoverStyle API_UNAVAILABLE(watchos);
@end

NS_ASSUME_NONNULL_END
