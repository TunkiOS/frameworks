#import <UIKit/UIKit.h>

// The anchors are written in Objective-C because the class is generic, which
// an implementation in Swift cannot declare. An anchor is an item (a view or a
// layout guide) and an attribute number in NSLayoutAttribute's numbering; the
// distance between two anchors keeps the pair as its item.

/// The attribute number of the distance between two anchors.
static const NSInteger AnchorDifference = NSIntegerMin;
/// The standard spacing between sibling views, in points.
static const CGFloat AnchorSystemSpacing = 8;

@implementation NSLayoutAnchor {
    __weak id _item;
    NSArray *_pair;
    NSInteger _attribute;
}

+ (instancetype)_compatAnchorWithItem:(id)item attribute:(NSInteger)attribute {
    NSLayoutAnchor *anchor = [[self alloc] init];
    anchor->_attribute = attribute;
    if (attribute == AnchorDifference) { anchor->_pair = item; } else { anchor->_item = item; }
    return anchor;
}

- (instancetype)initWithCoder:(NSCoder *)coder { return [super init]; }
- (void)encodeWithCoder:(NSCoder *)coder {}
- (id)copyWithZone:(NSZone *)zone { return self; }

- (NSInteger)_compatAttribute { return _attribute; }
- (id)item { return _pair ?: _item; }
- (id)_compatItem { return _pair ?: _item; }
- (NSString *)name { return @""; }
- (BOOL)hasAmbiguousLayout { return NO; }

- (NSArray<NSLayoutConstraint *> *)constraintsAffectingLayout {
    id owner = _item;
    UIView *view = [owner isKindOfClass:[UIView class]] ? owner : [owner isKindOfClass:[UILayoutGuide class]] ? [(UILayoutGuide *)owner owningView] : nil;
    NSMutableArray *found = [NSMutableArray array];
    for (UIView *holder = view; holder; holder = holder.superview) {
        for (NSLayoutConstraint *constraint in holder.constraints) {
            BOOL first = constraint.firstItem == owner && constraint.firstAnchor._compatAttribute == _attribute;
            BOOL second = constraint.secondItem == owner && constraint.secondAnchor._compatAttribute == _attribute;
            if (first || second) [found addObject:constraint];
        }
    }
    return found;
}

/// A constraint from this anchor to another, or to a constant when `other` is nil.
- (NSLayoutConstraint *)constraintWithRelation:(NSInteger)relation anchor:(NSLayoutAnchor *)other multiplier:(CGFloat)multiplier constant:(CGFloat)constant {
    return [[NSLayoutConstraint alloc] initWithFirstItem:self._compatItem attribute:_attribute relation:relation
                                              secondItem:other._compatItem attribute:other ? other->_attribute : 0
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
    return [NSLayoutDimension _compatAnchorWithItem:@[self, otherAnchor] attribute:AnchorDifference];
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
    return [NSLayoutDimension _compatAnchorWithItem:@[self, otherAnchor] attribute:AnchorDifference];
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

@implementation NSLayoutConstraint (UIKitConstraintFactory)
+ (instancetype)constraintWithItem:(id)view1 attribute:(NSLayoutAttribute)attr1 relatedBy:(NSLayoutRelation)relation toItem:(id)view2 attribute:(NSLayoutAttribute)attr2 multiplier:(CGFloat)multiplier constant:(CGFloat)c {
    return [[self alloc] initWithFirstItem:view1 attribute:attr1 relation:relation secondItem:view2 attribute:attr2 multiplier:multiplier constant:c];
}
@end

@implementation UIViewController (UIKitContentContainer)
- (void)preferredContentSizeDidChangeForChildContentContainer:(id<UIContentContainer>)container {}
- (void)systemLayoutFittingSizeDidChangeForChildContentContainer:(id<UIContentContainer>)container {}
- (CGSize)sizeForChildContentContainer:(id<UIContentContainer>)container withParentContainerSize:(CGSize)parentSize { return parentSize; }
@end
