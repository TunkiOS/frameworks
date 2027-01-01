#import <CoreAutoLayout/CoreAutoLayout.h>

// An anchor is an item (a view or a layout guide, not retained) and an attribute number, in the numbering
// of NSLayoutConstraint.h. The distance between two anchors is a dimension that keeps the two, under the
// attribute number NSIntegerMin. The class is generic, which an implementation in Swift cannot declare.

NS_ASSUME_NONNULL_BEGIN

/// The attribute number of the distance between two anchors.
static const NSInteger CALDistance = NSIntegerMin;

@interface NSLayoutConstraint (CoreAutoLayoutAnchors)
- (void)_compatSetFirstAnchor:(NSLayoutAnchor *)first secondAnchor:(nullable NSLayoutAnchor *)second;
- (void)_compatUseSystemSpacing:(CGFloat)count;
@end

/// What an anchor asks of AppKit's and UIKit's views and guides.
@interface NSObject (CoreAutoLayoutAnchorItems)
- (nullable id)superview;
- (nullable id)owningView;
- (NSArray<NSLayoutConstraint *> *)constraints;
@end

@implementation NSLayoutAnchor {
    __weak id _item;
    NSArray *_Nullable _pair;
    NSInteger _attribute;
    NSString *_Nullable _name;
}

+ (instancetype)_compatAnchorWithItem:(id)item attribute:(NSInteger)attribute {
    NSLayoutAnchor *anchor = [[self alloc] init];
    anchor->_attribute = attribute;
    if (attribute == CALDistance) {
        anchor->_pair = item;
    } else if (item != [NSNull null]) {
        anchor->_item = item;
    }
    return anchor;
}

// QUIRK: an anchor can be made for an item under a name of the caller's, which no header declares.
// Observed on macOS 27.0.1, pinned by AppKit's PrivateMemberTests.
+ (nullable instancetype)anchorNamed:(nullable NSString *)name inItem:(nullable id)item { return [self anchorNamed:name inItem:item symbolicAttribute:0]; }
+ (nullable instancetype)anchorNamed:(nullable NSString *)name inItem:(nullable id)item symbolicAttribute:(NSInteger)attribute {
    if (!name || !item) return nil;
    NSLayoutAnchor *anchor = [self _compatAnchorWithItem:(id)item attribute:attribute];
    anchor->_name = [name copy];
    return anchor;
}

/// Nothing of an anchor is archived.
- (nullable instancetype)initWithCoder:(NSCoder *)coder { return [super init]; }
- (void)encodeWithCoder:(NSCoder *)coder {}
// QUIRK: an anchor's copy is the anchor; observed on macOS 27.0 and Mac Catalyst 27.0, pinned by AnchorTests.
- (id)copyWithZone:(nullable NSZone *)zone { return self; }

// QUIRK: two anchors of one item's attribute are equal, and two distances between the same anchors are
// not; observed on macOS 27.0 and Mac Catalyst 27.0, pinned by AnchorTests.
- (BOOL)isEqual:(nullable id)object {
    if (object == self) return YES;
    if (_attribute == CALDistance || ![object isKindOfClass:[NSLayoutAnchor class]]) return NO;
    NSLayoutAnchor *other = object;
    id item = _item;
    return item != nil && other->_attribute == _attribute && other->_item == item;
}
- (NSUInteger)hash { return _attribute == CALDistance ? (NSUInteger)self >> 4 : ((NSUInteger)(__bridge void *)_item >> 4) ^ (NSUInteger)_attribute; }

- (NSInteger)_compatAttribute { return _attribute; }
- (nullable id)_compatItem { return _pair ?: _item; }
// QUIRK: a distance has no item and no name; observed on macOS 27.0, pinned by AnchorTests.
- (nullable id)item { return _item; }
// QUIRK: an anchor is named after its attribute; observed on macOS 27.0 for the twelve attributes a view
// has there, pinned by AnchorTests.
- (NSString *)name {
    if (_name) return (NSString *)_name;
    NSArray<NSString *> *names = @[@"", @"left", @"right", @"top", @"bottom", @"leading", @"trailing", @"width", @"height", @"centerX", @"centerY",
                                   @"lastBaseline", @"firstBaseline"];
    return _attribute >= 1 && _attribute < (NSInteger)names.count ? names[_attribute] : @"";
}
- (BOOL)hasAmbiguousLayout { return NO; }

- (NSArray<NSLayoutConstraint *> *)constraintsAffectingLayout {
    id owner = _item;
    id view = [owner respondsToSelector:@selector(superview)] ? owner : [owner respondsToSelector:@selector(owningView)] ? [owner owningView] : nil;
    NSMutableArray *found = [NSMutableArray array];
    for (id holder = view; holder; holder = [holder superview]) {
        if (![holder respondsToSelector:@selector(constraints)]) break;
        for (NSLayoutConstraint *constraint in [holder constraints]) {
            BOOL first = constraint._compatFirstItem == owner && constraint._compatFirstAttribute == _attribute;
            BOOL second = constraint._compatSecondItem == owner && constraint._compatSecondAttribute == _attribute;
            if (first || second) [found addObject:constraint];
        }
    }
    return found;
}

- (NSString *)description {
    id item = _item;
    if (_attribute == CALDistance) return [NSString stringWithFormat:@"<%@:%p distance %@>", [self class], self, _pair];
    return [NSString stringWithFormat:@"<%@:%p \"%@:%p.%@\">", [self class], self, [item class], item, self.name];
}

