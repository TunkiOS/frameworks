#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <CoreAutoLayout/NSLayoutConstraint.h>

@class NSLayoutDimension, NSLayoutXAxisAnchor, NSLayoutYAxisAnchor;

NS_ASSUME_NONNULL_BEGIN

/// One attribute of one item, from which constraints are made.
@interface NSLayoutAnchor<AnchorType> : NSObject <NSCoding, NSCopying>

/// A constraint that this anchor equals another.
- (NSLayoutConstraint *)constraintEqualToAnchor:(NSLayoutAnchor<AnchorType> *)anchor NS_SWIFT_NAME(constraint(equalTo:));
/// A constraint that this anchor is at least another.
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToAnchor:(NSLayoutAnchor<AnchorType> *)anchor NS_SWIFT_NAME(constraint(greaterThanOrEqualTo:));
/// A constraint that this anchor is at most another.
- (NSLayoutConstraint *)constraintLessThanOrEqualToAnchor:(NSLayoutAnchor<AnchorType> *)anchor NS_SWIFT_NAME(constraint(lessThanOrEqualTo:));
/// A constraint that this anchor equals another plus a constant.
- (NSLayoutConstraint *)constraintEqualToAnchor:(NSLayoutAnchor<AnchorType> *)anchor constant:(CGFloat)c NS_SWIFT_NAME(constraint(equalTo:constant:));
/// A constraint that this anchor is at least another plus a constant.
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToAnchor:(NSLayoutAnchor<AnchorType> *)anchor constant:(CGFloat)c NS_SWIFT_NAME(constraint(greaterThanOrEqualTo:constant:));
/// A constraint that this anchor is at most another plus a constant.
- (NSLayoutConstraint *)constraintLessThanOrEqualToAnchor:(NSLayoutAnchor<AnchorType> *)anchor constant:(CGFloat)c NS_SWIFT_NAME(constraint(lessThanOrEqualTo:constant:));

/// The attribute's name, as "leading" or "width"; empty for a distance and for UIKit's margins.
@property (readonly, copy) NSString *name;
/// The item the anchor is of; nil for a distance.
@property (readonly, nullable, weak) id item;
/// Whether the layout leaves the anchor's place open; never, here.
@property (readonly) BOOL hasAmbiguousLayout;
/// The constraints, on the item's view and those above it, that name the anchor.
@property (readonly) NSArray<NSLayoutConstraint *> *constraintsAffectingLayout;

/// An anchor of an item's attribute, by which AppKit and UIKit make their views' and guides' anchors. With
/// `NSIntegerMin` as the attribute the item is an array of the two anchors a distance lies between.
+ (instancetype)_compatAnchorWithItem:(id)item attribute:(NSInteger)attribute;
/// The attribute as the layout reads it: `NSIntegerMin` for a distance.
@property (readonly) NSInteger _compatAttribute;
/// The item as the layout reads it: the array of two anchors of a distance, where `item` is nil.
@property (readonly, nullable) id _compatItem;

@end

/// An anchor across: an edge or a center that constraints place horizontally.
@interface NSLayoutXAxisAnchor : NSLayoutAnchor<NSLayoutXAxisAnchor *>
/// The distance from this anchor to another, as a dimension.
- (NSLayoutDimension *)anchorWithOffsetToAnchor:(NSLayoutXAxisAnchor *)otherAnchor;
/// A constraint that this anchor is the standard space, times a multiplier, after another.
- (NSLayoutConstraint *)constraintEqualToSystemSpacingAfterAnchor:(NSLayoutXAxisAnchor *)anchor multiplier:(CGFloat)multiplier NS_SWIFT_NAME(constraint(equalToSystemSpacingAfter:multiplier:));
/// A constraint that this anchor is at least the standard space, times a multiplier, after another.
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToSystemSpacingAfterAnchor:(NSLayoutXAxisAnchor *)anchor multiplier:(CGFloat)multiplier NS_SWIFT_NAME(constraint(greaterThanOrEqualToSystemSpacingAfter:multiplier:));
/// A constraint that this anchor is at most the standard space, times a multiplier, after another.
- (NSLayoutConstraint *)constraintLessThanOrEqualToSystemSpacingAfterAnchor:(NSLayoutXAxisAnchor *)anchor multiplier:(CGFloat)multiplier NS_SWIFT_NAME(constraint(lessThanOrEqualToSystemSpacingAfter:multiplier:));
@end

