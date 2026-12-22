#pragma once
#include <os/availability.h>
#import <MapKit/MKMapItem.h>
#import <AppKit/NSViewController.h>

@class MKMapItemDetailViewController;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos)
@protocol MKMapItemDetailViewControllerDelegate <NSObject>
- (void)mapItemDetailViewControllerDidFinish:(nonnull MKMapItemDetailViewController *)detailViewController;
@end

API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos)
@interface MKMapItemDetailViewController : NSViewController
@property (nonatomic, strong, nullable) MKMapItem *mapItem;
@property (nonatomic, weak, nullable) id<MKMapItemDetailViewControllerDelegate> delegate;
- (nonnull instancetype)initWithMapItem:(nullable MKMapItem *)mapItem displaysMap:(BOOL)displaysMap;
- (nonnull instancetype)initWithMapItem:(nullable MKMapItem *)mapItem;
@end

#ifdef __cplusplus
}
#endif
