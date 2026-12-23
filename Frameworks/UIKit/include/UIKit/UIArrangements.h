#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIGeometry.h>
#import <UIKit/UIViewController.h>

NS_ASSUME_NONNULL_BEGIN

/// Where a child sits in an arrangement view controller.
typedef NS_ENUM(NSInteger, UIArrangementViewControllerViewPlacement) {
    /// No place: the controller is not in the arrangement.
    UIArrangementViewControllerViewPlacementNone,
    /// The main place.
    UIArrangementViewControllerViewPlacementPrimary,
    /// The second place, beside or over the main one.
    UIArrangementViewControllerViewPlacementSecondary
} NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos);

/// How one place of an arrangement is shown.
API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT
@interface UIArrangementViewState : NSObject <NSCopying>
/// The place's stacking order: higher is in front.
@property (nonatomic, readonly) NSInteger zIndex;
/// The axis along which a split arrangement divides the place from the other.
@property (nonatomic, readonly) UIAxis splitAxis;
/// Whether the place is not shown.
@property (nonatomic, readonly, getter=isHidden) BOOL hidden;
- (instancetype)init NS_UNAVAILABLE;
@end

/// A way to lay out the places of an arrangement view controller.
API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT
@interface UIArrangement : NSObject <NSCopying>
- (instancetype)init NS_UNAVAILABLE;
@end

/// A size for a place in a split arrangement.
API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT
@interface UISplitArrangementDimension : NSObject <NSCopying>
/// A size the arrangement chooses: an equal share of what is left.
+ (instancetype)automaticDimension NS_SWIFT_NAME(automatic());
/// The size the place's view asks for.
+ (instancetype)intrinsicDimension NS_SWIFT_NAME(intrinsic());
/// A fraction of the container.
+ (instancetype)fractionalDimension:(CGFloat)fraction NS_SWIFT_NAME(fractional(_:));
/// A size in points.
+ (instancetype)absoluteDimension:(CGFloat)absoluteValue NS_SWIFT_NAME(absolute(_:));
- (instancetype)init NS_UNAVAILABLE;
@end

/// The smallest, preferred and largest sizes of a place in a split arrangement.
API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT
@interface UISplitArrangementDimensionRange : NSObject <NSCopying>
/// The smallest size; automatic until set.
@property (nonatomic, copy) UISplitArrangementDimension *minimum;
/// The size wanted; automatic until set.
@property (nonatomic, copy) UISplitArrangementDimension *preferred;
/// The largest size; automatic until set.
@property (nonatomic, copy) UISplitArrangementDimension *maximum;
/// A range that is automatic throughout.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
@end

/// How a split arrangement sizes one place.
API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT
@interface UISplitArrangementViewProperties : NSObject <NSCopying>
/// The range of widths.
@property (nonatomic, copy) UISplitArrangementDimensionRange *width;
/// The range of heights.
@property (nonatomic, copy) UISplitArrangementDimensionRange *height;
/// Which place gives way first when there is not room: the lower priority does.
@property (nonatomic) CGFloat layoutPriority;
/// Properties with automatic ranges and no priority.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
@end

/// An arrangement that puts its places side by side.
API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT
@interface UISplitArrangement : UIArrangement
/// A split arrangement, divided horizontally.
+ (instancetype)splitArrangement NS_SWIFT_NAME(splitArrangement());
/// The axes the places may be divided along.
@property (nonatomic) UIAxis axes;
/// The properties of a place that was given none.
@property (nonatomic, copy, readonly) UISplitArrangementViewProperties *defaultViewProperties;
/// Sets how a place is sized.
- (void)setViewProperties:(UISplitArrangementViewProperties *)viewProperties forPlacement:(UIArrangementViewControllerViewPlacement)placement;
- (instancetype)init NS_UNAVAILABLE;
@end

/// How an overlay arrangement shows one place.
API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT
@interface UIOverlayArrangementViewProperties : NSObject <NSCopying>
/// The edge the place takes when the places are shown side by side.
@property (nonatomic) NSDirectionalRectEdge edge;
/// Properties with the leading edge.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
@end

/// An arrangement that lays the second place over the first.
API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT
@interface UIOverlayArrangement : UIArrangement
/// An overlay arrangement, along the horizontal axis.
+ (instancetype)overlayArrangement NS_SWIFT_NAME(overlayArrangement());
/// The axes along which the places may be set side by side.
@property (nonatomic) UIAxis axes;
/// The properties of a place that was given none.
@property (nonatomic, copy, readonly) UIOverlayArrangementViewProperties *defaultViewProperties;
/// Sets how a place is shown.
- (void)setViewProperties:(UIOverlayArrangementViewProperties *)viewProperties forPlacement:(UIArrangementViewControllerViewPlacement)placement;
- (instancetype)init NS_UNAVAILABLE;
@end

/// A container that shows a primary and a secondary child through an arrangement.
API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos)
@interface UIArrangementViewController : UIViewController
/// An empty container, with a split arrangement.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Changes the arrangement, laying the places out again.
- (void)updateArrangement:(UIArrangement *)arrangement animated:(BOOL)animated NS_REFINED_FOR_SWIFT;
/// Changes the arrangement without animation.
- (void)updateArrangement:(UIArrangement *)arrangement NS_REFINED_FOR_SWIFT;
/// How a place is shown, or nil for the none place.
- (nullable UIArrangementViewState *)stateForPlacement:(UIArrangementViewControllerViewPlacement)placement NS_REFINED_FOR_SWIFT;
/// The child in a place.
- (nullable UIViewController *)viewControllerForPlacement:(UIArrangementViewControllerViewPlacement)placement NS_REFINED_FOR_SWIFT;
/// The place of a child set with a place, else none.
- (UIArrangementViewControllerViewPlacement)placementForViewController:(UIViewController *)viewController NS_REFINED_FOR_SWIFT;
/// Puts a child in a place, replacing the one there; nil empties the place.
- (void)setViewController:(nullable UIViewController *)viewController forPlacement:(UIArrangementViewControllerViewPlacement)placement animated:(BOOL)animated NS_REFINED_FOR_SWIFT;
/// Puts a child in a place without animation.
- (void)setViewController:(nullable UIViewController *)viewController forPlacement:(UIArrangementViewControllerViewPlacement)placement NS_REFINED_FOR_SWIFT;
@end

/// Finding the arrangement a controller is in.
@interface UIViewController (UIArrangementViewController)
/// The closest arrangement view controller among the controller's parents.
@property (nonatomic, readonly, nullable) UIArrangementViewController *arrangementViewController API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos);
@end

NS_ASSUME_NONNULL_END
