#import "CoreAutoLayoutTests.h"
#import <CoreAutoLayout/CoreAutoLayout.h>

NSString *CALTestCaughtExceptionName(void (NS_NOESCAPE ^body)(void)) {
    @try {
        body();
    } @catch (NSException *exception) {
        return exception.name;
    }
    return nil;
}

void CALTestMakeConstraintWithoutFirstItem(void) {
    id none = nil;
    (void)[NSLayoutConstraint constraintWithItem:none attribute:7 relatedBy:0 toItem:nil attribute:0 multiplier:1 constant:5];
}

@implementation CALTestView {
    NSMutableArray<NSLayoutConstraint *> *_held;
    NSMutableDictionary<NSNumber *, NSLayoutAnchor *> *_anchors;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _held = [NSMutableArray array];
        _anchors = [NSMutableDictionary dictionary];
    }
    return self;
}

- (void)addSubview:(CALTestView *)view { view->_superview = self; }
- (NSArray<NSLayoutConstraint *> *)constraints { return [_held copy]; }

// A view records itself in the constraints it takes, as AppKit's and UIKit's do.
- (void)addConstraint:(NSLayoutConstraint *)constraint {
    if ([_held indexOfObjectIdenticalTo:constraint] == NSNotFound) [_held addObject:constraint];
    [constraint _compatSetInstalledView:self];
}
- (void)removeConstraint:(NSLayoutConstraint *)constraint {
    [_held removeObjectIdenticalTo:constraint];
    if (constraint._compatInstalledView == self) [constraint _compatSetInstalledView:nil];
}

- (id)anchorOfClass:(Class)kind attribute:(NSInteger)attribute {
    if (!_anchors[@(attribute)]) _anchors[@(attribute)] = [kind _compatAnchorWithItem:self attribute:attribute];
    return _anchors[@(attribute)];
}
- (NSLayoutXAxisAnchor *)leftAnchor { return [self anchorOfClass:[NSLayoutXAxisAnchor class] attribute:1]; }
- (NSLayoutXAxisAnchor *)rightAnchor { return [self anchorOfClass:[NSLayoutXAxisAnchor class] attribute:2]; }
- (NSLayoutYAxisAnchor *)topAnchor { return [self anchorOfClass:[NSLayoutYAxisAnchor class] attribute:3]; }
- (NSLayoutYAxisAnchor *)bottomAnchor { return [self anchorOfClass:[NSLayoutYAxisAnchor class] attribute:4]; }
- (NSLayoutXAxisAnchor *)leadingAnchor { return [self anchorOfClass:[NSLayoutXAxisAnchor class] attribute:5]; }
- (NSLayoutXAxisAnchor *)trailingAnchor { return [self anchorOfClass:[NSLayoutXAxisAnchor class] attribute:6]; }
- (NSLayoutDimension *)widthAnchor { return [self anchorOfClass:[NSLayoutDimension class] attribute:7]; }
- (NSLayoutDimension *)heightAnchor { return [self anchorOfClass:[NSLayoutDimension class] attribute:8]; }
- (NSLayoutXAxisAnchor *)centerXAnchor { return [self anchorOfClass:[NSLayoutXAxisAnchor class] attribute:9]; }
- (NSLayoutYAxisAnchor *)centerYAnchor { return [self anchorOfClass:[NSLayoutYAxisAnchor class] attribute:10]; }
- (NSLayoutYAxisAnchor *)lastBaselineAnchor { return [self anchorOfClass:[NSLayoutYAxisAnchor class] attribute:11]; }
- (NSLayoutYAxisAnchor *)firstBaselineAnchor { return [self anchorOfClass:[NSLayoutYAxisAnchor class] attribute:12]; }
@end
