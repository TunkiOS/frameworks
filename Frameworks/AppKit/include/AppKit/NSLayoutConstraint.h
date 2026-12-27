#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSAnimation.h>
#import <AppKit/NSUserInterfaceItemIdentification.h>

@class NSView;
@class NSLayoutConstraint;
@class NSLayoutDimension;
@class NSLayoutXAxisAnchor;
@class NSLayoutYAxisAnchor;

NS_ASSUME_NONNULL_BEGIN

// Mac Catalyst has these from UIKit's headers, as with the SDK: they are declared here for macOS only.
#if !TARGET_OS_IPHONE

/// A side, center or size of a view or layout guide that constraints can name.
/// An anchor is immutable; the constraint factories make a constraint between
/// it and another anchor of the same kind.
NS_SWIFT_UI_ACTOR
@interface NSLayoutAnchor<AnchorType> : NSObject <NSCoding, NSCopying>

/// An anchor of an item's attribute, of the class that receives it. For the framework's own use.
+ (instancetype)_compatAnchorWithItem:(id)item attribute:(NSInteger)attribute;
/// The attribute the anchor stands for, in `NSLayoutAttribute`'s numbers; `NSIntegerMin` for a distance between two anchors. For the framework's own use.
@property (readonly) NSInteger _compatAttribute;
/// The anchor's item, or the pair of anchors of a distance, where `item` is nil. For the framework's own use.
@property (readonly, nullable) id _compatItem;

/// A constraint that keeps this anchor level with another.
- (NSLayoutConstraint *)constraintEqualToAnchor:(NSLayoutAnchor<AnchorType> *)anchor NS_SWIFT_NAME(constraint(equalTo:));
/// A constraint that keeps this anchor at or beyond another.
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToAnchor:(NSLayoutAnchor<AnchorType> *)anchor NS_SWIFT_NAME(constraint(greaterThanOrEqualTo:));
/// A constraint that keeps this anchor at or before another.
- (NSLayoutConstraint *)constraintLessThanOrEqualToAnchor:(NSLayoutAnchor<AnchorType> *)anchor NS_SWIFT_NAME(constraint(lessThanOrEqualTo:));
/// A constraint that keeps this anchor a distance from another.
- (NSLayoutConstraint *)constraintEqualToAnchor:(NSLayoutAnchor<AnchorType> *)anchor constant:(CGFloat)c NS_SWIFT_NAME(constraint(equalTo:constant:));
/// A constraint that keeps this anchor at least a distance beyond another.
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToAnchor:(NSLayoutAnchor<AnchorType> *)anchor constant:(CGFloat)c NS_SWIFT_NAME(constraint(greaterThanOrEqualTo:constant:));
/// A constraint that keeps this anchor at most a distance before another.
- (NSLayoutConstraint *)constraintLessThanOrEqualToAnchor:(NSLayoutAnchor<AnchorType> *)anchor constant:(CGFloat)c NS_SWIFT_NAME(constraint(lessThanOrEqualTo:constant:));

/// The anchor's name, nil for the standard anchors of views and guides.
@property (readonly, copy) NSString *name;
/// The view or layout guide the anchor belongs to.
@property (readonly, weak, nullable) id item;
/// Whether the constraints on this anchor leave its value ambiguous; never, here.
@property (readonly) BOOL hasAmbiguousLayout;
/// The constraints that affect this anchor's value.
@property (readonly) NSArray<NSLayoutConstraint *> *constraintsAffectingLayout;

@end

/// An anchor for a horizontal position.
NS_SWIFT_UI_ACTOR
@interface NSLayoutXAxisAnchor : NSLayoutAnchor<NSLayoutXAxisAnchor *>
/// The distance from this anchor to another, as a dimension.
- (NSLayoutDimension *)anchorWithOffsetToAnchor:(NSLayoutXAxisAnchor *)otherAnchor;
/// A constraint that puts this anchor the standard spacing, times the multiplier, after another.
- (NSLayoutConstraint *)constraintEqualToSystemSpacingAfterAnchor:(NSLayoutXAxisAnchor *)anchor multiplier:(CGFloat)multiplier NS_SWIFT_NAME(constraint(equalToSystemSpacingAfter:multiplier:));
/// A constraint that puts this anchor at least the standard spacing, times the multiplier, after another.
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToSystemSpacingAfterAnchor:(NSLayoutXAxisAnchor *)anchor multiplier:(CGFloat)multiplier NS_SWIFT_NAME(constraint(greaterThanOrEqualToSystemSpacingAfter:multiplier:));
/// A constraint that puts this anchor at most the standard spacing, times the multiplier, after another.
- (NSLayoutConstraint *)constraintLessThanOrEqualToSystemSpacingAfterAnchor:(NSLayoutXAxisAnchor *)anchor multiplier:(CGFloat)multiplier NS_SWIFT_NAME(constraint(lessThanOrEqualToSystemSpacingAfter:multiplier:));
@end

