#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/NSLayoutConstraint.h>

/// Set once this header has been read.
#define NSLAYOUTANCHOR_H
/// How the anchor headers declare data the framework exports.
#define NSLAYOUTANCHOR_EXTERN extern

@class UIView;

NS_ASSUME_NONNULL_BEGIN

/// A side, middle or size of a view or layout guide that constraints can
/// name. An anchor makes constraints between itself and another anchor of
/// the same kind.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(macos(10.11), ios(9.0)) API_UNAVAILABLE(watchos)
@interface NSLayoutAnchor<AnchorType> : NSObject <NSCoding, NSCopying>

/// A constraint that keeps this anchor level with another.
- (NSLayoutConstraint *)constraintEqualToAnchor:(NSLayoutAnchor<AnchorType> *)anchor __attribute__((warn_unused_result)) NS_SWIFT_NAME(constraint(equalTo:));
/// A constraint that keeps this anchor at or beyond another.
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToAnchor:(NSLayoutAnchor<AnchorType> *)anchor __attribute__((warn_unused_result)) NS_SWIFT_NAME(constraint(greaterThanOrEqualTo:));
/// A constraint that keeps this anchor at or before another.
- (NSLayoutConstraint *)constraintLessThanOrEqualToAnchor:(NSLayoutAnchor<AnchorType> *)anchor __attribute__((warn_unused_result)) NS_SWIFT_NAME(constraint(lessThanOrEqualTo:));
/// A constraint that keeps this anchor a distance from another.
- (NSLayoutConstraint *)constraintEqualToAnchor:(NSLayoutAnchor<AnchorType> *)anchor constant:(CGFloat)c __attribute__((warn_unused_result)) NS_SWIFT_NAME(constraint(equalTo:constant:));
/// A constraint that keeps this anchor at least a distance beyond another.
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToAnchor:(NSLayoutAnchor<AnchorType> *)anchor constant:(CGFloat)c __attribute__((warn_unused_result)) NS_SWIFT_NAME(constraint(greaterThanOrEqualTo:constant:));
/// A constraint that keeps this anchor at most a distance before another.
- (NSLayoutConstraint *)constraintLessThanOrEqualToAnchor:(NSLayoutAnchor<AnchorType> *)anchor constant:(CGFloat)c __attribute__((warn_unused_result)) NS_SWIFT_NAME(constraint(lessThanOrEqualTo:constant:));

/// A name for the anchor; empty here.
@property (readonly, copy) NSString *name API_AVAILABLE(macos(10.12)) API_UNAVAILABLE(ios, watchos, tvos);
/// The view or layout guide the anchor belongs to; for a distance between two anchors, the pair of them.
@property (readonly, nullable, weak) id item API_AVAILABLE(macos(10.12)) API_UNAVAILABLE(ios, watchos, tvos);
/// Whether the constraints leave this anchor's place open; never, here.
@property (readonly) BOOL hasAmbiguousLayout API_AVAILABLE(macos(10.12)) API_UNAVAILABLE(ios, watchos, tvos);
/// The active constraints that name this anchor's item and attribute.
@property (readonly) NSArray<NSLayoutConstraint *> *constraintsAffectingLayout API_AVAILABLE(macos(10.12)) API_UNAVAILABLE(ios, watchos, tvos);

/// An anchor of an item's attribute, of the class that receives it. For the framework's own use.
+ (instancetype)_compatAnchorWithItem:(id)item attribute:(NSInteger)attribute;
/// The attribute the anchor stands for, in `NSLayoutAttribute`'s numbers; `NSIntegerMin` for a distance between two
/// anchors. For the framework's own use.
@property (readonly) NSInteger _compatAttribute;
/// The anchor's item, or the pair of anchors of a distance; `item` itself is for macOS only. For the framework's own use.
@property (readonly, nullable) id _compatItem;

@end

