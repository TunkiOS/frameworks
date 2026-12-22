#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>

@class MKLookAroundScene;
@class MKPointOfInterestFilter;
@protocol MKLookAroundViewControllerDelegate;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MKLookAroundBadgePosition : NSInteger;
typedef enum MKLookAroundBadgePosition MKLookAroundBadgePosition;

enum API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(watchos, tvos) MKLookAroundBadgePosition : NSInteger {
    MKLookAroundBadgePositionTopLeading = 0,
    MKLookAroundBadgePositionTopTrailing,
    MKLookAroundBadgePositionBottomTrailing
};

API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(watchos, tvos)
@interface MKLookAroundViewController : NSViewController <NSSecureCoding, NSCoding>
- (nonnull instancetype)initWithScene:(nonnull MKLookAroundScene *)scene __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder __attribute__((objc_designated_initializer));
@property (nonatomic, weak, nullable) id<MKLookAroundViewControllerDelegate> delegate;
@property (copy, nonatomic, nullable) MKLookAroundScene *scene;
@property (getter=isNavigationEnabled, assign, nonatomic) BOOL navigationEnabled;
@property (assign, nonatomic) BOOL showsRoadLabels;
@property (copy, nonatomic, nullable) MKPointOfInterestFilter *pointOfInterestFilter;
@property (assign, nonatomic) MKLookAroundBadgePosition badgePosition;
@end

API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(tvos, watchos)
@protocol MKLookAroundViewControllerDelegate <NSObject>
@optional
- (void)lookAroundViewControllerWillUpdateScene:(nonnull MKLookAroundViewController *)viewController;
- (void)lookAroundViewControllerDidUpdateScene:(nonnull MKLookAroundViewController *)viewController;
- (void)lookAroundViewControllerWillPresentFullScreen:(nonnull MKLookAroundViewController *)viewController;
- (void)lookAroundViewControllerDidPresentFullScreen:(nonnull MKLookAroundViewController *)viewController;
- (void)lookAroundViewControllerWillDismissFullScreen:(nonnull MKLookAroundViewController *)viewController;
- (void)lookAroundViewControllerDidDismissFullScreen:(nonnull MKLookAroundViewController *)viewController;
@end

#ifdef __cplusplus
}
#endif
