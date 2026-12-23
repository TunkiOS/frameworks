#import <UIKit/UIKit.h>

// The arrangement classes are new in iOS 27.1, which the reference machine (Mac Catalyst 27.0) does not run, so
// what is here follows the declarations and their documentation: a split arrangement divides the container
// between the places along one axis, and an overlay arrangement gives each place the whole container, the
// secondary in front.

typedef NS_ENUM(NSInteger, UIKitDimensionKind) {
    UIKitDimensionAutomatic,
    UIKitDimensionIntrinsic,
    UIKitDimensionFractional,
    UIKitDimensionAbsolute,
};

@interface UIArrangementViewState ()
- (instancetype)initWithZIndex:(NSInteger)zIndex splitAxis:(UIAxis)axis hidden:(BOOL)hidden;
@end

@interface UIArrangement ()
- (instancetype)initForArrangement;
@end

@interface UISplitArrangement ()
- (UISplitArrangementViewProperties *)propertiesForPlacement:(UIArrangementViewControllerViewPlacement)placement;
- (UIAxis)splitAxis;
@end

@implementation UIArrangementViewState

- (instancetype)initWithZIndex:(NSInteger)zIndex splitAxis:(UIAxis)axis hidden:(BOOL)hidden {
    self = [super init];
    if (self) {
        _zIndex = zIndex;
        _splitAxis = axis;
        _hidden = hidden;
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone { return self; }

- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:UIArrangementViewState.class]) return NO;
    UIArrangementViewState *other = object;
    return other.zIndex == _zIndex && other.splitAxis == _splitAxis && other.hidden == _hidden;
}

- (NSUInteger)hash { return (NSUInteger)_zIndex ^ (_splitAxis << 4) ^ (_hidden ? 1u << 8 : 0); }

@end

@implementation UIArrangement

- (instancetype)initForArrangement { return [super init]; }

- (id)copyWithZone:(NSZone *)zone { return self; }

@end

@interface UISplitArrangementDimension ()
@property (nonatomic, readonly) UIKitDimensionKind kind;
@property (nonatomic, readonly) CGFloat amount;
@end

@implementation UISplitArrangementDimension

- (instancetype)initWithKind:(UIKitDimensionKind)kind amount:(CGFloat)amount {
    self = [super init];
    if (self) {
        _kind = kind;
        _amount = amount;
    }
    return self;
}

+ (instancetype)automaticDimension { return [[self alloc] initWithKind:UIKitDimensionAutomatic amount:0]; }
+ (instancetype)intrinsicDimension { return [[self alloc] initWithKind:UIKitDimensionIntrinsic amount:0]; }
+ (instancetype)fractionalDimension:(CGFloat)fraction { return [[self alloc] initWithKind:UIKitDimensionFractional amount:fraction]; }
+ (instancetype)absoluteDimension:(CGFloat)absoluteValue { return [[self alloc] initWithKind:UIKitDimensionAbsolute amount:absoluteValue]; }

- (id)copyWithZone:(NSZone *)zone { return self; }

- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:UISplitArrangementDimension.class]) return NO;
    UISplitArrangementDimension *other = object;
    return other.kind == _kind && other.amount == _amount;
}

- (NSUInteger)hash { return (NSUInteger)_kind ^ (NSUInteger)(_amount * 31); }

// The length the dimension stands for in a container of the given length, or a negative number when the
// arrangement decides.
- (CGFloat)lengthIn:(CGFloat)container intrinsic:(CGFloat)intrinsic {
    switch (_kind) {
    case UIKitDimensionAbsolute: return _amount;
    case UIKitDimensionFractional: return _amount * container;
    case UIKitDimensionIntrinsic: return intrinsic >= 0 ? intrinsic : -1;
    case UIKitDimensionAutomatic: return -1;
    }
    return -1;
}

@end

@implementation UISplitArrangementDimensionRange

- (instancetype)init {
    self = [super init];
    if (self) {
        _minimum = [UISplitArrangementDimension automaticDimension];
        _preferred = [UISplitArrangementDimension automaticDimension];
        _maximum = [UISplitArrangementDimension automaticDimension];
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone {
    UISplitArrangementDimensionRange *copy = [UISplitArrangementDimensionRange new];
    copy.minimum = _minimum;
    copy.preferred = _preferred;
    copy.maximum = _maximum;
    return copy;
}

- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:UISplitArrangementDimensionRange.class]) return NO;
    UISplitArrangementDimensionRange *other = object;
    return [other.minimum isEqual:_minimum] && [other.preferred isEqual:_preferred] && [other.maximum isEqual:_maximum];
}

- (NSUInteger)hash { return _preferred.hash; }

// The length of a place within the range: the preferred length, kept between the smallest and largest.
- (CGFloat)lengthIn:(CGFloat)container intrinsic:(CGFloat)intrinsic {
    CGFloat length = [_preferred lengthIn:container intrinsic:intrinsic];
    if (length < 0) return -1;
    CGFloat least = [_minimum lengthIn:container intrinsic:intrinsic];
    CGFloat most = [_maximum lengthIn:container intrinsic:intrinsic];
    if (most >= 0) length = MIN(length, most);
    if (least >= 0) length = MAX(length, least);
    return length;
}

