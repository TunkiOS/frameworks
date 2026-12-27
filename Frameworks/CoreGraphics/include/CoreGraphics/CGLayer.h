#pragma once
#include <CoreGraphics/CGContext.h>
#include <CoreFoundation/CFDictionary.h>

CF_IMPLICIT_BRIDGING_ENABLED

/// An offscreen drawing made to be drawn many times in contexts like the one it was made for.
typedef struct CF_BRIDGED_TYPE(id) CGLayer *CGLayerRef;

/// Makes an empty layer suited to a context.
CG_EXTERN CGLayerRef _Nullable CGLayerCreateWithContext(CGContextRef _Nonnull target, CGSize extent, CFDictionaryRef _Nullable unused)
    CF_SWIFT_NAME(CGLayer.init(_:size:auxiliaryInfo:)) API_AVAILABLE(macos(10.4), ios(2.0));
/// The extent of a layer.
CG_EXTERN CGSize CGLayerGetSize(CGLayerRef _Nullable layer)
    CF_SWIFT_NAME(getter:CGLayer.size(self:)) API_AVAILABLE(macos(10.4), ios(2.0));
/// The context that draws into a layer.
CG_EXTERN CGContextRef _Nullable CGLayerGetContext(CGLayerRef _Nullable layer)
    CF_SWIFT_NAME(getter:CGLayer.context(self:)) API_AVAILABLE(macos(10.4), ios(2.0));
/// Draws a layer scaled to a rectangle.
CG_EXTERN void CGContextDrawLayerInRect(CGContextRef _Nullable target, CGRect place, CGLayerRef _Nullable layer)
    CF_SWIFT_NAME(CGContext.__draw(self:in:layer:)) API_AVAILABLE(macos(10.4), ios(2.0));
/// Draws a layer at its own size.
CG_EXTERN void CGContextDrawLayerAtPoint(CGContextRef _Nullable target, CGPoint place, CGLayerRef _Nullable layer)
    CF_SWIFT_NAME(CGContext.__draw(self:at:layer:)) API_AVAILABLE(macos(10.4), ios(2.0));

CF_IMPLICIT_BRIDGING_DISABLED
