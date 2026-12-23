//
//  RBDisplayListPredicate.m
//  RenderBox

#include <RenderBox/RBDisplayListPredicate.h>

#if RB_OBJC_FOUNDATION

@implementation RBDisplayListPredicate

- (void)removeAll {}

- (void)addConditionWithFillColor:(RBColor)color colorSpace:(RBColorSpace)colorSpace {}

- (id<RBDisplayListContents>)copyFilteredDisplayList:(id<RBDisplayListContents>)list {
    return list;
}

@end

#endif /* RB_OBJC_FOUNDATION */
