#pragma once
#include <os/availability.h>
#import <MapKit/MKMapItem.h>
#import <AppKit/NSViewController.h>

@class MKMapItemDetailViewController;

#ifdef __cplusplus
extern "C" {
#endif

/// Follows the view of a place.
API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos)
@protocol MKMapItemDetailViewControllerDelegate <NSObject>
/// The user has seen enough.
- (void)mapItemDetailViewControllerDidFinish:(nonnull MKMapItemDetailViewController *)detailViewController;
@end

/// Shows what there is to know of a place.
API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos)
@interface MKMapItemDetailViewController : NSViewController
/// The place.
@property (nonatomic, strong, nullable) MKMapItem *mapItem;
/// Follows it.
@property (nonatomic, weak, nullable) id<MKMapItemDetailViewControllerDelegate> delegate;
/// Makes one for a place, with or without a small map.
- (nonnull instancetype)initWithMapItem:(nullable MKMapItem *)mapItem displaysMap:(BOOL)displaysMap;
/// Makes one for a place.
- (nonnull instancetype)initWithMapItem:(nullable MKMapItem *)mapItem;
@end

#ifdef __cplusplus
}
#endif
