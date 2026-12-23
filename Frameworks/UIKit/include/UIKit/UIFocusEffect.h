#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <QuartzCore/QuartzCore.h>

NS_ASSUME_NONNULL_BEGIN

@class UIView, UIBezierPath;

/// How an item shows that it holds focus; the plain effect leaves the look
/// to the system.
API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos)
@interface UIFocusEffect : NSObject <NSCopying>
/// A new plain effect.
+ (instancetype)effect NS_SWIFT_NAME(effect());
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// Makes an empty effect for the class's own factories to fill in.
- (instancetype)initWithCompatTag:(NSInteger)tag NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(_compatTag:));
@end

/// Where a halo sits against the item's outline.
typedef NS_ENUM(NSInteger, UIFocusHaloEffectPosition) {
    /// As the system decides.
    UIFocusHaloEffectPositionAutomatic = 0,
    /// Outside the outline.
    UIFocusHaloEffectPositionOutside,
    /// Inside the outline.
    UIFocusHaloEffectPositionInside,
} API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos);

/// A ring drawn around the focused item.
API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos)
@interface UIFocusHaloEffect : UIFocusEffect
/// A ring around the rectangle.
+ (instancetype)effectWithRect:(CGRect)rect NS_SWIFT_NAME(effect(rect:));
/// A ring around the rounded rectangle.
+ (instancetype)effectWithRoundedRect:(CGRect)rect cornerRadius:(CGFloat)cornerRadius curve:(CALayerCornerCurve)curve NS_SWIFT_NAME(effect(roundedRect:cornerRadius:curve:));
/// A ring along the path.
+ (instancetype)effectWithPath:(UIBezierPath *)bezierPath NS_SWIFT_NAME(effect(path:));
/// The view the ring is drawn in; not retained.
@property (nonatomic, weak, nullable) UIView *containerView;
/// The view the ring is drawn above; not retained.
@property (nonatomic, weak, nullable) UIView *referenceView;
/// Where the ring sits; automatic at first.
@property (nonatomic) UIFocusHaloEffectPosition position;
@end

NS_ASSUME_NONNULL_END
