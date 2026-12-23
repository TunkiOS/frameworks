//
//  RBDrawingState.m
//  RenderBox

#include <RenderBox/RBDrawingState.h>

#if RB_OBJC_FOUNDATION

#include <RenderBox/RBDisplayList.h>
#include <stdlib.h>
#include <string.h>

RBDrawingState RBDrawingStateInit(RBDrawingState source) {
    CFRetain(source);
    return source;
}

void RBDrawingStateDestroy(RBDrawingState state) {
    CFRelease(state);
}

RBDisplayList *RBDrawingStateGetDisplayList(RBDrawingState state) {
    return (__bridge RBDisplayList *)(void *)state;
}

RBColorSpace RBDrawingStateGetDefaultColorSpace(RBDrawingState state) {
    return RBDrawingStateGetDisplayList(state).defaultColorSpace;
}

uint32_t RBDrawingStateGetIdentifier(RBDrawingState state) {
    return 0;
}

void RBDrawingStateSetIdentifier(RBDrawingState state, uint32_t identifier, NSUUID *ns) {}

RBUUID RBDrawingStateGetIdentifierNamespace2(RBDrawingState state) {
    RBUUID uuid;
    memset(&uuid, 0, sizeof(uuid));
    return uuid;
}

void RBDrawingStateSetIdentifier2(RBDrawingState state, uint32_t identifier, RBUUID ns) {}

void RBDrawingStateSetTransition(RBDrawingState state, RBTransition *transition) {}

void RBDrawingStateSetAttribute(RBDrawingState state, id value, uint32_t attribute) {}

void RBDrawingStateAddAnimationStyle(RBDrawingState state, RBAnimation *animation, RBUUID id) {}

CGAffineTransform RBDrawingStateGetCTM(RBDrawingState state) {
    return CGAffineTransformIdentity;
}

void RBDrawingStateSetCTM(RBDrawingState state, CGAffineTransform transform) {}

void RBDrawingStateConcatCTM(RBDrawingState state, CGAffineTransform transform) {}

void RBDrawingStateTranslateCTM(RBDrawingState state, CGFloat x, CGFloat y) {}

void RBDrawingStateScaleCTM(RBDrawingState state, CGFloat x, CGFloat y) {}

void RBDrawingStateRotateCTM(RBDrawingState state, CGFloat radians) {}

CGRect RBDrawingStateGetClipBoundingBox(RBDrawingState state) {
    return CGRectNull;
}

void RBDrawingStateClipShape(RBDrawingState state, RBShape *shape, uint32_t mode) {
    RBDrawingStateClipShape2(state, shape, 1.0f, mode);
}

void RBDrawingStateClipShape2(RBDrawingState state, RBShape *shape, float alpha, uint32_t mode) {}

void RBDrawingStateDrawShape(RBDrawingState state, RBShape *shape, RBFill *fill, float alpha, RBBlendMode mode) {}

void RBDrawingStateDrawDisplayList(RBDrawingState state, id<RBDisplayListContents> contents) {
    RBDrawingStateDrawDisplayList2(state, contents, 1.0f);
}

void RBDrawingStateDrawDisplayList2(RBDrawingState state, id<RBDisplayListContents> contents, float alpha) {}

RBDrawingState RBDrawingStateBeginLayer(RBDrawingState state, RBLayerFlags flags) {
    return state;
}

void RBDrawingStateDrawLayer(RBDrawingState state, RBDrawingState layer, float alpha, RBBlendMode mode) {}

void RBDrawingStateClipLayer(RBDrawingState state, RBDrawingState layer, float alpha, uint32_t mode) {}

RBDrawingState _Nullable RBDrawingStateFromCGContext(CGContextRef context, float *alpha, RBBlendMode *blendMode) {
    return NULL;
}

CGContextRef RBDrawingStateBeginCGContext(RBDrawingState state, float alpha, uint32_t flags) {
    // Give the callback a valid context with an empty clip.
    CGContextRef context = CGBitmapContextCreate(NULL, 1, 1, 8, 1, NULL, (CGBitmapInfo)kCGImageAlphaOnly);
    if (!context) {
        abort();
    }
    CGContextClipToRect(context, CGRectZero);
    return (CGContextRef)CFAutorelease(context);
}

void RBDrawingStateEndCGContext(RBDrawingState state) {}