@end

@implementation UISplitArrangementViewProperties

- (instancetype)init {
    self = [super init];
    if (self) {
        _width = [UISplitArrangementDimensionRange new];
        _height = [UISplitArrangementDimensionRange new];
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone {
    UISplitArrangementViewProperties *copy = [UISplitArrangementViewProperties new];
    copy.width = _width;
    copy.height = _height;
    copy.layoutPriority = _layoutPriority;
    return copy;
}

- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:UISplitArrangementViewProperties.class]) return NO;
    UISplitArrangementViewProperties *other = object;
    return [other.width isEqual:_width] && [other.height isEqual:_height] && other.layoutPriority == _layoutPriority;
}

- (NSUInteger)hash { return _width.hash ^ _height.hash; }

@end

@implementation UISplitArrangement {
    NSMutableDictionary<NSNumber *, UISplitArrangementViewProperties *> *_properties;
}

+ (instancetype)splitArrangement {
    UISplitArrangement *arrangement = [[self alloc] initForArrangement];
    arrangement->_axes = UIAxisHorizontal;
    arrangement->_properties = [NSMutableDictionary dictionary];
    return arrangement;
}

- (UISplitArrangementViewProperties *)defaultViewProperties { return [UISplitArrangementViewProperties new]; }

- (void)setViewProperties:(UISplitArrangementViewProperties *)viewProperties forPlacement:(UIArrangementViewControllerViewPlacement)placement {
    _properties[@(placement)] = [viewProperties copy];
}

- (UISplitArrangementViewProperties *)propertiesForPlacement:(UIArrangementViewControllerViewPlacement)placement {
    return _properties[@(placement)] ?: self.defaultViewProperties;
}

// The axis the places are divided along: horizontal when it is allowed.
- (UIAxis)splitAxis { return (_axes & UIAxisHorizontal) || !(_axes & UIAxisVertical) ? UIAxisHorizontal : UIAxisVertical; }

- (id)copyWithZone:(NSZone *)zone {
    UISplitArrangement *copy = [UISplitArrangement splitArrangement];
    copy.axes = _axes;
    [copy->_properties setDictionary:_properties];
    return copy;
}

@end

@implementation UIOverlayArrangementViewProperties

- (instancetype)init {
    self = [super init];
    if (self) _edge = NSDirectionalRectEdgeLeading;
    return self;
}

- (id)copyWithZone:(NSZone *)zone {
    UIOverlayArrangementViewProperties *copy = [UIOverlayArrangementViewProperties new];
    copy.edge = _edge;
    return copy;
}

- (BOOL)isEqual:(id)object {
    return [object isKindOfClass:UIOverlayArrangementViewProperties.class] && ((UIOverlayArrangementViewProperties *)object).edge == _edge;
}

- (NSUInteger)hash { return _edge; }

@end

@implementation UIOverlayArrangement {
    NSMutableDictionary<NSNumber *, UIOverlayArrangementViewProperties *> *_properties;
}

+ (instancetype)overlayArrangement {
    UIOverlayArrangement *arrangement = [[self alloc] initForArrangement];
    arrangement->_axes = UIAxisHorizontal;
    arrangement->_properties = [NSMutableDictionary dictionary];
    return arrangement;
}

- (UIOverlayArrangementViewProperties *)defaultViewProperties { return [UIOverlayArrangementViewProperties new]; }

- (void)setViewProperties:(UIOverlayArrangementViewProperties *)viewProperties forPlacement:(UIArrangementViewControllerViewPlacement)placement {
    _properties[@(placement)] = [viewProperties copy];
}

- (id)copyWithZone:(NSZone *)zone {
    UIOverlayArrangement *copy = [UIOverlayArrangement overlayArrangement];
    copy.axes = _axes;
    [copy->_properties setDictionary:_properties];
    return copy;
}

@end

@implementation UIArrangementViewController {
    UIArrangement *_arrangement;
    UIViewController *_primary;
    UIViewController *_secondary;
}

- (instancetype)init { return [self initWithNibName:nil bundle:nil]; }

// Every way of making the controller starts with a split arrangement.
- (instancetype)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil {
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) _arrangement = [UISplitArrangement splitArrangement];
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super initWithCoder:coder];
    if (self) _arrangement = [UISplitArrangement splitArrangement];
    return self;
}

- (void)updateArrangement:(UIArrangement *)arrangement { [self updateArrangement:arrangement animated:NO]; }

- (void)updateArrangement:(UIArrangement *)arrangement animated:(BOOL)animated {
    _arrangement = [arrangement copy];
    [self.viewIfLoaded setNeedsLayout];
    [self.viewIfLoaded layoutIfNeeded];
}

- (UIViewController *)viewControllerForPlacement:(UIArrangementViewControllerViewPlacement)placement {
    switch (placement) {
    case UIArrangementViewControllerViewPlacementPrimary: return _primary;
    case UIArrangementViewControllerViewPlacementSecondary: return _secondary;
    default: return nil;
    }
}

