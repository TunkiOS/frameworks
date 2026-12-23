#import <UIKit/UIViewLayoutRegion.h>

// The depth of a bar region made without one: a toolbar's.
static const CGFloat UIViewLayoutRegionDefaultBarExtent = 44;

@interface UIViewLayoutRegion ()
- (instancetype)_compatInitWithArea:(NSInteger)area axis:(UIViewLayoutRegionAdaptivityAxis)axis edge:(NSUInteger)edge
                        directional:(BOOL)directional extent:(CGFloat)extent __attribute__((objc_method_family(init)));
@end

@implementation UIViewLayoutRegion

- (instancetype)_compatInitWithArea:(NSInteger)area axis:(UIViewLayoutRegionAdaptivityAxis)axis edge:(NSUInteger)edge
                        directional:(BOOL)directional extent:(CGFloat)extent {
    if ((self = [super init])) {
        __compatArea = area;
        __compatAxis = axis;
        __compatEdge = edge;
        __compatDirectional = directional;
        __compatExtent = extent;
    }
    return self;
}

+ (UIViewLayoutRegion *)safeAreaLayoutRegionWithCornerAdaptation:(UIViewLayoutRegionAdaptivityAxis)adaptivityAxis {
    return [[self alloc] _compatInitWithArea:0 axis:adaptivityAxis edge:0 directional:NO extent:0];
}

+ (UIViewLayoutRegion *)marginsLayoutRegionWithCornerAdaptation:(UIViewLayoutRegionAdaptivityAxis)adaptivityAxis {
    return [[self alloc] _compatInitWithArea:1 axis:adaptivityAxis edge:0 directional:NO extent:0];
}

+ (UIViewLayoutRegion *)readableContentLayoutRegionWithCornerAdaptation:(UIViewLayoutRegionAdaptivityAxis)adaptivityAxis {
    return [[self alloc] _compatInitWithArea:2 axis:adaptivityAxis edge:0 directional:NO extent:0];
}

+ (UIViewLayoutRegion *)layoutRegionForBarOnEdge:(UIRectEdge)edge extent:(CGFloat)extent {
    return [[self alloc] _compatInitWithArea:3 axis:UIViewLayoutRegionAdaptivityAxisNone edge:edge directional:NO extent:extent];
}

+ (UIViewLayoutRegion *)layoutRegionForBarOnDirectionalEdge:(NSDirectionalRectEdge)edge extent:(CGFloat)extent {
    return [[self alloc] _compatInitWithArea:3 axis:UIViewLayoutRegionAdaptivityAxisNone edge:edge directional:YES extent:extent];
}

+ (UIViewLayoutRegion *)layoutRegionForBarOnEdge:(UIRectEdge)edge {
    return [self layoutRegionForBarOnEdge:edge extent:UIViewLayoutRegionDefaultBarExtent];
}

+ (UIViewLayoutRegion *)layoutRegionForBarOnDirectionalEdge:(NSDirectionalRectEdge)edge {
    return [self layoutRegionForBarOnDirectionalEdge:edge extent:UIViewLayoutRegionDefaultBarExtent];
}

- (BOOL)isEqual:(id)object {
    if (object == self) return YES;
    if (![object isKindOfClass:[UIViewLayoutRegion class]]) return NO;
    UIViewLayoutRegion *other = object;
    return other._compatArea == __compatArea && other._compatAxis == __compatAxis && other._compatEdge == __compatEdge
        && other._compatDirectional == __compatDirectional && other._compatExtent == __compatExtent;
}

- (NSUInteger)hash {
    return (NSUInteger)__compatArea * 31 + __compatAxis * 7 + __compatEdge * 3 + (NSUInteger)__compatExtent + (__compatDirectional ? 1 : 0);
}

@end
