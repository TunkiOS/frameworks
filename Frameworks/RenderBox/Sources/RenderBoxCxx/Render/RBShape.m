//
//  RBShape.m
//  RenderBox

#include <RenderBox/RBShape.h>

#if RB_OBJC_FOUNDATION

@implementation RBShape

- (CGRect)boundingRect {
    return CGRectNull;
}

- (BOOL)isAntialiased {
    return _renderingMode != RBShapeRenderingModeNoAntialiasing;
}

- (void)setAntialiased:(BOOL)antialiased {
    _renderingMode = antialiased ? RBShapeRenderingModeAntialiased : RBShapeRenderingModeNoAntialiasing;
}

- (void)setInfinite {}

- (void)setEmpty {}

- (void)setRect:(CGRect)rect {}

- (void)setEllipseInRect:(CGRect)rect {}

- (void)setRoundedRect:(CGRect)rect cornerSize:(CGSize)cornerSize cornerStyle:(RBPathRoundedCornerStyle)cornerStyle {}

- (void)setPath:(CGPathRef)path {}

- (void)setORBPath:(RBPath)path transform:(CGAffineTransform)transform {}

- (void)setStrokedRect:(CGRect)rect lineWidth:(CGFloat)lineWidth {}

- (void)setStrokedCircleAtPoint:(CGPoint)point radius:(CGFloat)radius lineWidth:(CGFloat)lineWidth {}

- (void)setStrokedRoundedRect:(CGRect)rect cornerRadius:(CGFloat)cornerRadius cornerStyle:(RBPathRoundedCornerStyle)cornerStyle lineWidth:(CGFloat)lineWidth {}

- (void)setStrokedORBPath:(RBPath)path transform:(CGAffineTransform)transform lineWidth:(CGFloat)lineWidth lineCap:(CGLineCap)lineCap lineJoin:(CGLineJoin)lineJoin miterLimit:(CGFloat)miterLimit dashPhase:(CGFloat)dashPhase dashPattern:(const CGFloat *_Nullable)dashPattern dashCount:(NSInteger)dashCount {}

@end

#endif /* RB_OBJC_FOUNDATION */