- (UIArrangementViewControllerViewPlacement)placementForViewController:(UIViewController *)viewController {
    if (viewController && viewController == _primary) return UIArrangementViewControllerViewPlacementPrimary;
    if (viewController && viewController == _secondary) return UIArrangementViewControllerViewPlacementSecondary;
    return UIArrangementViewControllerViewPlacementNone;
}

- (void)setViewController:(UIViewController *)viewController forPlacement:(UIArrangementViewControllerViewPlacement)placement {
    [self setViewController:viewController forPlacement:placement animated:NO];
}

- (void)setViewController:(UIViewController *)viewController forPlacement:(UIArrangementViewControllerViewPlacement)placement animated:(BOOL)animated {
    if (placement == UIArrangementViewControllerViewPlacementNone) return;
    UIViewController *old = [self viewControllerForPlacement:placement];
    if (old == viewController) return;
    if (old) {
        [old willMoveToParentViewController:nil];
        [old.viewIfLoaded removeFromSuperview];
        [old removeFromParentViewController];
    }
    // A controller moved from the other place leaves it empty.
    if (viewController && viewController == [self viewControllerForPlacement:(UIArrangementViewControllerViewPlacement)(3 - placement)]) {
        if (placement == UIArrangementViewControllerViewPlacementPrimary) _secondary = nil; else _primary = nil;
    }
    if (placement == UIArrangementViewControllerViewPlacementPrimary) _primary = viewController; else _secondary = viewController;
    if (viewController && viewController.parentViewController != self) {
        [self addChildViewController:viewController];
        if (self.isViewLoaded) [self.view addSubview:viewController.view];
        [viewController didMoveToParentViewController:self];
    }
    [self.viewIfLoaded setNeedsLayout];
}

- (UIArrangementViewState *)stateForPlacement:(UIArrangementViewControllerViewPlacement)placement {
    if (placement == UIArrangementViewControllerViewPlacementNone) return nil;
    BOOL hidden = [self viewControllerForPlacement:placement] == nil;
    if ([_arrangement isKindOfClass:UIOverlayArrangement.class]) {
        NSInteger zIndex = placement == UIArrangementViewControllerViewPlacementSecondary ? 1 : 0;
        return [[UIArrangementViewState alloc] initWithZIndex:zIndex splitAxis:UIAxisNeither hidden:hidden];
    }
    return [[UIArrangementViewState alloc] initWithZIndex:0 splitAxis:[(UISplitArrangement *)_arrangement splitAxis] hidden:hidden];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    for (UIViewController *child in @[_primary ?: (id)NSNull.null, _secondary ?: (id)NSNull.null]) {
        if ([child isKindOfClass:UIViewController.class]) [self.view addSubview:child.view];
    }
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGRect bounds = self.view.bounds;
    if ([_arrangement isKindOfClass:UIOverlayArrangement.class] || !(_primary && _secondary)) {
        _primary.viewIfLoaded.frame = bounds;
        _secondary.viewIfLoaded.frame = bounds;
        if (_secondary.isViewLoaded) [self.view bringSubviewToFront:_secondary.view];
        return;
    }
    UISplitArrangement *split = (UISplitArrangement *)_arrangement;
    BOOL across = split.splitAxis == UIAxisHorizontal;
    CGFloat total = across ? bounds.size.width : bounds.size.height;
    CGFloat lengths[2];
    UIViewController *places[2] = {_primary, _secondary};
    CGFloat fixed = 0;
    NSInteger open = 0;
    for (int i = 0; i < 2; i++) {
        UISplitArrangementViewProperties *properties = [split propertiesForPlacement:(UIArrangementViewControllerViewPlacement)(i + 1)];
        CGSize intrinsic = places[i].preferredContentSize;
        CGFloat own = across ? intrinsic.width : intrinsic.height;
        lengths[i] = [(across ? properties.width : properties.height) lengthIn:total intrinsic:own > 0 ? own : -1];
        if (lengths[i] >= 0) fixed += lengths[i]; else open++;
    }
    CGFloat share = open ? MAX(0, total - fixed) / open : 0;
    CGFloat offset = 0;
    for (int i = 0; i < 2; i++) {
        CGFloat length = lengths[i] >= 0 ? lengths[i] : share;
        CGRect frame = across ? CGRectMake(bounds.origin.x + offset, bounds.origin.y, length, bounds.size.height)
                              : CGRectMake(bounds.origin.x, bounds.origin.y + offset, bounds.size.width, length);
        places[i].viewIfLoaded.frame = frame;
        offset += length;
    }
}

@end

@implementation UIViewController (UIArrangementViewController)

- (UIArrangementViewController *)arrangementViewController {
    for (UIViewController *each = self.parentViewController; each; each = each.parentViewController) {
        if ([each isKindOfClass:UIArrangementViewController.class]) return (UIArrangementViewController *)each;
    }
    return nil;
}

@end
