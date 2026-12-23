#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIGeometry.h>
#import <UIKit/UIEdgeInsets.h>
#import <UIKit/UIView.h>

NS_ASSUME_NONNULL_BEGIN

@class UILayoutGuide;

/// The axis along which a region moves away from a window's rounded
/// corners.
typedef NS_ENUM(NSUInteger, UIViewLayoutRegionAdaptivityAxis) {
    /// The region keeps to its insets.
    UIViewLayoutRegionAdaptivityAxisNone,
    /// The region narrows to clear the corners.
    UIViewLayoutRegionAdaptivityAxisHorizontal,
    /// The region shortens to clear the corners.
    UIViewLayoutRegionAdaptivityAxisVertical,
} API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;

/// A part of a view that layout can follow: its safe area, margins or
/// readable content, or a bar's strip along one edge. Regions that ask for
/// the same thing are equal.
API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT
@interface UIViewLayoutRegion : NSObject

/// The safe area, adapted to the corners along an axis.
+ (UIViewLayoutRegion *)safeAreaLayoutRegionWithCornerAdaptation:(UIViewLayoutRegionAdaptivityAxis)adaptivityAxis;
/// The layout margins, adapted to the corners along an axis.
+ (UIViewLayoutRegion *)marginsLayoutRegionWithCornerAdaptation:(UIViewLayoutRegionAdaptivityAxis)adaptivityAxis;
/// The readable content area, adapted to the corners along an axis.
+ (UIViewLayoutRegion *)readableContentLayoutRegionWithCornerAdaptation:(UIViewLayoutRegionAdaptivityAxis)adaptivityAxis;

/// A strip of a given depth inside the safe area, along one edge.
+ (UIViewLayoutRegion *)layoutRegionForBarOnEdge:(UIRectEdge)edge extent:(CGFloat)extent API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos);
/// A strip of a given depth inside the safe area, along a leading,
/// trailing, top or bottom edge.
+ (UIViewLayoutRegion *)layoutRegionForBarOnDirectionalEdge:(NSDirectionalRectEdge)edge extent:(CGFloat)extent API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos);
/// A bar's strip as deep as a toolbar, along one edge.
+ (UIViewLayoutRegion *)layoutRegionForBarOnEdge:(UIRectEdge)edge
    API_AVAILABLE(ios(27.2), tvos(27.2), visionos(27.2)) API_UNAVAILABLE(watchos)
    NS_REFINED_FOR_SWIFT NS_SWIFT_NAME(__layoutRegionForBar(onEdge:));
/// A bar's strip as deep as a toolbar, along a directional edge.
+ (UIViewLayoutRegion *)layoutRegionForBarOnDirectionalEdge:(NSDirectionalRectEdge)edge
    API_AVAILABLE(ios(27.2), tvos(27.2), visionos(27.2)) API_UNAVAILABLE(watchos)
    NS_REFINED_FOR_SWIFT NS_SWIFT_NAME(__layoutRegionForBar(onDirectionalEdge:));

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

/// What the region follows: 0 the safe area, 1 the margins, 2 the readable
/// content, 3 a bar. For the framework's own use.
@property (nonatomic, readonly) NSInteger _compatArea;
/// The corner adaptation axis. For the framework's own use.
@property (nonatomic, readonly) UIViewLayoutRegionAdaptivityAxis _compatAxis;
/// A bar's edge, a `UIRectEdge` or, if `_compatDirectional`, an
/// `NSDirectionalRectEdge`. For the framework's own use.
@property (nonatomic, readonly) NSUInteger _compatEdge;
/// Whether a bar's edge is directional. For the framework's own use.
@property (nonatomic, readonly) BOOL _compatDirectional;
/// A bar's depth. For the framework's own use.
@property (nonatomic, readonly) CGFloat _compatExtent;

@end

/// Guides and insets for a view's layout regions.
API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
@interface UIView (LayoutRegions)
/// A guide that follows the region, made the first time it is asked for and
/// kept among the view's guides.
- (UILayoutGuide *)layoutGuideForLayoutRegion:(UIViewLayoutRegion *)layoutRegion NS_REFINED_FOR_SWIFT;
/// The region's insets from the view's bounds.
- (UIEdgeInsets)edgeInsetsForLayoutRegion:(UIViewLayoutRegion *)layoutRegion NS_REFINED_FOR_SWIFT;
/// The region's insets, with leading and trailing in the view's layout
/// direction.
- (NSDirectionalEdgeInsets)directionalEdgeInsetsForLayoutRegion:(UIViewLayoutRegion *)layoutRegion NS_REFINED_FOR_SWIFT;
@end

NS_ASSUME_NONNULL_END
