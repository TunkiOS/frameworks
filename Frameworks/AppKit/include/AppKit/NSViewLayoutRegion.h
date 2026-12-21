#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSView.h>

NS_ASSUME_NONNULL_BEGIN

/// A part of a view that content may be laid out in: the safe area or the margins, optionally
/// kept clear of rounded corners along one axis.
API_AVAILABLE(macos(26.0)) NS_REFINED_FOR_SWIFT
@interface NSViewLayoutRegion : NSObject
/// The view's safe area, kept clear of rounded corners along the axis given.
+ (NSViewLayoutRegion *)safeAreaLayoutRegionWithCornerAdaptation:(NSViewLayoutRegionAdaptivityAxis)adaptivityAxis;
/// The view's margins, kept clear of rounded corners along the axis given.
+ (NSViewLayoutRegion *)marginsLayoutRegionWithCornerAdaptation:(NSViewLayoutRegionAdaptivityAxis)adaptivityAxis;
+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
@end

@interface NSView (LayoutRegions)
/// A layout guide that follows the region, owned by the view.
- (NSLayoutGuide *)layoutGuideForLayoutRegion:(NSViewLayoutRegion *)layoutRegion NS_REFINED_FOR_SWIFT API_AVAILABLE(macos(26.0));
/// How far the region is inset from each edge of the view's bounds.
- (NSEdgeInsets)edgeInsetsForLayoutRegion:(NSViewLayoutRegion *)layoutRegion NS_REFINED_FOR_SWIFT API_AVAILABLE(macos(26.0));
/// The region, in the view's coordinates.
- (NSRect)rectForLayoutRegion:(NSViewLayoutRegion *)layoutRegion NS_REFINED_FOR_SWIFT API_AVAILABLE(macos(26.0));
@end

NS_ASSUME_NONNULL_END
