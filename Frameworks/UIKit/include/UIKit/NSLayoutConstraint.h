#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

/// Set once this header has been read.
#define NSLAYOUTCONSTRAINT_H
/// How the constraint headers declare data the framework exports.
#define NSLAYOUTCONSTRAINT_EXTERN extern

@class NSLayoutConstraint, NSLayoutDimension, NSLayoutXAxisAnchor, NSLayoutYAxisAnchor;
@class NSLayoutAnchor<AnchorType>;

NS_ASSUME_NONNULL_BEGIN

/// How firmly a constraint is held, from 1 to 1000; 1000 is required.
typedef float UILayoutPriority NS_TYPED_EXTENSIBLE_ENUM API_UNAVAILABLE(watchos);
/// A constraint that must hold.
static const UILayoutPriority UILayoutPriorityRequired API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos) = 1000;
/// The priority a view resists being made smaller than its content with, by default.
static const UILayoutPriority UILayoutPriorityDefaultHigh API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos) = 750;
/// The priority of a drag that may resize the window's scene.
static const UILayoutPriority UILayoutPriorityDragThatCanResizeScene API_AVAILABLE(macCatalyst(13.0)) API_UNAVAILABLE(watchos) = 510;
/// The priority the window's scene keeps its size with.
static const UILayoutPriority UILayoutPrioritySceneSizeStayPut API_AVAILABLE(macCatalyst(13.0)) API_UNAVAILABLE(watchos) = 500;
/// The priority of a drag that cannot resize the window's scene.
static const UILayoutPriority UILayoutPriorityDragThatCannotResizeScene API_AVAILABLE(macCatalyst(13.0)) API_UNAVAILABLE(watchos) = 490;
/// The priority a view hugs its content with, by default.
static const UILayoutPriority UILayoutPriorityDefaultLow API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos) = 250;
/// The priority a view is pulled towards the target size with when its fitting size is computed.
static const UILayoutPriority UILayoutPriorityFittingSizeLevel API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos) = 50;

/// The direction a constraint, a size or a priority applies to.
typedef NS_ENUM(NSInteger, UILayoutConstraintAxis) {
    /// Across the screen.
    UILayoutConstraintAxisHorizontal = 0,
    /// Down the screen.
    UILayoutConstraintAxisVertical = 1,
} NS_SWIFT_NAME(NSLayoutConstraint.Axis) API_UNAVAILABLE(watchos);

/// How a constraint's two sides compare.
typedef NS_ENUM(NSInteger, NSLayoutRelation) {
    /// The first side is at most the second.
    NSLayoutRelationLessThanOrEqual = -1,
    /// The sides are equal.
    NSLayoutRelationEqual = 0,
    /// The first side is at least the second.
    NSLayoutRelationGreaterThanOrEqual = 1,
} NS_SWIFT_NAME(NSLayoutConstraint.Relation) API_UNAVAILABLE(watchos);

/// The part of a view or guide a constraint is about.
typedef NS_ENUM(NSInteger, NSLayoutAttribute) {
    /// The left edge.
    NSLayoutAttributeLeft = 1,
    /// The right edge.
    NSLayoutAttributeRight,
    /// The top edge.
    NSLayoutAttributeTop,
    /// The bottom edge.
    NSLayoutAttributeBottom,
    /// The edge text starts from: left in a left-to-right layout.
    NSLayoutAttributeLeading,
    /// The edge text ends at: right in a left-to-right layout.
    NSLayoutAttributeTrailing,
    /// The width.
    NSLayoutAttributeWidth,
    /// The height.
    NSLayoutAttributeHeight,
    /// The middle across.
    NSLayoutAttributeCenterX,
    /// The middle down.
    NSLayoutAttributeCenterY,
    /// The baseline of the last line of text; the bottom of a view without text.
    NSLayoutAttributeLastBaseline,
    /// The old name of the last baseline.
    NSLayoutAttributeBaseline NS_SWIFT_UNAVAILABLE("Use 'lastBaseline' instead") = NSLayoutAttributeLastBaseline,
    /// The baseline of the first line of text; the top of a view without text.
    NSLayoutAttributeFirstBaseline API_AVAILABLE(macos(10.11), ios(8.0)),
    /// The left edge of the layout margins.
    NSLayoutAttributeLeftMargin API_AVAILABLE(ios(8.0)),
    /// The right edge of the layout margins.
    NSLayoutAttributeRightMargin API_AVAILABLE(ios(8.0)),
    /// The top edge of the layout margins.
    NSLayoutAttributeTopMargin API_AVAILABLE(ios(8.0)),
    /// The bottom edge of the layout margins.
    NSLayoutAttributeBottomMargin API_AVAILABLE(ios(8.0)),
    /// The leading edge of the layout margins.
    NSLayoutAttributeLeadingMargin API_AVAILABLE(ios(8.0)),
    /// The trailing edge of the layout margins.
    NSLayoutAttributeTrailingMargin API_AVAILABLE(ios(8.0)),
    /// The middle across, of the layout margins.
    NSLayoutAttributeCenterXWithinMargins API_AVAILABLE(ios(8.0)),
    /// The middle down, of the layout margins.
    NSLayoutAttributeCenterYWithinMargins API_AVAILABLE(ios(8.0)),
    /// No attribute: the second side of a constraint to a constant.
    NSLayoutAttributeNotAnAttribute = 0,
} NS_SWIFT_NAME(NSLayoutConstraint.Attribute) API_UNAVAILABLE(watchos);

