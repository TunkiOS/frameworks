//
//  RBFill.m
//  RenderBox

#include <RenderBox/RBFill.h>

#if RB_OBJC_FOUNDATION

@implementation RBFill

- (void)setMeshGradientType:(uint32_t)type positions:(const float *)positions colors:(const RBColor *)colors count:(NSUInteger)count width:(NSUInteger)width background:(RBColor)background colorSpace:(RBColorSpace)space flags:(uint32_t)flags {}

- (void)setShader:(RBShader *)shader bounds:(const CGRect *_Nullable)bounds flags:(uint32_t)flags {}

- (void)setORBImage:(RBImage)image transform:(CGAffineTransform)transform interpolation:(RBInterpolationMode)interpolation tintColor:(RBColor)tint flags:(uint32_t)flags {}

- (void)set9PartORBImage:(RBImage)image transform:(CGAffineTransform)transform destinationRect:(CGRect)rect capInsets:(RBImageCapInsets)insets repeat:(bool)repeats interpolation:(RBInterpolationMode)interpolation tintColor:(RBColor)tint flags:(uint32_t)flags {}

- (void)setTiledORBImage:(RBImage)image transform:(CGAffineTransform)transform sourceRect:(CGRect)source interpolation:(RBInterpolationMode)interpolation tintColor:(RBColor)tint flags:(uint32_t)flags {}

- (void)setColor:(RBColor)color {}

- (void)concat:(CGAffineTransform)transform {}

- (void)setAxialGradientStartPoint:(CGPoint)start endPoint:(CGPoint)end stopCount:(NSInteger)count colors:(const RBColor *)colors locations:(const CGFloat *_Nullable)locations flags:(RBGradientFlags)flags {}

- (void)setRadialGradientCenter:(CGPoint)center startRadius:(CGFloat)start endRadius:(CGFloat)end stopCount:(NSInteger)count colors:(const RBColor *)colors locations:(const CGFloat *_Nullable)locations flags:(RBGradientFlags)flags {}

- (void)setRadialGradientStartCenter:(CGPoint)start startRadius:(CGFloat)startRadius endCenter:(CGPoint)end endRadius:(CGFloat)endRadius stopCount:(NSInteger)count colors:(const RBColor *)colors locations:(const CGFloat *_Nullable)locations flags:(RBGradientFlags)flags {}

- (void)setConicGradientCenter:(CGPoint)center angle:(CGFloat)angle stopCount:(NSInteger)count colors:(const RBColor *)colors locations:(const CGFloat *_Nullable)locations flags:(RBGradientFlags)flags {}

- (void)setAngularGradientCenter:(CGPoint)center startAngle:(CGFloat)start endAngle:(CGFloat)end stopCount:(NSInteger)count colors:(const RBColor *)colors colorSpace:(RBColorSpace)space locations:(const CGFloat *_Nullable)locations flags:(RBGradientFlags)flags {}

@end

#endif /* RB_OBJC_FOUNDATION */