/// An anchor down: an edge, a center or a baseline that constraints place vertically.
@interface NSLayoutYAxisAnchor : NSLayoutAnchor<NSLayoutYAxisAnchor *>
/// The distance from this anchor to another, as a dimension.
- (NSLayoutDimension *)anchorWithOffsetToAnchor:(NSLayoutYAxisAnchor *)otherAnchor;
/// A constraint that this anchor is the standard space, times a multiplier, below another.
- (NSLayoutConstraint *)constraintEqualToSystemSpacingBelowAnchor:(NSLayoutYAxisAnchor *)anchor multiplier:(CGFloat)multiplier NS_SWIFT_NAME(constraint(equalToSystemSpacingBelow:multiplier:));
/// A constraint that this anchor is at least the standard space, times a multiplier, below another.
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToSystemSpacingBelowAnchor:(NSLayoutYAxisAnchor *)anchor multiplier:(CGFloat)multiplier NS_SWIFT_NAME(constraint(greaterThanOrEqualToSystemSpacingBelow:multiplier:));
/// A constraint that this anchor is at most the standard space, times a multiplier, below another.
- (NSLayoutConstraint *)constraintLessThanOrEqualToSystemSpacingBelowAnchor:(NSLayoutYAxisAnchor *)anchor multiplier:(CGFloat)multiplier NS_SWIFT_NAME(constraint(lessThanOrEqualToSystemSpacingBelow:multiplier:));
@end

/// A width, a height or a distance, which can also be constrained to a constant.
@interface NSLayoutDimension : NSLayoutAnchor<NSLayoutDimension *>
/// A constraint that the dimension equals a constant.
- (NSLayoutConstraint *)constraintEqualToConstant:(CGFloat)c NS_SWIFT_NAME(constraint(equalToConstant:));
/// A constraint that the dimension is at least a constant.
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToConstant:(CGFloat)c NS_SWIFT_NAME(constraint(greaterThanOrEqualToConstant:));
/// A constraint that the dimension is at most a constant.
- (NSLayoutConstraint *)constraintLessThanOrEqualToConstant:(CGFloat)c NS_SWIFT_NAME(constraint(lessThanOrEqualToConstant:));
/// A constraint that the dimension equals another times a multiplier.
- (NSLayoutConstraint *)constraintEqualToAnchor:(NSLayoutDimension *)anchor multiplier:(CGFloat)m NS_SWIFT_NAME(constraint(equalTo:multiplier:));
/// A constraint that the dimension is at least another times a multiplier.
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToAnchor:(NSLayoutDimension *)anchor multiplier:(CGFloat)m NS_SWIFT_NAME(constraint(greaterThanOrEqualTo:multiplier:));
/// A constraint that the dimension is at most another times a multiplier.
- (NSLayoutConstraint *)constraintLessThanOrEqualToAnchor:(NSLayoutDimension *)anchor multiplier:(CGFloat)m NS_SWIFT_NAME(constraint(lessThanOrEqualTo:multiplier:));
/// A constraint that the dimension equals another times a multiplier, plus a constant.
- (NSLayoutConstraint *)constraintEqualToAnchor:(NSLayoutDimension *)anchor multiplier:(CGFloat)m constant:(CGFloat)c NS_SWIFT_NAME(constraint(equalTo:multiplier:constant:));
/// A constraint that the dimension is at least another times a multiplier, plus a constant.
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToAnchor:(NSLayoutDimension *)anchor multiplier:(CGFloat)m constant:(CGFloat)c NS_SWIFT_NAME(constraint(greaterThanOrEqualTo:multiplier:constant:));
/// A constraint that the dimension is at most another times a multiplier, plus a constant.
- (NSLayoutConstraint *)constraintLessThanOrEqualToAnchor:(NSLayoutDimension *)anchor multiplier:(CGFloat)m constant:(CGFloat)c NS_SWIFT_NAME(constraint(lessThanOrEqualTo:multiplier:constant:));
@end

NS_ASSUME_NONNULL_END
