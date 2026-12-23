//
//  RBSymbolUpdate.m
//  RenderBox

#include <RenderBox/RBSymbolUpdate.h>

#if RB_OBJC_FOUNDATION

#include <CoreGraphics/CoreGraphics.h>
#include <Foundation/Foundation.h>
#include <math.h>
#include <stdint.h>

// Symbol updates are placeholders until the symbol renderer is implemented.
double RBSymbolUpdateNextTime(RBSymbolUpdate update) { return INFINITY; }
uint32_t RBSymbolUpdateStyleMask(RBSymbolUpdate update) { return 0; }
intptr_t RBSymbolUpdateGroupCount(RBSymbolUpdate update) { return 0; }
intptr_t RBSymbolUpdateGroupSize(RBSymbolUpdate update, intptr_t group) { return 0; }
CGImageRef RBSymbolUpdateTemplateImage(RBSymbolUpdate update, double *scale, float *opacity) { return NULL; }
void RBSymbolUpdateDrawWithStyleResolver(RBSymbolUpdate update, RBDrawingState state, RBColor (^resolver)(RBSymbolStyle, NSString *)) {}
float RBSymbolUpdateLayerDrawingOpacity(RBSymbolUpdateLayer layer) { return 0; }
RBSymbolStyle RBSymbolUpdateLayerStyle(RBSymbolUpdateLayer layer) { return RBSymbolStylePrimary; }
NSString *RBSymbolUpdateLayerColorName(RBSymbolUpdateLayer layer) { return nil; }
CGColorRef RBSymbolUpdateLayerDefaultColor(RBSymbolUpdateLayer layer) { return NULL; }
RBPath RBSymbolUpdateLayerPath(RBSymbolUpdateLayer layer, CGAffineTransform *transform, RBSymbolUpdateLayerFlags flags) {
    *transform = CGAffineTransformIdentity;
    return RBPathNull;
}
void RBSymbolUpdateLayerDraw(RBSymbolUpdateLayer layer, RBDrawingState state, RBColor color, float opacity, RBBlendMode blendMode, RBSymbolUpdateLayerFlags flags) {}
void RBSymbolUpdateLayerClip(RBSymbolUpdateLayer layer, RBDrawingState state, float alpha, uint32_t mode, RBSymbolUpdateLayerFlags flags) {}

#endif /* RB_OBJC_FOUNDATION */
