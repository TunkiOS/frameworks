#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

@class MKLookAroundScene;
@class MKPointOfInterestFilter;
@protocol MKLookAroundViewControllerDelegate;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MKLookAroundBadgePosition : NSInteger;
typedef enum MKLookAroundBadgePosition MKLookAroundBadgePosition;

/// Where the sign for such views is.
enum API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(watchos, tvos) MKLookAroundBadgePosition : NSInteger {
    /// At the top, where lines start.
    MKLookAroundBadgePositionTopLeading = 0,
    /// At the top, where lines end.
    MKLookAroundBadgePositionTopTrailing,
    /// At the bottom, where lines end.
    MKLookAroundBadgePositionBottomTrailing
};

/// Shows photographs of a street to look around in.
API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(watchos, tvos)
@interface MKLookAroundViewController : _MKViewController <NSSecureCoding, NSCoding>
/// Makes one for photographs.
- (nonnull instancetype)initWithScene:(nonnull MKLookAroundScene *)scene __attribute__((objc_designated_initializer));
/// Makes one from a nib.
- (nonnull instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil __attribute__((objc_designated_initializer));
/// Reads one from an archive.
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder __attribute__((objc_designated_initializer));
/// Follows it.
@property (nonatomic, weak, nullable) id<MKLookAroundViewControllerDelegate> delegate;
/// The photographs.
@property (copy, nonatomic, nullable) MKLookAroundScene *scene;
/// Whether the user can go along the street.
@property (getter=isNavigationEnabled, assign, nonatomic) BOOL navigationEnabled;
/// Whether names of streets are shown.
@property (assign, nonatomic) BOOL showsRoadLabels;
/// Which points of interest to show or find, or nil for all.
@property (copy, nonatomic, nullable) MKPointOfInterestFilter *pointOfInterestFilter;
/// Where the sign is.
@property (assign, nonatomic) MKLookAroundBadgePosition badgePosition;
@end

/// Follows a view of a street.
API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(tvos, watchos)
@protocol MKLookAroundViewControllerDelegate <NSObject>
@optional
/// Other photographs are about to be shown.
- (void)lookAroundViewControllerWillUpdateScene:(nonnull MKLookAroundViewController *)viewController;
/// Other photographs are shown.
- (void)lookAroundViewControllerDidUpdateScene:(nonnull MKLookAroundViewController *)viewController;
/// It is about to fill the screen.
- (void)lookAroundViewControllerWillPresentFullScreen:(nonnull MKLookAroundViewController *)viewController;
/// It fills the screen.
- (void)lookAroundViewControllerDidPresentFullScreen:(nonnull MKLookAroundViewController *)viewController;
/// It is about to leave the full screen.
- (void)lookAroundViewControllerWillDismissFullScreen:(nonnull MKLookAroundViewController *)viewController;
/// It has left the full screen.
- (void)lookAroundViewControllerDidDismissFullScreen:(nonnull MKLookAroundViewController *)viewController;
@end

#ifdef __cplusplus
}
#endif
