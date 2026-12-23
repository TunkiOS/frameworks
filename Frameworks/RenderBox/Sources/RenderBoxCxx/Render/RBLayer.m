//
//  RBLayer.m
//  RenderBox

#include <RenderBox/RBLayer.h>

#if RB_OBJC_FOUNDATION

@implementation RBLayer

- (BOOL)isDrawableAvailable {
    return NO;
}

- (BOOL)displayWithBounds:(CGRect)bounds callback:(void (RB_NOESCAPE ^)(RBDisplayList *list))callback {
    if (CGRectIsEmpty(bounds)) {
        return NO;
    }
    RBDisplayList *list = [[RBDisplayList alloc] init];
    callback(list);
    return YES;
}

- (void)drawInDisplayList:(RBDisplayList *)list {}

- (void)waitUntilAsyncRenderingCompleted {}

@end

#endif /* RB_OBJC_FOUNDATION */