/// An anchor for a vertical position.
NS_SWIFT_UI_ACTOR
@interface NSLayoutYAxisAnchor : NSLayoutAnchor<NSLayoutYAxisAnchor *>
/// The distance from this anchor to another, as a dimension.
- (NSLayoutDimension *)anchorWithOffsetToAnchor:(NSLayoutYAxisAnchor *)otherAnchor;
/// A constraint that puts this anchor the standard spacing, times the multiplier, below another.
- (NSLayoutConstraint *)constraintEqualToSystemSpacingBelowAnchor:(NSLayoutYAxisAnchor *)anchor multiplier:(CGFloat)multiplier NS_SWIFT_NAME(constraint(equalToSystemSpacingBelow:multiplier:));
/// A constraint that puts this anchor at least the standard spacing, times the multiplier, below another.
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToSystemSpacingBelowAnchor:(NSLayoutYAxisAnchor *)anchor multiplier:(CGFloat)multiplier NS_SWIFT_NAME(constraint(greaterThanOrEqualToSystemSpacingBelow:multiplier:));
/// A constraint that puts this anchor at most the standard spacing, times the multiplier, below another.
- (NSLayoutConstraint *)constraintLessThanOrEqualToSystemSpacingBelowAnchor:(NSLayoutYAxisAnchor *)anchor multiplier:(CGFloat)multiplier NS_SWIFT_NAME(constraint(lessThanOrEqualToSystemSpacingBelow:multiplier:));
@end

/// An anchor for a width or height.
NS_SWIFT_UI_ACTOR
@interface NSLayoutDimension : NSLayoutAnchor<NSLayoutDimension *>
/// A constraint that gives the dimension a fixed size.
- (NSLayoutConstraint *)constraintEqualToConstant:(CGFloat)c NS_SWIFT_NAME(constraint(equalToConstant:));
/// A constraint that gives the dimension a minimum size.
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToConstant:(CGFloat)c NS_SWIFT_NAME(constraint(greaterThanOrEqualToConstant:));
/// A constraint that gives the dimension a maximum size.
- (NSLayoutConstraint *)constraintLessThanOrEqualToConstant:(CGFloat)c NS_SWIFT_NAME(constraint(lessThanOrEqualToConstant:));
/// A constraint that makes the dimension a multiple of another.
- (NSLayoutConstraint *)constraintEqualToAnchor:(NSLayoutDimension *)anchor multiplier:(CGFloat)m NS_SWIFT_NAME(constraint(equalTo:multiplier:));
/// A constraint that makes the dimension at least a multiple of another.
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToAnchor:(NSLayoutDimension *)anchor multiplier:(CGFloat)m NS_SWIFT_NAME(constraint(greaterThanOrEqualTo:multiplier:));
/// A constraint that makes the dimension at most a multiple of another.
- (NSLayoutConstraint *)constraintLessThanOrEqualToAnchor:(NSLayoutDimension *)anchor multiplier:(CGFloat)m NS_SWIFT_NAME(constraint(lessThanOrEqualTo:multiplier:));
/// A constraint that makes the dimension a multiple of another plus a constant.
- (NSLayoutConstraint *)constraintEqualToAnchor:(NSLayoutDimension *)anchor multiplier:(CGFloat)m constant:(CGFloat)c NS_SWIFT_NAME(constraint(equalTo:multiplier:constant:));
/// A constraint that makes the dimension at least a multiple of another plus a constant.
- (NSLayoutConstraint *)constraintGreaterThanOrEqualToAnchor:(NSLayoutDimension *)anchor multiplier:(CGFloat)m constant:(CGFloat)c NS_SWIFT_NAME(constraint(greaterThanOrEqualTo:multiplier:constant:));
/// A constraint that makes the dimension at most a multiple of another plus a constant.
- (NSLayoutConstraint *)constraintLessThanOrEqualToAnchor:(NSLayoutDimension *)anchor multiplier:(CGFloat)m constant:(CGFloat)c NS_SWIFT_NAME(constraint(lessThanOrEqualTo:multiplier:constant:));
@end

/// A relation between attributes of views: first item's attribute, related
/// to the second's times a multiplier plus a constant, at a priority. An
/// active constraint takes part in laying out the views it names.
NS_SWIFT_UI_ACTOR
@interface NSLayoutConstraint : NSObject

/// Makes the constraints a visual format string stands for, such as `H:|-[a(100)]-[b]-|`.
+ (NSArray<NSLayoutConstraint *> *)constraintsWithVisualFormat:(NSString *)format options:(NSLayoutFormatOptions)opts metrics:(nullable NSDictionary<NSString *, id> *)metrics views:(NSDictionary<NSString *, id> *)views;
/// Makes a constraint. For the framework's own use.
- (instancetype)initWithFirstItem:(nullable id)item1 attribute:(NSInteger)attr1 relation:(NSInteger)relation secondItem:(nullable id)item2 attribute:(NSInteger)attr2 multiplier:(CGFloat)multiplier constant:(CGFloat)c NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

