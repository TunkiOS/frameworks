//
//  RBSymbolAnimator.m
//  RenderBox

#include <RenderBox/RBSymbolAnimator.h>

#if RB_OBJC_FOUNDATION

@implementation RBSymbolAnimator

// TODO

- (RBSymbolUpdate)beginUpdateWithRenderingMode:(RBSymbolRenderingMode)mode {
    return [self beginUpdateWithRenderingMode:mode position:NULL size:NULL flags:0];
}

- (RBSymbolUpdate)beginUpdateWithRenderingMode:(RBSymbolRenderingMode)mode position:(const CGPoint *)position size:(const CGSize *)size flags:(RBSymbolUpdateFlags)flags {
    [self doesNotRecognizeSelector:_cmd];
    __builtin_trap();
}

- (void)endUpdate:(RBSymbolUpdate)update {}

@end

#endif /* RB_OBJC_FOUNDATION */
