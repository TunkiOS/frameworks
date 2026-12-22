#pragma once
#include <os/availability.h>
#import <AppKit/NSViewController.h>

@class MKMapItemDetailSelectionAccessoryPresentationStyle;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos)
@interface MKSelectionAccessory : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull MKSelectionAccessory *)mapItemDetailWithPresentationStyle:(nonnull MKMapItemDetailSelectionAccessoryPresentationStyle *)presentationStyle __attribute__((swift_name("mapItemDetail(_:)")));
@end

enum __attribute__((enum_extensibility(open))) MKMapItemDetailSelectionAccessoryCalloutStyle : NSInteger;
typedef enum MKMapItemDetailSelectionAccessoryCalloutStyle MKMapItemDetailSelectionAccessoryCalloutStyle;

enum __attribute__((swift_name("MKMapItemDetailSelectionAccessoryPresentationStyle.CalloutStyle"))) API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos) MKMapItemDetailSelectionAccessoryCalloutStyle : NSInteger {
    MKMapItemDetailSelectionAccessoryCalloutStyleAutomatic,
    MKMapItemDetailSelectionAccessoryCalloutStyleFull,
    MKMapItemDetailSelectionAccessoryCalloutStyleCompact
};

API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos) __attribute__((swift_name("MKSelectionAccessory.MapItemDetailPresentationStyle")))
@interface MKMapItemDetailSelectionAccessoryPresentationStyle : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull MKMapItemDetailSelectionAccessoryPresentationStyle *)automaticWithPresentationViewController:(nullable NSViewController *)presentationViewController __attribute__((swift_private));
@property (readonly, nonatomic, strong, class) MKMapItemDetailSelectionAccessoryPresentationStyle * _Nonnull callout;
+ (nonnull MKMapItemDetailSelectionAccessoryPresentationStyle *)calloutWithCalloutStyle:(MKMapItemDetailSelectionAccessoryCalloutStyle)style __attribute__((swift_private));
+ (nonnull MKMapItemDetailSelectionAccessoryPresentationStyle *)sheetPresentedFromViewController:(nonnull NSViewController *)viewController __attribute__((swift_name("sheet(presentedFrom:)")));
@property (readonly, nonatomic, strong, class) MKMapItemDetailSelectionAccessoryPresentationStyle * _Nonnull openInMaps;
@end

#ifdef __cplusplus
}
#endif
