#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKMapItemIdentifier.h>
#import <MapKit/MKPlacemark.h>
#import <MapKit/MKPointOfInterestCategory.h>
#import <MapKit/MKAddress.h>
#import <MapKit/MKAddressRepresentations.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9), tvos(9.2))
@interface MKMapItem : NSObject
@property (readonly, nonatomic, nullable) MKMapItemIdentifier *identifier API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
@property (readonly, nonatomic) NSSet<MKMapItemIdentifier *> * _Nonnull alternateIdentifiers API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
@property (readonly, nonatomic) MKPlacemark * _Nonnull placemark API_DEPRECATED("No longer supported.", ios(6.0, 26.0), macos(10.9, 26.0), tvos(9.2, 26.0), watchos(2.0, 26.0), visionos(1.0, 26.0));
@property (readonly, nonatomic) BOOL isCurrentLocation;
@property (readonly, nonatomic) CLLocation * _Nonnull location API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@property (readonly, nonatomic, nullable) MKAddress *address API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@property (readonly, nonatomic, nullable) MKAddressRepresentations *addressRepresentations API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@property (copy, nonatomic, nullable) NSString *name;
@property (copy, nonatomic, nullable) NSString *phoneNumber;
@property (nonatomic, strong, nullable) NSURL *url;
@property (copy, nonatomic, nullable) NSTimeZone *timeZone API_AVAILABLE(macos(10.11));
@property (copy, nonatomic, nullable) MKPointOfInterestCategory pointOfInterestCategory API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
+ (nonnull MKMapItem *)mapItemForCurrentLocation;
- (nonnull instancetype)initWithPlacemark:(nonnull MKPlacemark *)placemark API_DEPRECATED("No longer supported.", ios(6.0, 26.0), visionos(1.0, 26.0), tvos(9.2, 26.0), macos(10.9, 26.0), watchos(2.0, 26.0));
- (nonnull instancetype)initWithLocation:(nonnull CLLocation *)location address:(nullable MKAddress *)address API_AVAILABLE(ios(26.0), visionos(26.0), tvos(26.0), macos(26.0), watchos(26.0));
- (BOOL)openInMapsWithLaunchOptions:(nullable NSDictionary<NSString *,id> *)launchOptions API_UNAVAILABLE(tvos);
+ (BOOL)openMapsWithItems:(nonnull NSArray<MKMapItem *> *)mapItems launchOptions:(nullable NSDictionary<NSString *,id> *)launchOptions API_UNAVAILABLE(tvos);
- (void)openInMapsWithLaunchOptions:(nullable NSDictionary<NSString *,id> *)launchOptions completionHandler:(void (^ _Nullable)(BOOL))completion API_AVAILABLE(macos(14.4)) API_UNAVAILABLE(ios, watchos, tvos);
+ (void)openMapsWithItems:(nonnull NSArray<MKMapItem *> *)mapItems launchOptions:(nullable NSDictionary<NSString *,id> *)launchOptions completionHandler:(void (^ _Nullable)(BOOL))completion API_AVAILABLE(macos(14.4)) API_UNAVAILABLE(ios, watchos, tvos);
@end

__attribute__((visibility("default"))) extern NSString *const MKLaunchOptionsDirectionsModeKey API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(tvos);
__attribute__((visibility("default"))) extern NSString *const MKLaunchOptionsMapTypeKey API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(tvos, watchos);
__attribute__((visibility("default"))) extern NSString *const MKLaunchOptionsShowsTrafficKey API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(tvos, watchos);
__attribute__((visibility("default"))) extern NSString *const MKLaunchOptionsDirectionsModeDefault API_AVAILABLE(macos(10.12), watchos(3.0)) API_UNAVAILABLE(tvos);
__attribute__((visibility("default"))) extern NSString *const MKLaunchOptionsDirectionsModeDriving API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(tvos);
__attribute__((visibility("default"))) extern NSString *const MKLaunchOptionsDirectionsModeWalking API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(tvos);
__attribute__((visibility("default"))) extern NSString *const MKLaunchOptionsDirectionsModeTransit API_AVAILABLE(macos(10.11)) API_UNAVAILABLE(tvos);
__attribute__((visibility("default"))) extern NSString *const MKLaunchOptionsDirectionsModeCycling API_AVAILABLE(ios(14.0), macos(11.0), watchos(7.0), visionos(1.0)) API_UNAVAILABLE(tvos);
__attribute__((visibility("default"))) extern NSString *const MKLaunchOptionsMapCenterKey API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(tvos);
__attribute__((visibility("default"))) extern NSString *const MKLaunchOptionsMapSpanKey API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(tvos);
__attribute__((visibility("default"))) extern NSString *const MKLaunchOptionsCameraKey API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(tvos);

@interface MKMapItem(MKMapItemSerialization) <NSSecureCoding>
@end

__attribute__((visibility("default"))) extern NSString *const MKMapItemTypeIdentifier API_AVAILABLE(macos(10.13));

#ifdef __cplusplus
}
#endif
