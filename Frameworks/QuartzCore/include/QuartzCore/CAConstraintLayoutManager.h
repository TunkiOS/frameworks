#import <QuartzCore/CALayer.h>

NS_ASSUME_NONNULL_BEGIN

/// Which part of a layer's frame a constraint ties down: an edge, a middle
/// or a size.
API_AVAILABLE_BEGIN(macCatalyst(13.1))
typedef NS_ENUM(int, CAConstraintAttribute) {
    /// The left edge.
    kCAConstraintMinX NS_SWIFT_NAME(minX),
    /// The middle across.
    kCAConstraintMidX NS_SWIFT_NAME(midX),
    /// The right edge.
    kCAConstraintMaxX NS_SWIFT_NAME(maxX),
    /// The width.
    kCAConstraintWidth NS_SWIFT_NAME(width),
    /// The bottom edge.
    kCAConstraintMinY NS_SWIFT_NAME(minY),
    /// The middle up.
    kCAConstraintMidY NS_SWIFT_NAME(midY),
    /// The top edge.
    kCAConstraintMaxY NS_SWIFT_NAME(maxY),
    /// The height.
    kCAConstraintHeight NS_SWIFT_NAME(height)
};

@interface CALayer (CAConstraintLayoutManager)
/// The constraints that place the layer according to its superlayer layout manager.
@property (nullable, copy) NSArray<CAConstraint *> *constraints;
/// Appends a constraint.
- (void)addConstraint:(CAConstraint *)c;
@end
API_AVAILABLE_END

/// A rule that ties one attribute of a layer's frame to an attribute of the
/// superlayer's bounds or of a sibling's frame, as a scale and an offset:
/// the layer's attribute is `scale` times the other's, plus `offset`.
API_AVAILABLE(macos(10.5), macCatalyst(13.1))
@interface CAConstraint : NSObject <NSSecureCoding>
{
@private
  NSString *_srcId;
  CAConstraintAttribute _srcAttr :16;
  CAConstraintAttribute _attr :16;
  CGFloat _scale, _offset;
}

/// The attribute of the constrained layer.
@property (readonly) CAConstraintAttribute attribute;
/// The name of the layer read, or "superlayer".
@property (readonly) NSString *sourceName;
/// The attribute read from that layer.
@property (readonly) CAConstraintAttribute sourceAttribute;
/// The factor applied to the value read.
@property (readonly) CGFloat scale;
/// The amount added after scaling.
@property (readonly) CGFloat offset;

/// Makes a constraint with a scale and an offset.
+ (instancetype)constraintWithAttribute:(CAConstraintAttribute)attr relativeTo:(NSString *)srcId attribute:(CAConstraintAttribute)srcAttr scale:(CGFloat)m offset:(CGFloat)c NS_SWIFT_NAME(constraint(attribute:relativeTo:attribute:scale:offset:));
/// Makes a constraint with an offset and a scale of one.
+ (instancetype)constraintWithAttribute:(CAConstraintAttribute)attr relativeTo:(NSString *)srcId attribute:(CAConstraintAttribute)srcAttr offset:(CGFloat)c NS_SWIFT_NAME(constraint(attribute:relativeTo:attribute:offset:));
/// Makes a constraint with a scale of one and no offset.
+ (instancetype)constraintWithAttribute:(CAConstraintAttribute)attr relativeTo:(NSString *)srcId attribute:(CAConstraintAttribute)srcAttr NS_SWIFT_NAME(constraint(attribute:relativeTo:attribute:));
/// Makes a constraint with a scale and an offset.
- (instancetype)initWithAttribute:(CAConstraintAttribute)attr relativeTo:(NSString *)srcId attribute:(CAConstraintAttribute)srcAttr scale:(CGFloat)m offset:(CGFloat)c;

@end

/// A layout manager that applies each sublayer's constraints, in order.
API_AVAILABLE(macos(10.5), macCatalyst(13.1))
@interface CAConstraintLayoutManager : NSObject <CALayoutManager>
/// Makes a layout manager.
+ (instancetype)layoutManager NS_SWIFT_NAME(layoutManager());
@end

NS_ASSUME_NONNULL_END