/// How firmly the constraint is held, from 1 to 1000; 1000 is required.
@property NSLayoutPriority priority;
/// Whether the constraint is written when its views are archived.
@property BOOL shouldBeArchived;
/// The item on the left of the relation.
@property (readonly, assign, nullable) id firstItem;
/// The item on the right of the relation, nil for a constant.
@property (readonly, assign, nullable) id secondItem;
/// The first item's attribute.
@property (readonly) NSLayoutAttribute firstAttribute;
/// The second item's attribute.
@property (readonly) NSLayoutAttribute secondAttribute;
/// The anchor of the first item.
@property (readonly, copy) NSLayoutAnchor *firstAnchor;
/// The anchor of the second item, nil for a constant.
@property (readonly, copy, nullable) NSLayoutAnchor *secondAnchor;
/// Equal, at most or at least.
@property (readonly) NSLayoutRelation relation;
/// The factor on the second attribute.
@property (readonly) CGFloat multiplier;
/// The amount added; changing it lays the views out again.
@property CGFloat constant;
/// Whether the constraint is in force. Setting it adds the constraint to the nearest view that holds both its items, or takes it out.
@property (getter=isActive) BOOL active;
/// A name for the constraint, for debugging.
@property (copy, nullable) NSString *identifier;

/// Activates each constraint.
+ (void)activateConstraints:(NSArray<NSLayoutConstraint *> *)constraints;
/// Deactivates each constraint.
+ (void)deactivateConstraints:(NSArray<NSLayoutConstraint *> *)constraints;

/// The first item as the layout reads it: the two anchors of a distance, in an array, where `firstItem` is nil. For the framework's own use.
@property (nullable, readonly) id _compatFirstItem;
/// The second item as the layout reads it. For the framework's own use.
@property (nullable, readonly) id _compatSecondItem;
/// The first attribute as the layout reads it: `NSIntegerMin` for a distance. For the framework's own use.
@property (readonly) NSInteger _compatFirstAttribute;
/// The second attribute as the layout reads it. For the framework's own use.
@property (readonly) NSInteger _compatSecondAttribute;
/// The view that holds the constraint, which is active while there is one; a view sets it as it takes or gives up the constraint. For the framework's own use.
@property (nullable, weak, setter=_compatSetInstalledView:) id _compatInstalledView;

@end

/// A constraint's changes can be asked for through an animator; AppKit adds this to the class, which is
/// CoreAutoLayout's.
@interface NSLayoutConstraint (NSLayoutConstraintAnimation) <NSAnimatablePropertyContainer>
@end

/// The factory method of constraints, declared apart because Swift sees it as an initializer.
@interface NSLayoutConstraint (NSLayoutConstraintFactory)
/// Makes one constraint from its parts.
+ (instancetype)constraintWithItem:(id)view1 attribute:(NSLayoutAttribute)attr1 relatedBy:(NSLayoutRelation)relation toItem:(nullable id)view2 attribute:(NSLayoutAttribute)attr2 multiplier:(CGFloat)multiplier constant:(CGFloat)c;
@end

/// A rectangle in a view that constraints can use as if it were a view. It
/// stands for the whole of its owning view here.
NS_SWIFT_UI_ACTOR
@interface NSLayoutGuide : NSObject <NSCoding, NSUserInterfaceItemIdentification>
/// The guide's rectangle in its owning view's coordinates.
@property (readonly) NSRect frame;
/// The view that owns the guide; set by `addLayoutGuide:`.
@property (weak, nullable) NSView *owningView;
/// A name for the guide.
@property (copy) NSUserInterfaceItemIdentifier identifier;
/// The anchors of the guide.
@property (readonly, strong) NSLayoutXAxisAnchor *leadingAnchor;
@property (readonly, strong) NSLayoutXAxisAnchor *trailingAnchor;
@property (readonly, strong) NSLayoutXAxisAnchor *leftAnchor;
@property (readonly, strong) NSLayoutXAxisAnchor *rightAnchor;
@property (readonly, strong) NSLayoutYAxisAnchor *topAnchor;
@property (readonly, strong) NSLayoutYAxisAnchor *bottomAnchor;
@property (readonly, strong) NSLayoutDimension *widthAnchor;
@property (readonly, strong) NSLayoutDimension *heightAnchor;
@property (readonly, strong) NSLayoutXAxisAnchor *centerXAnchor;
@property (readonly, strong) NSLayoutYAxisAnchor *centerYAnchor;
/// Whether the layout of the guide is ambiguous; never, here.
@property (readonly) BOOL hasAmbiguousLayout;
/// The constraints that affect the guide in one direction.
- (NSArray<NSLayoutConstraint *> *)constraintsAffectingLayoutForOrientation:(NSLayoutConstraintOrientation)orientation;
@end

/// A dictionary of the values under the names in the comma-separated list, the spaces round each name dropped; the list of values ends with nil. Raises NSInternalInconsistencyException when there are fewer values than names.
extern NSDictionary<NSString *, id> *_NSDictionaryOfVariableBindings(NSString *commaSeparatedKeysString, id _Nullable firstValue, ...) API_UNAVAILABLE(macCatalyst);

#endif

NS_ASSUME_NONNULL_END
