#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// The anchors are written in Objective-C because the class is generic, which
// an implementation in Swift cannot declare. An anchor is an item and an
// attribute number; a difference of two anchors keeps the pair as its item.

/// The attribute number of the difference of two dimensions.
static const NSInteger AnchorDifference = NSIntegerMin;
/// The standard spacing between sibling views, in points.
static const CGFloat AnchorSystemSpacing = 8;

@implementation NSLayoutAnchor {
    __weak id _item;
    NSArray *_pair;
    NSInteger _attributeNumber;
    NSString *_name;
}

- (instancetype)initWithItem:(id)item attribute:(NSInteger)attribute {
    self = [super init];
    if (self) {
        _attributeNumber = attribute;
        if (attribute == AnchorDifference) { _pair = item; } else { _item = item; }
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder { return [super init]; }
- (void)encodeWithCoder:(NSCoder *)coder {}
- (id)copyWithZone:(NSZone *)zone { return self; }

- (NSInteger)attributeNumber { return _attributeNumber; }
- (id)item { return _pair ?: _item; }
- (NSString *)name { return _name ?: @""; }

// QUIRK: an anchor can be made for an item under a name of the caller's, which
// no header declares. Observed on macOS 27.0.1, pinned by PrivateMemberTests.
+ (instancetype)anchorNamed:(NSString *)name inItem:(id)item { return [self anchorNamed:name inItem:item symbolicAttribute:0]; }
+ (instancetype)anchorNamed:(NSString *)name inItem:(id)item symbolicAttribute:(NSInteger)attribute {
    if (!name || !item) return nil;
    NSLayoutAnchor *anchor = [[self alloc] initWithItem:item attribute:attribute];
    anchor->_name = [name copy];
    return anchor;
}
- (BOOL)hasAmbiguousLayout { return NO; }

- (NSArray<NSLayoutConstraint *> *)constraintsAffectingLayout {
    id owner = _item;
    NSView *view = [owner isKindOfClass:[NSView class]] ? owner : [owner isKindOfClass:[NSLayoutGuide class]] ? [(NSLayoutGuide *)owner owningView] : nil;
    NSMutableArray *found = [NSMutableArray array];
    for (NSView *holder = view; holder; holder = holder.superview) {
        for (NSLayoutConstraint *constraint in holder.constraints) {
            if (constraint.firstItem == owner || constraint.secondItem == owner) [found addObject:constraint];
        }
    }
    return found;
}

- (NSLayoutConstraint *)constraintWithRelation:(NSInteger)relation anchor:(NSLayoutAnchor *)other multiplier:(CGFloat)multiplier constant:(CGFloat)constant {
    return [[NSLayoutConstraint alloc] initWithFirstItem:self.item attribute:_attributeNumber relation:relation
                                              secondItem:other.item attribute:other ? other.attributeNumber : 0
                                              multiplier:multiplier constant:constant];
}

- (NSLayoutConstraint *)constraintEqualToAnchor:(NSLayoutAnchor *)anchor { return [self constraintWithRelation:0 anchor:anchor multiplier:1 constant:0]; }
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToAnchor:(NSLayoutAnchor *)anchor { return [self constraintWithRelation:1 anchor:anchor multiplier:1 constant:0]; }
- (NSLayoutConstraint *)constraintLessThanOrEqualToAnchor:(NSLayoutAnchor *)anchor { return [self constraintWithRelation:-1 anchor:anchor multiplier:1 constant:0]; }
- (NSLayoutConstraint *)constraintEqualToAnchor:(NSLayoutAnchor *)anchor constant:(CGFloat)c { return [self constraintWithRelation:0 anchor:anchor multiplier:1 constant:c]; }
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToAnchor:(NSLayoutAnchor *)anchor constant:(CGFloat)c { return [self constraintWithRelation:1 anchor:anchor multiplier:1 constant:c]; }
- (NSLayoutConstraint *)constraintLessThanOrEqualToAnchor:(NSLayoutAnchor *)anchor constant:(CGFloat)c { return [self constraintWithRelation:-1 anchor:anchor multiplier:1 constant:c]; }
@end

@implementation NSLayoutXAxisAnchor
- (NSLayoutDimension *)anchorWithOffsetToAnchor:(NSLayoutXAxisAnchor *)otherAnchor {
    return [[NSLayoutDimension alloc] initWithItem:@[otherAnchor, self] attribute:AnchorDifference];
}
- (NSLayoutConstraint *)constraintEqualToSystemSpacingAfterAnchor:(NSLayoutXAxisAnchor *)anchor multiplier:(CGFloat)multiplier {
    return [self constraintWithRelation:0 anchor:anchor multiplier:1 constant:AnchorSystemSpacing * multiplier];
}
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToSystemSpacingAfterAnchor:(NSLayoutXAxisAnchor *)anchor multiplier:(CGFloat)multiplier {
    return [self constraintWithRelation:1 anchor:anchor multiplier:1 constant:AnchorSystemSpacing * multiplier];
}
- (NSLayoutConstraint *)constraintLessThanOrEqualToSystemSpacingAfterAnchor:(NSLayoutXAxisAnchor *)anchor multiplier:(CGFloat)multiplier {
    return [self constraintWithRelation:-1 anchor:anchor multiplier:1 constant:AnchorSystemSpacing * multiplier];
}
@end

@implementation NSLayoutYAxisAnchor
- (NSLayoutDimension *)anchorWithOffsetToAnchor:(NSLayoutYAxisAnchor *)otherAnchor {
    return [[NSLayoutDimension alloc] initWithItem:@[otherAnchor, self] attribute:AnchorDifference];
}
- (NSLayoutConstraint *)constraintEqualToSystemSpacingBelowAnchor:(NSLayoutYAxisAnchor *)anchor multiplier:(CGFloat)multiplier {
    return [self constraintWithRelation:0 anchor:anchor multiplier:1 constant:AnchorSystemSpacing * multiplier];
}
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToSystemSpacingBelowAnchor:(NSLayoutYAxisAnchor *)anchor multiplier:(CGFloat)multiplier {
    return [self constraintWithRelation:1 anchor:anchor multiplier:1 constant:AnchorSystemSpacing * multiplier];
}
- (NSLayoutConstraint *)constraintLessThanOrEqualToSystemSpacingBelowAnchor:(NSLayoutYAxisAnchor *)anchor multiplier:(CGFloat)multiplier {
    return [self constraintWithRelation:-1 anchor:anchor multiplier:1 constant:AnchorSystemSpacing * multiplier];
}
@end

@implementation NSLayoutDimension
// QUIRK: the difference of two dimensions is a dimension too, which no header
// declares. Observed on macOS 27.0.1, pinned by PrivateMemberTests.
- (NSLayoutDimension *)anchorBySubtractingDimension:(NSLayoutDimension *)other {
    return other ? [[NSLayoutDimension alloc] initWithItem:@[self, other] attribute:AnchorDifference] : nil;
}
- (NSLayoutConstraint *)constraintEqualToConstant:(CGFloat)c { return [self constraintWithRelation:0 anchor:nil multiplier:1 constant:c]; }
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToConstant:(CGFloat)c { return [self constraintWithRelation:1 anchor:nil multiplier:1 constant:c]; }
- (NSLayoutConstraint *)constraintLessThanOrEqualToConstant:(CGFloat)c { return [self constraintWithRelation:-1 anchor:nil multiplier:1 constant:c]; }
- (NSLayoutConstraint *)constraintEqualToAnchor:(NSLayoutDimension *)anchor multiplier:(CGFloat)m { return [self constraintWithRelation:0 anchor:anchor multiplier:m constant:0]; }
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToAnchor:(NSLayoutDimension *)anchor multiplier:(CGFloat)m { return [self constraintWithRelation:1 anchor:anchor multiplier:m constant:0]; }
- (NSLayoutConstraint *)constraintLessThanOrEqualToAnchor:(NSLayoutDimension *)anchor multiplier:(CGFloat)m { return [self constraintWithRelation:-1 anchor:anchor multiplier:m constant:0]; }
- (NSLayoutConstraint *)constraintEqualToAnchor:(NSLayoutDimension *)anchor multiplier:(CGFloat)m constant:(CGFloat)c { return [self constraintWithRelation:0 anchor:anchor multiplier:m constant:c]; }
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToAnchor:(NSLayoutDimension *)anchor multiplier:(CGFloat)m constant:(CGFloat)c { return [self constraintWithRelation:1 anchor:anchor multiplier:m constant:c]; }
- (NSLayoutConstraint *)constraintLessThanOrEqualToAnchor:(NSLayoutDimension *)anchor multiplier:(CGFloat)m constant:(CGFloat)c { return [self constraintWithRelation:-1 anchor:anchor multiplier:m constant:c]; }
@end

@implementation NSLayoutConstraint (NSLayoutConstraintFactory)
+ (instancetype)constraintWithItem:(id)view1 attribute:(NSLayoutAttribute)attr1 relatedBy:(NSLayoutRelation)relation toItem:(id)view2 attribute:(NSLayoutAttribute)attr2 multiplier:(CGFloat)multiplier constant:(CGFloat)c {
    return [[self alloc] initWithFirstItem:view1 attribute:attr1 relation:relation secondItem:view2 attribute:attr2 multiplier:multiplier constant:c];
}
@end
#endif