void RBDrawingStateAddPredicateStyle(RBDrawingState state, RBDisplayListPredicate *predicate) {}

void RBDrawingStateAddTransformStyle(RBDrawingState state, RBDisplayListTransform *transform) {}

void RBDrawingStateAddProjectionStyle(RBDrawingState state, const float *matrix) {}

void RBDrawingStateAddAffineTransformStyle(RBDrawingState state, const CGAffineTransform *transform) {}

void RBDrawingStateAddRotationStyle(RBDrawingState state, CGFloat angle, CGPoint anchor) {}

void RBDrawingStateAddRotation3DStyle(RBDrawingState state, CGFloat angle, float axisX, float axisY, float axisZ, float anchorX, float anchorY, float anchorZ, CGFloat perspective, CGFloat flipWidth) {}

void RBDrawingStateAddPathProjectionStyle(RBDrawingState state, CGPoint startPoint, CGPoint endPoint, RBPath path, const CGAffineTransform *transform, uint32_t flags) {}

void RBDrawingStateAddBlurFilter(RBDrawingState state, CGFloat radius, CGRect bounds, RBBlurFlags flags) {}

void RBDrawingStateAddVariableBlurFilter(RBDrawingState state, CGFloat radius, RBFill *mask, CGRect bounds, RBBlurFlags flags) {}

void RBDrawingStateAddVariableBlurLayer(RBDrawingState state, RBDrawingState layer, float alpha, CGFloat scale, CGFloat radius, CGRect bounds, RBBlurFlags flags) {}

void RBDrawingStateAddColorMatrixFilter(RBDrawingState state, const float *matrix, RBColorFilterFlags flags) {}

void RBDrawingStateAddColorMultiplyFilter(RBDrawingState state, RBColor color, RBColorFilterFlags flags) {}

void RBDrawingStateAddAlphaMultiplyFilter(RBDrawingState state, RBColor color, RBColorFilterFlags flags) {}

void RBDrawingStateAddAlphaMultiplyFilter2(RBDrawingState state, RBColor color, RBColorSpace colorSpace, RBColorFilterFlags flags) {}

void RBDrawingStateAddHueRotationFilter(RBDrawingState state, CGFloat radians, RBColorFilterFlags flags) {}

void RBDrawingStateAddSaturationFilter(RBDrawingState state, float amount, RBColorFilterFlags flags) {}

void RBDrawingStateAddBrightnessFilter(RBDrawingState state, float amount, RBColorFilterFlags flags) {}

void RBDrawingStateAddContrastFilter(RBDrawingState state, float amount, RBColorFilterFlags flags) {}

void RBDrawingStateAddColorInvertFilter(RBDrawingState state, float amount, RBColorFilterFlags flags) {}

void RBDrawingStateAddGrayscaleFilter(RBDrawingState state, float amount, RBColorFilterFlags flags) {}

void RBDrawingStateAddLuminanceToAlphaFilter(RBDrawingState state, RBColorFilterFlags flags) {}

void RBDrawingStateAddAlphaThresholdFilter(RBDrawingState state, float minimum, float maximum, RBColor color) {}

void RBDrawingStateAddAlphaGradientFilter(RBDrawingState state, NSInteger count, const RBColor *colors, const CGFloat *locations, RBGradientFlags flags) {}

void RBDrawingStateAddShadowStyle(RBDrawingState state, CGFloat radius, CGSize offset, RBColor color, RBBlendMode blend, RBShadowFlags flags) {}

void RBDrawingStateAddShadowStyle3(RBDrawingState state, CGFloat radius, float midpoint, CGSize offset, RBColor color, RBColorSpace space, RBBlendMode blend, RBShadowFlags flags) {}

void RBDrawingStateAddShaderFilter(RBDrawingState state, RBShader *shader, CGSize maxSampleOffset, const CGRect *_Nullable bounds, RBShaderFilterFlags flags) {}

void RBDrawingStateAddColorMonochromeFilter(RBDrawingState state, float amount, RBColor color, float bias, RBColorFilterFlags flags) {}

void RBDrawingStateAddLuminanceCurveFilter(RBDrawingState state, const float *curve, RBColor color, RBColorFilterFlags flags) {}

void RBDrawingStateAddRGBACurvesFilter(RBDrawingState state, const float *curves, RBColorFilterFlags flags) {}

#endif /* RB_OBJC_FOUNDATION */
