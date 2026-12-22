#pragma once
#include <os/availability.h>
#import <AVFoundation/AVFoundation.h>
#import <AVKit/AVKitDefines.h>
#import <Cocoa/Cocoa.h>

@protocol AVRoutePickerViewDelegate;
@class AVCustomRoutingController;
@class NSColor;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVRoutePickerViewButtonState : NSInteger;
typedef enum AVRoutePickerViewButtonState AVRoutePickerViewButtonState;

enum __attribute__((swift_name("AVRoutePickerView.ButtonState"))) API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos, visionos) AVRoutePickerViewButtonState : NSInteger {
    AVRoutePickerViewButtonStateNormal = 0,
    AVRoutePickerViewButtonStateNormalHighlighted = 1,
    AVRoutePickerViewButtonStateActive = 2,
    AVRoutePickerViewButtonStateActiveHighlighted = 3
};
@class AVRoutePickerView;
enum __attribute__((enum_extensibility(open))) AVRoutePickerViewButtonStyle : NSInteger;
typedef enum AVRoutePickerViewButtonStyle AVRoutePickerViewButtonStyle;

enum API_AVAILABLE(tvos(11.0)) API_UNAVAILABLE(macos, ios, watchos, visionos) AVRoutePickerViewButtonStyle : NSInteger {
    AVRoutePickerViewButtonStyleSystem,
    AVRoutePickerViewButtonStylePlain,
    AVRoutePickerViewButtonStyleCustom
};

API_AVAILABLE(macos(10.15), ios(11.0), tvos(11.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVRoutePickerView : NSView
@property (nonatomic, weak, nullable) id<AVRoutePickerViewDelegate> delegate;
@property (nonatomic, strong, nullable) AVPlayer *player API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
- (nonnull NSColor *)routePickerButtonColorForState:(AVRoutePickerViewButtonState)state API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
- (void)setRoutePickerButtonColor:(nullable NSColor *)color forState:(AVRoutePickerViewButtonState)state API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@property (getter=isRoutePickerButtonBordered, nonatomic) BOOL routePickerButtonBordered API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@property (nonatomic, strong, null_resettable) NSColor *activeTintColor API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (nonatomic) AVRoutePickerViewButtonStyle routePickerButtonStyle API_AVAILABLE(tvos(11.0)) API_UNAVAILABLE(ios, macos, watchos, visionos);
@property (nonatomic) BOOL prioritizesVideoDevices API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (retain, nonatomic, nullable) AVCustomRoutingController *customRoutingController API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, tvos, watchos, visionos);
@end

API_AVAILABLE(ios(11.0), macos(10.15), tvos(11.0)) API_UNAVAILABLE(watchos, visionos)
@protocol AVRoutePickerViewDelegate <NSObject>
@optional
- (void)routePickerViewWillBeginPresentingRoutes:(nonnull AVRoutePickerView *)routePickerView;
- (void)routePickerViewDidEndPresentingRoutes:(nonnull AVRoutePickerView *)routePickerView;
@end

#ifdef __cplusplus
}
#endif
