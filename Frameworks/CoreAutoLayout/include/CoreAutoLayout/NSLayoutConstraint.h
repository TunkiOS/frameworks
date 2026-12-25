#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

@class NSLayoutAnchor<AnchorType>;

NS_ASSUME_NONNULL_BEGIN

// AppKit and UIKit declare this class in their own headers, with their own enumerations: an attribute and
// a relation are signed integers here, format options an unsigned one and a priority a float, as theirs are.
// An attribute is counted as NSLayoutAttribute counts: left 1, right 2, top 3, bottom 4, leading 5,
// trailing 6, width 7, height 8, center x 9, center y 10, last baseline 11, first baseline 12, UIKit's
// margins 13 to 20, and 0 for none.

/// A rule between two attributes of two items: the first equals (or is at most, or at least) the second
/// times a multiplier plus a constant.
@interface NSLayoutConstraint : NSObject

/// The constraints a format in the visual language stands for. The framework the views belong to reads
/// the format.
+ (NSArray<NSLayoutConstraint *> *)constraintsWithVisualFormat:(NSString *)format options:(NSUInteger)opts metrics:(nullable NSDictionary<NSString *, id> *)metrics views:(NSDictionary<NSString *, id> *)views;
/// A constraint between two attributes, or of one attribute to a constant when there is no second item.
+ (instancetype)constraintWithItem:(id)view1 attribute:(NSInteger)attr1 relatedBy:(NSInteger)relation toItem:(nullable id)view2 attribute:(NSInteger)attr2 multiplier:(CGFloat)multiplier constant:(CGFloat)c;
/// What the factory above and the anchors make a constraint with. An attribute may be
/// `NSIntegerMin`, for the distance between two anchors, with the two anchors in an array as the item.
- (instancetype)initWithFirstItem:(nullable id)item1 attribute:(NSInteger)attr1 relation:(NSInteger)relation secondItem:(nullable id)item2 attribute:(NSInteger)attr2 multiplier:(CGFloat)multiplier constant:(CGFloat)constant;

- (instancetype)init NS_UNAVAILABLE;

/// How firmly the constraint is held, above 0 and at most 1000, which is required.
@property float priority;
/// Whether the constraint is written when its view is archived.
@property BOOL shouldBeArchived;
/// The first item, a view or a layout guide; nil for a distance. Not retained.
@property (nullable, readonly, assign) id firstItem;
/// The second item; nil for a constant. Not retained.
@property (nullable, readonly, assign) id secondItem;
/// The first item's attribute; 0 for a distance.
@property (readonly) NSInteger firstAttribute;
/// The second item's attribute; 0 for a constant.
@property (readonly) NSInteger secondAttribute;
/// The anchor of the first item and attribute.
@property (readonly, copy) NSLayoutAnchor *firstAnchor;
/// The anchor of the second item and attribute; nil for a constant.
@property (readonly, copy, nullable) NSLayoutAnchor *secondAnchor;
/// -1 for at most, 0 for equal, 1 for at least.
@property (readonly) NSInteger relation;
/// What the second attribute is multiplied by; 1 for a constant.
@property (readonly) CGFloat multiplier;
/// What is added to the second attribute.
@property CGFloat constant;
/// Whether the constraint is in force: held by the closest view above all its items.
@property (getter=isActive) BOOL active;
/// A name for debugging.
@property (nullable, copy) NSString *identifier;

/// Puts each constraint in force.
+ (void)activateConstraints:(NSArray<NSLayoutConstraint *> *)constraints;
/// Takes each constraint out of force.
+ (void)deactivateConstraints:(NSArray<NSLayoutConstraint *> *)constraints;

/// The first item as the layout reads it: the two anchors of a distance, in an array, where `firstItem` is nil.
@property (nullable, readonly) id _compatFirstItem;
/// The second item as the layout reads it.
@property (nullable, readonly) id _compatSecondItem;
/// The first attribute as the layout reads it: `NSIntegerMin` for a distance.
@property (readonly) NSInteger _compatFirstAttribute;
/// The second attribute as the layout reads it.
@property (readonly) NSInteger _compatSecondAttribute;
/// The view that holds the constraint, which is active while there is one. A view sets it when the
/// constraint is added to it, and sets nil when it is removed.
@property (nullable, weak, setter=_compatSetInstalledView:) id _compatInstalledView;

@end

NS_ASSUME_NONNULL_END