/// A constraint from this anchor to another, or to a constant when `other` is nil.
- (NSLayoutConstraint *)constraintWithRelation:(NSInteger)relation anchor:(nullable NSLayoutAnchor *)other multiplier:(CGFloat)multiplier constant:(CGFloat)constant {
    NSLayoutConstraint *made = [[NSLayoutConstraint alloc] initWithFirstItem:self._compatItem attribute:_attribute relation:relation
                                                                  secondItem:other._compatItem attribute:other ? other->_attribute : 0
                                                                  multiplier:multiplier constant:constant];
    [made _compatSetFirstAnchor:self secondAnchor:other];
    return made;
}
/// A constraint between this anchor and another, a number of the system's spaces after it.
- (NSLayoutConstraint *)constraintWithRelation:(NSInteger)relation anchor:(NSLayoutAnchor *)other spaces:(CGFloat)count {
    NSLayoutConstraint *made = [self constraintWithRelation:relation anchor:other multiplier:1 constant:0];
    [made _compatUseSystemSpacing:count];
    return made;
}

- (NSLayoutConstraint *)constraintEqualToAnchor:(NSLayoutAnchor *)anchor { return [self constraintWithRelation:0 anchor:anchor multiplier:1 constant:0]; }
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToAnchor:(NSLayoutAnchor *)anchor { return [self constraintWithRelation:1 anchor:anchor multiplier:1 constant:0]; }
- (NSLayoutConstraint *)constraintLessThanOrEqualToAnchor:(NSLayoutAnchor *)anchor { return [self constraintWithRelation:-1 anchor:anchor multiplier:1 constant:0]; }
- (NSLayoutConstraint *)constraintEqualToAnchor:(NSLayoutAnchor *)anchor constant:(CGFloat)c { return [self constraintWithRelation:0 anchor:anchor multiplier:1 constant:c]; }
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToAnchor:(NSLayoutAnchor *)anchor constant:(CGFloat)c { return [self constraintWithRelation:1 anchor:anchor multiplier:1 constant:c]; }
- (NSLayoutConstraint *)constraintLessThanOrEqualToAnchor:(NSLayoutAnchor *)anchor constant:(CGFloat)c { return [self constraintWithRelation:-1 anchor:anchor multiplier:1 constant:c]; }
@end

// QUIRK: the standard space is 8 points, times the multiplier, as the constraint's constant; its
// multiplier stays 1. Observed on macOS 27.0 and Mac Catalyst 27.0 between two plain views, pinned by
// AnchorTests.
@implementation NSLayoutXAxisAnchor
- (NSLayoutDimension *)anchorWithOffsetToAnchor:(NSLayoutXAxisAnchor *)otherAnchor {
    return [NSLayoutDimension _compatAnchorWithItem:@[self, otherAnchor] attribute:CALDistance];
}
- (NSLayoutConstraint *)constraintEqualToSystemSpacingAfterAnchor:(NSLayoutXAxisAnchor *)anchor multiplier:(CGFloat)multiplier {
    return [self constraintWithRelation:0 anchor:anchor spaces:multiplier];
}
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToSystemSpacingAfterAnchor:(NSLayoutXAxisAnchor *)anchor multiplier:(CGFloat)multiplier {
    return [self constraintWithRelation:1 anchor:anchor spaces:multiplier];
}
- (NSLayoutConstraint *)constraintLessThanOrEqualToSystemSpacingAfterAnchor:(NSLayoutXAxisAnchor *)anchor multiplier:(CGFloat)multiplier {
    return [self constraintWithRelation:-1 anchor:anchor spaces:multiplier];
}
@end

@implementation NSLayoutYAxisAnchor
- (NSLayoutDimension *)anchorWithOffsetToAnchor:(NSLayoutYAxisAnchor *)otherAnchor {
    return [NSLayoutDimension _compatAnchorWithItem:@[self, otherAnchor] attribute:CALDistance];
}
- (NSLayoutConstraint *)constraintEqualToSystemSpacingBelowAnchor:(NSLayoutYAxisAnchor *)anchor multiplier:(CGFloat)multiplier {
    return [self constraintWithRelation:0 anchor:anchor spaces:multiplier];
}
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToSystemSpacingBelowAnchor:(NSLayoutYAxisAnchor *)anchor multiplier:(CGFloat)multiplier {
    return [self constraintWithRelation:1 anchor:anchor spaces:multiplier];
}
- (NSLayoutConstraint *)constraintLessThanOrEqualToSystemSpacingBelowAnchor:(NSLayoutYAxisAnchor *)anchor multiplier:(CGFloat)multiplier {
    return [self constraintWithRelation:-1 anchor:anchor spaces:multiplier];
}
@end

@implementation NSLayoutDimension
// QUIRK: the difference of two dimensions is a dimension too, which no header declares. Observed on macOS
// 27.0.1, pinned by AppKit's PrivateMemberTests. It is kept as a distance is: the second of the two less the
// first.
- (nullable NSLayoutDimension *)anchorBySubtractingDimension:(nullable NSLayoutDimension *)other {
    return other ? [NSLayoutDimension _compatAnchorWithItem:@[other, self] attribute:CALDistance] : nil;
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

NS_ASSUME_NONNULL_END
