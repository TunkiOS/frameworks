#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIGeometry.h>
#import <UIKit/UIBezierPath.h>

NS_ASSUME_NONNULL_BEGIN

/// The curve of a shape's rounded corners.
API_AVAILABLE(ios(17.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
typedef NS_ENUM(NSInteger, UICornerCurve) {
    /// Whichever suits the shape.
    UICornerCurveAutomatic,
    /// A quarter circle.
    UICornerCurveCircular,
    /// A curve that eases into the straight edges.
    UICornerCurveContinuous,
} API_UNAVAILABLE(watchos);

@class UIShapeResolutionContext, UIResolvedShape;

/// An object that gives a concrete shape for a content's bounds.
API_AVAILABLE(ios(17.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos) NS_REFINED_FOR_SWIFT
@protocol UIShapeProvider <NSObject>
/// The shape for the context's content.
- (UIResolvedShape *)resolvedShapeInContext:(UIShapeResolutionContext *)context;
@end

/// A shape described against the bounds of whatever it is applied to: a
/// rectangle, a capsule or a circle filling them, or a fixed rectangle or path.
API_AVAILABLE(ios(17.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos) NS_REFINED_FOR_SWIFT
@interface UIShape : NSObject <UIShapeProvider, NSCopying>
/// Makes an empty object for the class's own factories to fill in.
- (instancetype)initWithCompatTag:(NSInteger)tag NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(_compatTag:));
/// A rectangle filling the bounds.
@property (class, nonatomic, readonly) UIShape *rectShape;
/// A rectangle filling the bounds whose shorter sides are half circles.
@property (class, nonatomic, readonly) UIShape *capsuleShape;
/// The largest circle centered in the bounds.
@property (class, nonatomic, readonly) UIShape *circleShape;
/// A rectangle filling the bounds, with rounded corners.
+ (instancetype)rectShapeWithCornerRadius:(CGFloat)cornerRadius;
/// A rectangle filling the bounds, with corners of the curve.
+ (instancetype)rectShapeWithCornerRadius:(CGFloat)cornerRadius cornerCurve:(UICornerCurve)cornerCurve;
/// A rectangle filling the bounds, rounding only the corners given.
+ (instancetype)rectShapeWithCornerRadius:(CGFloat)cornerRadius cornerCurve:(UICornerCurve)cornerCurve maskedCorners:(UIRectCorner)maskedCorners;
/// The rectangle, whatever the bounds.
+ (instancetype)fixedRectShapeWithRect:(CGRect)rect;
/// The rectangle with rounded corners, whatever the bounds.
+ (instancetype)fixedRectShapeWithRect:(CGRect)rect cornerRadius:(CGFloat)cornerRadius;
/// The rectangle, rounding only the corners given, whatever the bounds.
+ (instancetype)fixedRectShapeWithRect:(CGRect)rect cornerRadius:(CGFloat)cornerRadius cornerCurve:(UICornerCurve)cornerCurve maskedCorners:(UIRectCorner)maskedCorners;
/// The path, whatever the bounds.
+ (instancetype)shapeWithBezierPath:(UIBezierPath *)path NS_SWIFT_NAME(_compatShape(bezierPath:));
/// The shape the provider gives.
+ (instancetype)shapeWithProvider:(id<UIShapeProvider>)provider NS_SWIFT_NAME(_compatShape(provider:));
/// The shape with its edges moved in by the insets; negative values move them out.
- (UIShape *)shapeByApplyingInsets:(UIEdgeInsets)insets;
/// The shape with every edge moved in by the amount.
- (UIShape *)shapeByApplyingInset:(CGFloat)inset;
/// The shape for the context's content.
- (UIResolvedShape *)resolvedShapeInContext:(UIShapeResolutionContext *)context;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/// A shape made concrete for some bounds: its rectangle and its path.
API_AVAILABLE(ios(17.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos) NS_REFINED_FOR_SWIFT
@interface UIResolvedShape : NSObject <NSCopying>
/// The shape this was made from.
@property (nonatomic, readonly) UIShape *shape;
/// The rectangle that holds the path.
@property (nonatomic, readonly) CGRect boundingRect;
/// The outline.
@property (nonatomic, readonly) UIBezierPath *path;
/// The same shape with its edges moved in by the insets.
- (UIResolvedShape *)shapeByApplyingInsets:(UIEdgeInsets)insets;
/// The same shape with every edge moved in by the amount.
- (UIResolvedShape *)shapeByApplyingInset:(CGFloat)inset;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/// What a shape is made concrete against.
API_AVAILABLE(ios(17.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos) NS_REFINED_FOR_SWIFT
@interface UIShapeResolutionContext : NSObject
/// The shape of the content: a rectangle of its bounds.
@property (nonatomic, readonly) UIResolvedShape *contentShape;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// A context whose content is a plain rectangle of the bounds.
- (instancetype)initWithCompatContentBounds:(CGRect)bounds NS_DESIGNATED_INITIALIZER;
@end

NS_ASSUME_NONNULL_END
