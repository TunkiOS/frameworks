//
//  RBDisplayListInterpolator.m
//  RenderBox

#include <RenderBox/RBDisplayListInterpolator.h>

#if RB_OBJC_FOUNDATION

RBDisplayListInterpolatorOptionKey const RBDisplayListInterpolatorTransition = @"transition";
RBDisplayListInterpolatorOptionKey const RBDisplayListInterpolatorAnimation = @"animation";
RBDisplayListInterpolatorOptionKey const RBDisplayListInterpolatorFadeInOutFraction = @"fadeInOutFraction";

// Display lists are not recorded yet, so there is nothing to draw between two
// of them: a transition is over as soon as it starts, and what it leads to shows.
@implementation RBDisplayListInterpolator

+ (instancetype)interpolatorWithFrom:(id<RBDisplayListContents>)from to:(id<RBDisplayListContents>)to options:(NSDictionary<RBDisplayListInterpolatorOptionKey, id> *)options {
    return [[self alloc] initWithFrom:from to:to options:options];
}

+ (instancetype)newInterpolatorWithFrom:(id<RBDisplayListContents>)from to:(id<RBDisplayListContents>)to options:(NSDictionary<RBDisplayListInterpolatorOptionKey, id> *)options {
    return [[self alloc] initWithFrom:from to:to options:options];
}

- (instancetype)initWithFrom:(id<RBDisplayListContents>)from to:(id<RBDisplayListContents>)to options:(NSDictionary<RBDisplayListInterpolatorOptionKey, id> *)options {
    self = [super init];
    if (self) {
        _from = from;
        _to = to;
        _options = [options copy];
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone {
    return [[RBDisplayListInterpolator allocWithZone:zone] initWithFrom:_from to:_to options:_options];
}

- (double)activeDuration { return 0; }

- (CGRect)boundingRectWithProgress:(float)progress { return CGRectNull; }
- (id<RBDisplayListContents>)contentsWithProgress:(float)progress { return _to; }
- (id<RBDisplayListContents>)copyContentsWithProgress:(float)progress { return _to; }
- (double)maxAbsoluteVelocityWithProgress:(float)progress { return 0; }

- (void)drawInState:(RBDrawingState)state by:(float)by {}

@end

#endif /* RB_OBJC_FOUNDATION */