/// Options of a visual format: which attribute to align the views it names
/// by, and which way a horizontal format runs.
typedef NS_OPTIONS(NSUInteger, NSLayoutFormatOptions) {
    /// Aligns the views by their left edges.
    NSLayoutFormatAlignAllLeft = (1 << NSLayoutAttributeLeft),
    /// Aligns the views by their right edges.
    NSLayoutFormatAlignAllRight = (1 << NSLayoutAttributeRight),
    /// Aligns the views by their top edges.
    NSLayoutFormatAlignAllTop = (1 << NSLayoutAttributeTop),
    /// Aligns the views by their bottom edges.
    NSLayoutFormatAlignAllBottom = (1 << NSLayoutAttributeBottom),
    /// Aligns the views by their leading edges.
    NSLayoutFormatAlignAllLeading = (1 << NSLayoutAttributeLeading),
    /// Aligns the views by their trailing edges.
    NSLayoutFormatAlignAllTrailing = (1 << NSLayoutAttributeTrailing),
    /// Aligns the views by their middles across.
    NSLayoutFormatAlignAllCenterX = (1 << NSLayoutAttributeCenterX),
    /// Aligns the views by their middles down.
    NSLayoutFormatAlignAllCenterY = (1 << NSLayoutAttributeCenterY),
    /// Aligns the views by their last baselines.
    NSLayoutFormatAlignAllLastBaseline = (1 << NSLayoutAttributeLastBaseline),
    /// Aligns the views by their first baselines.
    NSLayoutFormatAlignAllFirstBaseline API_AVAILABLE(macos(10.11), ios(8.0)) = (1 << NSLayoutAttributeFirstBaseline),
    /// The old name of aligning by last baselines.
    NSLayoutFormatAlignAllBaseline NS_SWIFT_UNAVAILABLE("Use 'alignAllLastBaseline' instead") = NSLayoutFormatAlignAllLastBaseline,
    /// The bits that choose alignments.
    NSLayoutFormatAlignmentMask = 0xFFFF,
    /// A horizontal format runs from the leading edge to the trailing edge.
    NSLayoutFormatDirectionLeadingToTrailing = 0 << 16,
    /// A horizontal format runs from left to right.
    NSLayoutFormatDirectionLeftToRight = 1 << 16,
    /// A horizontal format runs from right to left.
    NSLayoutFormatDirectionRightToLeft = 2 << 16,
    /// The bits that choose a direction.
    NSLayoutFormatDirectionMask = 0x3 << 16,
    /// Spaces run from edge to edge.
    NSLayoutFormatSpacingEdgeToEdge API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos) = 0 << 19,
    /// Spaces in a vertical format run from baseline to baseline.
    NSLayoutFormatSpacingBaselineToBaseline API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos) = 1 << 19,
    /// The bits that choose how spaces are measured.
    NSLayoutFormatSpacingMask API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos) = 0x1 << 19,
} NS_SWIFT_NAME(NSLayoutConstraint.FormatOptions) API_UNAVAILABLE(watchos);