/// An anchor of a horizontal place.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(macos(10.11), ios(9.0)) API_UNAVAILABLE(watchos)
@interface NSLayoutXAxisAnchor : NSLayoutAnchor<NSLayoutXAxisAnchor *>
/// The distance from this anchor to another, as a dimension.
- (NSLayoutDimension *)anchorWithOffsetToAnchor:(NSLayoutXAxisAnchor *)otherAnchor API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0)) API_UNAVAILABLE(watchos);
/// A constraint that puts this anchor the system spacing, times the multiplier, after another.
- (NSLayoutConstraint *)constraintEqualToSystemSpacingAfterAnchor:(NSLayoutXAxisAnchor *)anchor multiplier:(CGFloat)multiplier __attribute__((warn_unused_result)) NS_SWIFT_NAME(constraint(equalToSystemSpacingAfter:multiplier:)) API_AVAILABLE(macos(11.0), ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// A constraint that puts this anchor at least the system spacing, times the multiplier, after another.
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToSystemSpacingAfterAnchor:(NSLayoutXAxisAnchor *)anchor multiplier:(CGFloat)multiplier __attribute__((warn_unused_result)) NS_SWIFT_NAME(constraint(greaterThanOrEqualToSystemSpacingAfter:multiplier:)) API_AVAILABLE(macos(11.0), ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// A constraint that puts this anchor at most the system spacing, times the multiplier, after another.
- (NSLayoutConstraint *)constraintLessThanOrEqualToSystemSpacingAfterAnchor:(NSLayoutXAxisAnchor *)anchor multiplier:(CGFloat)multiplier __attribute__((warn_unused_result)) NS_SWIFT_NAME(constraint(lessThanOrEqualToSystemSpacingAfter:multiplier:)) API_AVAILABLE(macos(11.0), ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
@end

/// An anchor of a vertical place.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(macos(10.11), ios(9.0)) API_UNAVAILABLE(watchos)
@interface NSLayoutYAxisAnchor : NSLayoutAnchor<NSLayoutYAxisAnchor *>
/// The distance from this anchor to another, as a dimension.
- (NSLayoutDimension *)anchorWithOffsetToAnchor:(NSLayoutYAxisAnchor *)otherAnchor API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0)) API_UNAVAILABLE(watchos);
/// A constraint that puts this anchor the system spacing, times the multiplier, below another.
- (NSLayoutConstraint *)constraintEqualToSystemSpacingBelowAnchor:(NSLayoutYAxisAnchor *)anchor multiplier:(CGFloat)multiplier __attribute__((warn_unused_result)) NS_SWIFT_NAME(constraint(equalToSystemSpacingBelow:multiplier:)) API_AVAILABLE(macos(11.0), ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// A constraint that puts this anchor at least the system spacing, times the multiplier, below another.
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToSystemSpacingBelowAnchor:(NSLayoutYAxisAnchor *)anchor multiplier:(CGFloat)multiplier __attribute__((warn_unused_result)) NS_SWIFT_NAME(constraint(greaterThanOrEqualToSystemSpacingBelow:multiplier:)) API_AVAILABLE(macos(11.0), ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// A constraint that puts this anchor at most the system spacing, times the multiplier, below another.
- (NSLayoutConstraint *)constraintLessThanOrEqualToSystemSpacingBelowAnchor:(NSLayoutYAxisAnchor *)anchor multiplier:(CGFloat)multiplier __attribute__((warn_unused_result)) NS_SWIFT_NAME(constraint(lessThanOrEqualToSystemSpacingBelow:multiplier:)) API_AVAILABLE(macos(11.0), ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
@end

/// An anchor of a width or height.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(macos(10.11), ios(9.0)) API_UNAVAILABLE(watchos)
@interface NSLayoutDimension : NSLayoutAnchor<NSLayoutDimension *>
/// A constraint that gives the dimension a fixed size.
- (NSLayoutConstraint *)constraintEqualToConstant:(CGFloat)c __attribute__((warn_unused_result)) NS_SWIFT_NAME(constraint(equalToConstant:));
/// A constraint that gives the dimension a smallest size.
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToConstant:(CGFloat)c __attribute__((warn_unused_result)) NS_SWIFT_NAME(constraint(greaterThanOrEqualToConstant:));
/// A constraint that gives the dimension a largest size.
- (NSLayoutConstraint *)constraintLessThanOrEqualToConstant:(CGFloat)c __attribute__((warn_unused_result)) NS_SWIFT_NAME(constraint(lessThanOrEqualToConstant:));
/// A constraint that makes the dimension a multiple of another.
- (NSLayoutConstraint *)constraintEqualToAnchor:(NSLayoutDimension *)anchor multiplier:(CGFloat)m __attribute__((warn_unused_result)) NS_SWIFT_NAME(constraint(equalTo:multiplier:));
/// A constraint that makes the dimension at least a multiple of another.
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToAnchor:(NSLayoutDimension *)anchor multiplier:(CGFloat)m __attribute__((warn_unused_result)) NS_SWIFT_NAME(constraint(greaterThanOrEqualTo:multiplier:));
/// A constraint that makes the dimension at most a multiple of another.
- (NSLayoutConstraint *)constraintLessThanOrEqualToAnchor:(NSLayoutDimension *)anchor multiplier:(CGFloat)m __attribute__((warn_unused_result)) NS_SWIFT_NAME(constraint(lessThanOrEqualTo:multiplier:));
/// A constraint that makes the dimension a multiple of another plus a constant.
- (NSLayoutConstraint *)constraintEqualToAnchor:(NSLayoutDimension *)anchor multiplier:(CGFloat)m constant:(CGFloat)c __attribute__((warn_unused_result)) NS_SWIFT_NAME(constraint(equalTo:multiplier:constant:));
/// A constraint that makes the dimension at least a multiple of another plus a constant.
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToAnchor:(NSLayoutDimension *)anchor multiplier:(CGFloat)m constant:(CGFloat)c __attribute__((warn_unused_result)) NS_SWIFT_NAME(constraint(greaterThanOrEqualTo:multiplier:constant:));
/// A constraint that makes the dimension at most a multiple of another plus a constant.
- (NSLayoutConstraint *)constraintLessThanOrEqualToAnchor:(NSLayoutDimension *)anchor multiplier:(CGFloat)m constant:(CGFloat)c __attribute__((warn_unused_result)) NS_SWIFT_NAME(constraint(lessThanOrEqualTo:multiplier:constant:));
@end

/// A rectangle that constraints can use as if it were a view, without a view
/// to draw or take touches. It belongs to the view it is added to.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(watchos)
@interface UILayoutGuide : NSObject <NSCoding>
/// The guide's rectangle in its owning view's coordinates, as the last layout left it.
@property (nonatomic, readonly) CGRect layoutFrame;
/// The view that owns the guide; `addLayoutGuide:` sets it.
@property (nonatomic, weak, nullable) UIView *owningView;
/// A name for the guide, empty by default.
@property (nonatomic, copy) NSString *identifier;
/// The leading edge of the guide.
@property (nonatomic, readonly, strong) NSLayoutXAxisAnchor *leadingAnchor;
/// The trailing edge of the guide.
@property (nonatomic, readonly, strong) NSLayoutXAxisAnchor *trailingAnchor;
/// The left edge of the guide.
@property (nonatomic, readonly, strong) NSLayoutXAxisAnchor *leftAnchor;
/// The right edge of the guide.
@property (nonatomic, readonly, strong) NSLayoutXAxisAnchor *rightAnchor;
/// The top edge of the guide.
@property (nonatomic, readonly, strong) NSLayoutYAxisAnchor *topAnchor;
/// The bottom edge of the guide.
@property (nonatomic, readonly, strong) NSLayoutYAxisAnchor *bottomAnchor;
/// The width of the guide.
@property (nonatomic, readonly, strong) NSLayoutDimension *widthAnchor;
/// The height of the guide.
@property (nonatomic, readonly, strong) NSLayoutDimension *heightAnchor;
/// The middle across of the guide.
@property (nonatomic, readonly, strong) NSLayoutXAxisAnchor *centerXAnchor;
/// The middle down of the guide.
@property (nonatomic, readonly, strong) NSLayoutYAxisAnchor *centerYAnchor;
/// Whether the constraints leave the guide's place open; never, here.
@property (nonatomic, readonly) BOOL hasAmbiguousLayout API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);
/// The active constraints on the guide along one axis.
- (NSArray<__kindof NSLayoutConstraint *> *)constraintsAffectingLayoutForAxis:(UILayoutConstraintAxis)axis API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);
/// Sets the rectangle a layout found. For the framework's own use.
- (void)_compatSetLayoutFrame:(CGRect)frame;
/// The guide's layout frame in another view's coordinates; empty for a
/// guide no view owns.
- (CGRect)frameInView:(UIView *)referenceView API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos);
@end

NS_ASSUME_NONNULL_END
