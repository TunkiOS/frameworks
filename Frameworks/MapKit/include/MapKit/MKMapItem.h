#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKMapItemIdentifier.h>
#import <MapKit/MKPlacemark.h>
#import <MapKit/MKPointOfInterestCategory.h>
#import <MapKit/MKAddress.h>
#import <MapKit/MKAddressRepresentations.h>

@class UIScene;

#ifdef __cplusplus
extern "C" {
#endif

/// Something at a place, such as a shop.
__attribute__((visibility("default"))) API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.2))
@interface MKMapItem : NSObject
/// What tells it from others.
@property (readonly, nonatomic, nullable) MKMapItemIdentifier *identifier API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
/// Other identifiers of the same.
@property (readonly, nonatomic) NSSet<MKMapItemIdentifier *> * _Nonnull alternateIdentifiers API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
/// Where it is, the older way.
@property (readonly, nonatomic) MKPlacemark * _Nonnull placemark API_DEPRECATED("No longer supported.", ios(6.0, 26.0), macos(10.9, 26.0), tvos(9.2, 26.0), watchos(2.0, 26.0), visionos(1.0, 26.0));
/// Whether it stands for where the user is.
@property (readonly, nonatomic) BOOL isCurrentLocation;
/// Where it is.
@property (readonly, nonatomic) CLLocation * _Nonnull location API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Its address.
@property (readonly, nonatomic, nullable) MKAddress *address API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Its address in several ways.
@property (readonly, nonatomic, nullable) MKAddressRepresentations *addressRepresentations API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Its name.
@property (copy, nonatomic, nullable) NSString *name;
/// Its phone number.
@property (copy, nonatomic, nullable) NSString *phoneNumber;
/// Its web page.
@property (nonatomic, strong, nullable) NSURL *url;
/// The time zone there.
@property (copy, nonatomic, nullable) NSTimeZone *timeZone API_AVAILABLE(ios(9.0), macos(10.11));
/// What kind of place it is.
@property (copy, nonatomic, nullable) MKPointOfInterestCategory pointOfInterestCategory API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// Makes one that stands for where the user is.
+ (nonnull MKMapItem *)mapItemForCurrentLocation;
/// Makes one for a place, the older way.
- (nonnull instancetype)initWithPlacemark:(nonnull MKPlacemark *)placemark API_DEPRECATED("No longer supported.", ios(6.0, 26.0), visionos(1.0, 26.0), tvos(9.2, 26.0), macos(10.9, 26.0), watchos(2.0, 26.0));
/// Makes one for a place.
- (nonnull instancetype)initWithLocation:(nonnull CLLocation *)location address:(nullable MKAddress *)address API_AVAILABLE(ios(26.0), visionos(26.0), tvos(26.0), macos(26.0), watchos(26.0));
/// Shows it in Maps, and returns whether that worked.
- (BOOL)openInMapsWithLaunchOptions:(nullable NSDictionary<NSString *,id> *)launchOptions API_UNAVAILABLE(tvos);
/// Shows several in Maps, and returns whether that worked.
+ (BOOL)openMapsWithItems:(nonnull NSArray<MKMapItem *> *)mapItems launchOptions:(nullable NSDictionary<NSString *,id> *)launchOptions API_UNAVAILABLE(tvos);
#if TARGET_OS_OSX
/// Shows it in Maps, and calls a handler.
- (void)openInMapsWithLaunchOptions:(nullable NSDictionary<NSString *,id> *)launchOptions completionHandler:(void (^ _Nullable)(BOOL))completion API_AVAILABLE(macos(14.4)) API_UNAVAILABLE(ios, watchos, tvos);
/// Shows several in Maps, and calls a handler.
+ (void)openMapsWithItems:(nonnull NSArray<MKMapItem *> *)mapItems launchOptions:(nullable NSDictionary<NSString *,id> *)launchOptions completionHandler:(void (^ _Nullable)(BOOL))completion API_AVAILABLE(macos(14.4)) API_UNAVAILABLE(ios, watchos, tvos);
#else
/// Opens the item in a maps app from a scene, and says later whether it could.
- (void)openInMapsWithLaunchOptions:(nullable NSDictionary<NSString *,id> *)launchOptions fromScene:(nullable UIScene *)scene completionHandler:(void (^ _Nullable)(BOOL))completion API_AVAILABLE(ios(13.2)) API_UNAVAILABLE(watchos, tvos, macos);
/// Opens items in a maps app from a scene, and says later whether it could.
+ (void)openMapsWithItems:(nonnull NSArray<MKMapItem *> *)mapItems launchOptions:(nullable NSDictionary<NSString *,id> *)launchOptions fromScene:(nullable UIScene *)scene completionHandler:(void (^ _Nullable)(BOOL))completion API_AVAILABLE(ios(13.2)) API_UNAVAILABLE(watchos, tvos, macos);
#endif
@end

