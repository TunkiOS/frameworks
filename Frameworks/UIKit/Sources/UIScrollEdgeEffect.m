#import <UIKit/UIScrollView.h>

@interface UIScrollEdgeEffectStyle ()
+ (UIScrollEdgeEffectStyle *)_compatMakeStyle;
- (instancetype)_compatInitWithStyleIdentity __attribute__((objc_method_family(init)));
@end

@interface UIScrollEdgeEffect ()
- (instancetype)_compatInitWithAutomaticStyle __attribute__((objc_method_family(init)));
@end

// The three styles are fixed objects, told apart by identity only.
@implementation UIScrollEdgeEffectStyle

+ (UIScrollEdgeEffectStyle *)_compatMakeStyle {
    return [[self alloc] _compatInitWithStyleIdentity];
}

- (instancetype)_compatInitWithStyleIdentity {
    return [super init];
}

+ (UIScrollEdgeEffectStyle *)automaticStyle {
    static UIScrollEdgeEffectStyle *style;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ style = [self _compatMakeStyle]; });
    return style;
}

+ (UIScrollEdgeEffectStyle *)softStyle {
    static UIScrollEdgeEffectStyle *style;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ style = [self _compatMakeStyle]; });
    return style;
}

+ (UIScrollEdgeEffectStyle *)hardStyle {
    static UIScrollEdgeEffectStyle *style;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ style = [self _compatMakeStyle]; });
    return style;
}

@end

@implementation UIScrollEdgeEffect

+ (instancetype)_compatMakeEdgeEffect {
    return [[self alloc] _compatInitWithAutomaticStyle];
}

// An effect of no edge has the automatic style too.
- (instancetype)init {
    return [self _compatInitWithAutomaticStyle];
}

- (instancetype)_compatInitWithAutomaticStyle {
    if ((self = [super init])) {
        _style = UIScrollEdgeEffectStyle.automaticStyle;
    }
    return self;
}

@end