/// A relation between attributes of two items (views or layout guides): the
/// first item's attribute, related to the second's times a multiplier plus a
/// constant, at a priority. An active constraint takes part in laying out the
/// views it names.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(macos(10.7), ios(6.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface NSLayoutConstraint : NSObject

/// Makes the constraints a visual format string stands for, such as `H:|-[a(100)]-[b]-|`. A format that cannot be
/// read raises `NSInvalidArgumentException`.
+ (NSArray<NSLayoutConstraint *> *)constraintsWithVisualFormat:(NSString *)format options:(NSLayoutFormatOptions)opts metrics:(nullable NSDictionary<NSString *, id> *)metrics views:(NSDictionary<NSString *, id> *)views API_AVAILABLE(macos(10.7), ios(6.0), tvos(9.0));

/// How firmly the constraint is held; required by default.
@property UILayoutPriority priority;
/// Whether the constraint is written when its views are archived.
@property BOOL shouldBeArchived;
/// The item on the left of the relation, not retained.
@property (nullable, readonly, assign) id firstItem;
/// The item on the right of the relation, not retained; nil for a constant.
@property (nullable, readonly, assign) id secondItem;
/// The first item's attribute.
@property (readonly) NSLayoutAttribute firstAttribute;
/// The second item's attribute; none for a constant.
@property (readonly) NSLayoutAttribute secondAttribute;
/// The anchor of the first item.
@property (readonly, copy) NSLayoutAnchor *firstAnchor API_AVAILABLE(macos(10.12), ios(10.0)) API_UNAVAILABLE(watchos);
/// The anchor of the second item; nil for a constant.
@property (readonly, copy, nullable) NSLayoutAnchor *secondAnchor API_AVAILABLE(macos(10.12), ios(10.0)) API_UNAVAILABLE(watchos);
/// Equal, at most or at least.
@property (readonly) NSLayoutRelation relation;
/// The factor on the second attribute.
@property (readonly) CGFloat multiplier;
/// The amount added; changing it lays the views out again.
@property CGFloat constant;
/// Whether the constraint is in force. Activating it adds it to the nearest view that holds all its items;
/// deactivating takes it out.
@property (getter=isActive) BOOL active API_AVAILABLE(macos(10.10), ios(8.0));

/// A name of the app's choosing, for finding the constraint while debugging.
@property (nullable, copy) NSString *identifier API_AVAILABLE(macos(10.7), ios(7.0));

/// Activates each constraint.
+ (void)activateConstraints:(NSArray<NSLayoutConstraint *> *)constraints API_AVAILABLE(macos(10.10), ios(8.0));
/// Deactivates each constraint.
+ (void)deactivateConstraints:(NSArray<NSLayoutConstraint *> *)constraints API_AVAILABLE(macos(10.10), ios(8.0));

/// Makes a constraint from its parts, with attribute and relation numbers. For the framework's own use.
- (instancetype)initWithFirstItem:(nullable id)item1 attribute:(NSInteger)attr1 relation:(NSInteger)relation secondItem:(nullable id)item2 attribute:(NSInteger)attr2 multiplier:(CGFloat)multiplier constant:(CGFloat)c NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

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

/// The factory method of constraints.
@interface NSLayoutConstraint (UIKitConstraintFactory)
/// Makes one constraint from its parts.
+ (instancetype)constraintWithItem:(id)view1 attribute:(NSLayoutAttribute)attr1 relatedBy:(NSLayoutRelation)relation toItem:(nullable id)view2 attribute:(NSLayoutAttribute)attr2 multiplier:(CGFloat)multiplier constant:(CGFloat)c API_AVAILABLE(macos(10.7), ios(6.0), tvos(9.0));
@end

/// A dictionary of the values by the names in a comma-separated list, for the
/// visual format's views. NSDictionaryOfVariableBindings passes the names of
/// its arguments as the list and ends the values with nil.
extern NSDictionary<NSString *, id> *_NSDictionaryOfVariableBindings(NSString *commaSeparatedKeysString, id _Nullable firstValue, ...) API_AVAILABLE(ios(6.0));

/// A dictionary of the variables named, by their names.
#define NSDictionaryOfVariableBindings(...) _NSDictionaryOfVariableBindings(@"" # __VA_ARGS__, __VA_ARGS__, nil)

NS_ASSUME_NONNULL_END
