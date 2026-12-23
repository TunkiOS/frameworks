//
//  RBDisplayList.m
//  RenderBox

#include <RenderBox/RBDisplayList.h>
#include <Render/Private/_RBDisplayListContents.h>

#if RB_OBJC_FOUNDATION

RBDisplayListRenderKey const RBDisplayListRenderRasterizationScale = @"rasterizationscale";

@interface RBDisplayList () <_RBDisplayListContents>
@end

@implementation RBDisplayList

- (BOOL)isEmpty {
    return YES;
}

- (BOOL)empty {
    return [self isEmpty];
}

- (void)renderInContext:(CGContextRef)context options:(id)options {}

- (id<RBDisplayListContents>)moveContents {
    return [[RBDisplayList alloc] init];
}

- (CGContextRef)beginCGContextWithAlpha:(float)alpha {
    return [self beginCGContextWithAlpha:alpha flags:0];
}

- (CGContextRef)beginCGContextWithAlpha:(float)alpha flags:(unsigned int)flags {
    return RBDrawingStateBeginCGContext(RBDisplayListGetState(self), alpha, flags);
}

- (void)endCGContext {
    RBDrawingStateEndCGContext(RBDisplayListGetState(self));
}

@end

RBDrawingState RBDisplayListGetState(RBDisplayList *list) {
    // An empty state uses its display list as its opaque handle.
    return (RBDrawingState)(__bridge void *)list;
}

#endif /* RB_OBJC_FOUNDATION */
