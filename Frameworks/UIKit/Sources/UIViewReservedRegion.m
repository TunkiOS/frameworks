#import <UIKit/UIViewReservedRegion.h>

// A Mac's screen has no camera housing or fold, so no region exists: the
// region and identifier classes are declared for callers to name, and the
// queries answer with nothing.

@implementation UIViewReservedRegion

- (id)copyWithZone:(NSZone *)zone {
    return self;
}

- (UIViewReservedRegionIdentifier *)identifier {
    return nil;
}

- (UIViewReservedRegionKind *)kind {
    return nil;
}

- (CGRect)frame {
    return CGRectZero;
}

- (UIEdgeInsets)margins {
    return UIEdgeInsetsZero;
}

- (BOOL)isActive {
    return NO;
}

@end

@implementation UIViewReservedRegionIdentifier

- (id)copyWithZone:(NSZone *)zone {
    return self;
}

@end

@interface UIViewReservedRegionKind ()
@property (nonatomic, copy) NSString *_compatName;
- (instancetype)_compatInitWithName:(NSString *)name __attribute__((objc_method_family(init)));
@end

@implementation UIViewReservedRegionKind

- (instancetype)_compatInitWithName:(NSString *)name {
    if ((self = [super init])) {
        __compatName = [name copy];
    }
    return self;
}

+ (instancetype)occlusionRegionKind {
    static UIViewReservedRegionKind *kind;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ kind = [[UIViewReservedRegionKind alloc] _compatInitWithName:@"occlusion"]; });
    return kind;
}

+ (instancetype)divisionRegionKind {
    static UIViewReservedRegionKind *kind;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ kind = [[UIViewReservedRegionKind alloc] _compatInitWithName:@"division"]; });
    return kind;
}

- (id)copyWithZone:(NSZone *)zone {
    return self;
}

- (NSString *)description {
    return __compatName;
}

@end

@implementation UIView (ReservedRegion)

- (NSArray<UIViewReservedRegion *> *)reservedRegionsOfKind:(UIViewReservedRegionKind *)kind {
    return @[];
}

- (NSArray<UIViewReservedRegion *> *)reservedRegionsOfKind:(UIViewReservedRegionKind *)kind options:(UIViewReservedRegionQueryOptions)options {
    return @[];
}

@end
