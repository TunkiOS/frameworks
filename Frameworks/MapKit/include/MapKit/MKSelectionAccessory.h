#pragma once
#include <os/availability.h>
#import <AppKit/NSViewController.h>

@class MKMapItemDetailSelectionAccessoryPresentationStyle;

#ifdef __cplusplus
extern "C" {
#endif

/// What is shown of something that is selected.
API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos)
@interface MKSelectionAccessory : NSObject
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Shows what there is to know of a place.
+ (nonnull MKSelectionAccessory *)mapItemDetailWithPresentationStyle:(nonnull MKMapItemDetailSelectionAccessoryPresentationStyle *)presentationStyle __attribute__((swift_name("mapItemDetail(_:)")));
@end

enum __attribute__((enum_extensibility(open))) MKMapItemDetailSelectionAccessoryCalloutStyle : NSInteger;
typedef enum MKMapItemDetailSelectionAccessoryCalloutStyle MKMapItemDetailSelectionAccessoryCalloutStyle;

/// How large a bubble is.
enum __attribute__((swift_name("MKMapItemDetailSelectionAccessoryPresentationStyle.CalloutStyle"))) API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos) MKMapItemDetailSelectionAccessoryCalloutStyle : NSInteger {
    /// As there is room.
    MKMapItemDetailSelectionAccessoryCalloutStyleAutomatic,
    /// Large.
    MKMapItemDetailSelectionAccessoryCalloutStyleFull,
    /// Small.
    MKMapItemDetailSelectionAccessoryCalloutStyleCompact
};

/// Where it is shown what there is to know of a place.
API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos) __attribute__((swift_name("MKSelectionAccessory.MapItemDetailPresentationStyle")))
@interface MKMapItemDetailSelectionAccessoryPresentationStyle : NSObject
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Where it fits, over a view controller if need be.
+ (nonnull MKMapItemDetailSelectionAccessoryPresentationStyle *)automaticWithPresentationViewController:(nullable NSViewController *)presentationViewController __attribute__((swift_private));
/// In a bubble.
@property (readonly, nonatomic, strong, class) MKMapItemDetailSelectionAccessoryPresentationStyle * _Nonnull callout;
/// In a bubble of a size.
+ (nonnull MKMapItemDetailSelectionAccessoryPresentationStyle *)calloutWithCalloutStyle:(MKMapItemDetailSelectionAccessoryCalloutStyle)style __attribute__((swift_private));
/// In a sheet over a view controller.
+ (nonnull MKMapItemDetailSelectionAccessoryPresentationStyle *)sheetPresentedFromViewController:(nonnull NSViewController *)viewController __attribute__((swift_name("sheet(presentedFrom:)")));
/// In Maps.
@property (readonly, nonatomic, strong, class) MKMapItemDetailSelectionAccessoryPresentationStyle * _Nonnull openInMaps;
@end

#ifdef __cplusplus
}
#endif