/// How to get there.
__attribute__((visibility("default"))) extern NSString *const MKLaunchOptionsDirectionsModeKey API_AVAILABLE(ios(6.0), macos(10.9)) API_UNAVAILABLE(tvos);
/// What the map looks like, as a number.
__attribute__((visibility("default"))) extern NSString *const MKLaunchOptionsMapTypeKey API_AVAILABLE(ios(6.0), macos(10.9)) API_UNAVAILABLE(tvos, watchos);
/// Whether to show how the traffic is.
__attribute__((visibility("default"))) extern NSString *const MKLaunchOptionsShowsTrafficKey API_AVAILABLE(ios(6.0), macos(10.9)) API_UNAVAILABLE(tvos, watchos);
/// The way the user likes.
__attribute__((visibility("default"))) extern NSString *const MKLaunchOptionsDirectionsModeDefault API_AVAILABLE(ios(10.0), macos(10.12), watchos(3.0)) API_UNAVAILABLE(tvos);
/// By car.
__attribute__((visibility("default"))) extern NSString *const MKLaunchOptionsDirectionsModeDriving API_AVAILABLE(ios(6.0), macos(10.9)) API_UNAVAILABLE(tvos);
/// On foot.
__attribute__((visibility("default"))) extern NSString *const MKLaunchOptionsDirectionsModeWalking API_AVAILABLE(ios(6.0), macos(10.9)) API_UNAVAILABLE(tvos);
/// By bus or train.
__attribute__((visibility("default"))) extern NSString *const MKLaunchOptionsDirectionsModeTransit API_AVAILABLE(ios(9.0), macos(10.11)) API_UNAVAILABLE(tvos);
/// By bicycle.
__attribute__((visibility("default"))) extern NSString *const MKLaunchOptionsDirectionsModeCycling API_AVAILABLE(ios(14.0), macos(11.0), watchos(7.0), visionos(1.0)) API_UNAVAILABLE(tvos);
/// The middle of the map.
__attribute__((visibility("default"))) extern NSString *const MKLaunchOptionsMapCenterKey API_AVAILABLE(ios(6.0), macos(10.9)) API_UNAVAILABLE(tvos);
/// How much of the map to show.
__attribute__((visibility("default"))) extern NSString *const MKLaunchOptionsMapSpanKey API_AVAILABLE(ios(6.0), macos(10.9)) API_UNAVAILABLE(tvos);
/// Where to look at the map from.
__attribute__((visibility("default"))) extern NSString *const MKLaunchOptionsCameraKey API_AVAILABLE(ios(7.1), macos(10.10)) API_UNAVAILABLE(tvos);

/// They can be sent to other programs.
@interface MKMapItem(MKMapItemSerialization) <NSSecureCoding>
@end

/// The type of a place that is sent to another program.
__attribute__((visibility("default"))) extern NSString *const MKMapItemTypeIdentifier API_AVAILABLE(ios(11.0), macos(10.13));

#if !TARGET_OS_OSX
/// Items can be dragged and dropped, and copied and pasted.
@interface MKMapItem (MKMapItemDragAndDropSupport) <NSItemProviderReading, NSItemProviderWriting>
@end
#endif

#ifdef __cplusplus
}
#endif
