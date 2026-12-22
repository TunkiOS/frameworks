#pragma once
#import <SpriteKit/SKNode.h>
#import <SpriteKit/SKShader.h>
#import <SpriteKit/SpriteKitBase.h>
NS_ASSUME_NONNULL_BEGIN
/// A node that draws a path: its inside filled and its outline stroked, each with a color, texture or shader.
/// See https://developer.apple.com/documentation/spritekit/skshapenode
SK_EXPORT @interface SKShapeNode : SKNode
/// A shape of the path, in the node's coordinates.
+ (instancetype)shapeNodeWithPath:(CGPathRef)path API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// A shape of the path; with `centered` YES the path is first moved so the middle of its bounds is at the node's origin.
+ (instancetype)shapeNodeWithPath:(CGPathRef)path centered:(BOOL)centered API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// A shape of the rectangle, in the node's coordinates.
+ (instancetype)shapeNodeWithRect:(CGRect)rect API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// A rectangle of the size with its middle at the node's origin.
+ (instancetype)shapeNodeWithRectOfSize:(CGSize)size API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// A rectangle with rounded corners; the radius is limited to half the shorter side.
+ (instancetype)shapeNodeWithRect:(CGRect)rect cornerRadius:(CGFloat)cornerRadius API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// A rectangle of the size with rounded corners, with its middle at the node's origin.
+ (instancetype)shapeNodeWithRectOfSize:(CGSize)size cornerRadius:(CGFloat)cornerRadius API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// A circle of the radius around the node's origin.
+ (instancetype)shapeNodeWithCircleOfRadius:(CGFloat)radius API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// The ellipse that just fits inside the rectangle.
+ (instancetype)shapeNodeWithEllipseInRect:(CGRect)rect API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// An ellipse of the width and height, with its middle at the node's origin.
+ (instancetype)shapeNodeWithEllipseOfSize:(CGSize)size API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// An open line through the points in order, joined by straight segments.
+ (instancetype)shapeNodeWithPoints:(CGPoint *)points count:(size_t)numPoints API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// An open, smooth curve that passes through each point in order.
+ (instancetype)shapeNodeWithSplinePoints:(CGPoint *)points count:(size_t)numPoints API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// The outline of the shape, in the node's coordinates; nil draws nothing.
@property (nonatomic, nullable) CGPathRef path;
/// The color the outline is drawn in; white by default.
@property (nonatomic, retain) SKColor *strokeColor;
/// The color the inside is filled with; clear (no fill) by default.
@property (nonatomic, retain) SKColor *fillColor;
/// How the shape's pixels are combined with what is already drawn behind it.
@property (nonatomic) SKBlendMode blendMode;
/// Whether the shape's edges are smoothed rather than stepped.
@property (nonatomic, getter = isAntialiased) BOOL antialiased;
/// The thickness of the outline, in points; negative values are taken as 0.
@property (nonatomic) CGFloat lineWidth;
/// How far a soft glow in the stroke color spreads from the outline, in points; 0 draws none.
@property (nonatomic) CGFloat glowWidth;
/// The shape drawn at the ends of an open outline.
@property (nonatomic) CGLineCap lineCap;
/// The shape drawn where two segments of the outline meet at a corner.
@property (nonatomic) CGLineJoin lineJoin;
/// For pointed corners: how long the point may grow, relative to the line width, before the corner is cut flat instead.
@property (nonatomic) CGFloat miterLimit;
/// The length of the whole path, in points.
@property (nonatomic, readonly) CGFloat lineLength;
/// A texture painted inside the shape, tinted by the fill color.
@property (nonatomic, retain, nullable) SKTexture *fillTexture API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// A fragment shader that computes the pixels of the inside.
@property (nonatomic, retain, nullable) SKShader *fillShader API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// A texture painted along the outline, tinted by the stroke color.
@property (nonatomic, retain, nullable) SKTexture *strokeTexture API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// A fragment shader that computes the pixels of the outline.
@property (nonatomic, retain, nullable) SKShader *strokeShader API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// The values this shape gives its shaders' attributes, by attribute name.
@property (nonatomic, nonnull, copy) NSDictionary<NSString *, SKAttributeValue *> *attributeValues API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The value this shape gives the shader attribute of that name, or nil if none was set.
- (nullable SKAttributeValue*)valueForAttributeNamed:(nonnull NSString *)key API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Sets the value this shape gives the shader attribute of that name.
- (void)setValue:(SKAttributeValue*)value forAttributeNamed:(nonnull NSString *)key NS_SWIFT_NAME(setValue(_:forAttribute:)) API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
@end
NS_ASSUME_NONNULL_END
