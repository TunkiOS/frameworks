#pragma once
#include <os/availability.h>
#import <AVFoundation/AVFoundation.h>
#import <AVKit/AVKitDefines.h>
#if TARGET_OS_OSX
#import <Cocoa/Cocoa.h>
#else
#import <UIKit/UIKit.h>
#endif

@protocol AVRoutePickerViewDelegate;
@class AVCustomRoutingController;

#ifdef __cplusplus
extern "C" {
#endif

/// What the button is like.
enum __attribute__((enum_extensibility(open))) AVRoutePickerViewButtonState : NSInteger;
typedef enum AVRoutePickerViewButtonState AVRoutePickerViewButtonState;

/// What the button is like.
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
#if TARGET_OS_OSX
/// A button that lists where sound and video can go. There is nowhere else here, so the list is empty.
@interface AVRoutePickerView : NSView
#else
/// A button that lists where sound and video can go. There is nowhere else here, so the list is empty.
@interface AVRoutePickerView : UIView
#endif
/// What hears when the list is shown.
@property (nonatomic, weak, nullable) id<AVRoutePickerViewDelegate> delegate;
#if TARGET_OS_OSX
/// The player that is sent elsewhere.
@property (nonatomic, strong, nullable) AVPlayer *player API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// The color of the button in a state.
- (nonnull NSColor *)routePickerButtonColorForState:(AVRoutePickerViewButtonState)state API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// Sets the color of the button in a state. Nil brings back its own.
- (void)setRoutePickerButtonColor:(nullable NSColor *)color forState:(AVRoutePickerViewButtonState)state API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// Whether the button has a border.
@property (getter=isRoutePickerButtonBordered, nonatomic) BOOL routePickerButtonBordered API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
#else
/// The color while something plays elsewhere.
@property (nonatomic, strong, null_resettable) UIColor *activeTintColor API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(macos, watchos, visionos);
/// Whether what shows video comes first in the list.
@property (nonatomic) BOOL prioritizesVideoDevices API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(macos, watchos, visionos);
/// What lists the program's own devices.
@property (retain, nonatomic, nullable) AVCustomRoutingController *customRoutingController API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, tvos, watchos, visionos);
#endif
@end

/// What hears when the list is shown.
API_AVAILABLE(ios(11.0), macos(10.15), tvos(11.0)) API_UNAVAILABLE(watchos, visionos)
@protocol AVRoutePickerViewDelegate <NSObject>
@optional
/// The list is about to be shown.
- (void)routePickerViewWillBeginPresentingRoutes:(nonnull AVRoutePickerView *)routePickerView;
/// The list is gone.
- (void)routePickerViewDidEndPresentingRoutes:(nonnull AVRoutePickerView *)routePickerView;
@end

#ifdef __cplusplus
}
#endif
