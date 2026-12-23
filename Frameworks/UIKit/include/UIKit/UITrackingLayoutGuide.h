#import <Foundation/Foundation.h>
#import <UIKit/UIGeometry.h>
#import <UIKit/NSLayoutAnchor.h>

NS_ASSUME_NONNULL_BEGIN

@class NSLayoutConstraint;

/// A layout guide that a framework moves, with sets of constraints to switch
/// on and off as it comes near an edge of its view or goes away from one.
/// This guide keeps the sets; nothing here moves a plain tracking guide, so
/// it switches none of them.
API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UITrackingLayoutGuide : UILayoutGuide

/// Keeps constraints to be active while the guide is near the edges; nil or
/// an empty array deactivates the edges' set and stops tracking it.
- (void)setConstraints:(nullable NSArray<NSLayoutConstraint *> *)trackingConstraints
    activeWhenNearEdge:(NSDirectionalRectEdge)edge NS_SWIFT_NAME(setConstraints(_:activeWhenNearEdge:));
/// The constraints kept for being near exactly these edges.
- (NSArray<NSLayoutConstraint *> *)constraintsActiveWhenNearEdge:(NSDirectionalRectEdge)edge NS_SWIFT_NAME(constraints(activeWhenNearEdge:));

/// Keeps constraints to be active while the guide is away from the edges;
/// nil or an empty array stops tracking the edges' set.
- (void)setConstraints:(nullable NSArray<NSLayoutConstraint *> *)trackingConstraints
    activeWhenAwayFromEdge:(NSDirectionalRectEdge)edge NS_SWIFT_NAME(setConstraints(_:activeWhenAwayFrom:));
/// The constraints kept for being away from exactly these edges.
- (NSArray<NSLayoutConstraint *> *)constraintsActiveWhenAwayFromEdge:(NSDirectionalRectEdge)edge NS_SWIFT_NAME(constraints(activeWhenAwayFrom:));

/// Stops tracking every set, leaving each constraint as it is.
- (void)removeAllTrackedConstraints;

@end

NS_ASSUME_NONNULL_END
