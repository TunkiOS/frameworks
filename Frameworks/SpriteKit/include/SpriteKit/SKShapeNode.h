#pragma once
#import <SpriteKit/SKNode.h>
#import <SpriteKit/SKShader.h>
#import <SpriteKit/SpriteKitBase.h>
NS_ASSUME_NONNULL_BEGIN
/// A node that draws a stroked and filled vector shape.
SK_EXPORT @interface SKShapeNode : SKNode
/// Creates a shape from a Core Graphics path.
+ (instancetype)shapeNodeWithPath:(CGPathRef)path API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Creates a shape from a path, optionally recentering it on the node's origin.
+ (instancetype)shapeNodeWithPath:(CGPathRef)path centered:(BOOL)centered API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Creates a rectangular shape.
+ (instancetype)shapeNodeWithRect:(CGRect)rect API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Creates a rectangle of the given size centered on the node's origin.
+ (instancetype)shapeNodeWithRectOfSize:(CGSize)size API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Creates a rectangle with rounded corners.
+ (instancetype)shapeNodeWithRect:(CGRect)rect cornerRadius:(CGFloat)cornerRadius API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Creates a centered rectangle with rounded corners.
+ (instancetype)shapeNodeWithRectOfSize:(CGSize)size cornerRadius:(CGFloat)cornerRadius API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Creates a circle of the given radius centered on the node's origin.
+ (instancetype)shapeNodeWithCircleOfRadius:(CGFloat)radius API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Creates an ellipse inscribed in the given rectangle.
+ (instancetype)shapeNodeWithEllipseInRect:(CGRect)rect API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Creates an ellipse of the given size centered on the node's origin.
+ (instancetype)shapeNodeWithEllipseOfSize:(CGSize)size API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Creates an open shape connecting the points with straight segments.
+ (instancetype)shapeNodeWithPoints:(CGPoint *)points count:(size_t)numPoints API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Creates a shape following a smooth curve through the points.
+ (instancetype)shapeNodeWithSplinePoints:(CGPoint *)points count:(size_t)numPoints API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// The path that defines the shape.
@property (nonatomic, nullable) CGPathRef path;
/// The color of the outline.
@property (nonatomic, retain) SKColor *strokeColor;
/// The color of the interior.
@property (nonatomic, retain) SKColor *fillColor;
/// How the shape is blended with what is behind it.
@property (nonatomic) SKBlendMode blendMode;
/// Whether edges are smoothed when drawn.
@property (nonatomic, getter = isAntialiased) BOOL antialiased;
/// Width of the outline in points.
@property (nonatomic) CGFloat lineWidth;
/// Width of a glow drawn around the outline, in points.
@property (nonatomic) CGFloat glowWidth;
/// How the ends of open subpaths are drawn.
@property (nonatomic) CGLineCap lineCap;
/// How segments are joined at corners.
@property (nonatomic) CGLineJoin lineJoin;
/// The limit at which mitered joins are converted to bevels.
@property (nonatomic) CGFloat miterLimit;
/// The total length of the path's outline, in points.
@property (nonatomic, readonly) CGFloat lineLength;
/// An image used to fill the interior instead of a plain color.
@property (nonatomic, retain, nullable) SKTexture *fillTexture API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// A custom shader used to fill the interior.
@property (nonatomic, retain, nullable) SKShader *fillShader API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// An image used to draw the outline instead of a plain color.
@property (nonatomic, retain, nullable) SKTexture *strokeTexture API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// A custom shader used to draw the outline.
@property (nonatomic, retain, nullable) SKShader *strokeShader API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Values for the custom shader attributes of the shape, keyed by attribute name.
@property (nonatomic, nonnull, copy) NSDictionary<NSString *, SKAttributeValue *> *attributeValues API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Returns the value stored for the named shader attribute, or nil.
- (nullable SKAttributeValue*)valueForAttributeNamed:(nonnull NSString *)key API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Stores a value for the named shader attribute.
- (void)setValue:(SKAttributeValue*)value forAttributeNamed:(nonnull NSString *)key NS_SWIFT_NAME(setValue(_:forAttribute:)) API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
@end
NS_ASSUME_NONNULL_END
