#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <MediaPlayer/MediaPlayerDefines.h>

#if !TARGET_OS_OSX
#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

/// A slider for the volume, and a button that chooses where the sound goes.
__attribute__((visibility("default"))) API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(watchos, macos)
@interface MPVolumeView : UIView <NSCoding>
/// Whether the slider is there. It is from the beginning.
@property (nonatomic) BOOL showsVolumeSlider API_AVAILABLE(ios(4.2));
/// Whether the button is there, once there is somewhere else for the sound to go.
@property (nonatomic) BOOL showsRouteButton API_DEPRECATED("Use AVRoutePickerView instead.", ios(4.2, 13.0)) API_UNAVAILABLE(visionos);
/// Whether a wireless device could play the sound.
@property (nonatomic, readonly, getter=areWirelessRoutesAvailable) BOOL wirelessRoutesAvailable API_DEPRECATED("Use AVRouteDetector.multipleRoutesDetected instead.", ios(7.0, 13.0)) API_UNAVAILABLE(visionos);
/// Whether a wireless device plays the sound.
@property (nonatomic, readonly, getter=isWirelessRouteActive) BOOL wirelessRouteActive API_DEPRECATED("Use AVPlayer.externalPlaybackActive instead.", ios(7.0, 13.0)) API_UNAVAILABLE(visionos);

/// Gives the slider's track an image before the thumb.
- (void)setMinimumVolumeSliderImage:(nullable UIImage *)image forState:(UIControlState)state API_AVAILABLE(ios(6.0));
/// Gives the slider's track an image after the thumb.
- (void)setMaximumVolumeSliderImage:(nullable UIImage *)image forState:(UIControlState)state API_AVAILABLE(ios(6.0));
/// Gives the slider's thumb an image.
- (void)setVolumeThumbImage:(nullable UIImage *)image forState:(UIControlState)state API_AVAILABLE(ios(6.0));
/// The image that the program gave the track before the thumb.
- (nullable UIImage *)minimumVolumeSliderImageForState:(UIControlState)state API_AVAILABLE(ios(6.0));
/// The image that the program gave the track after the thumb.
- (nullable UIImage *)maximumVolumeSliderImageForState:(UIControlState)state API_AVAILABLE(ios(6.0));
/// The image that the program gave the thumb.
- (nullable UIImage *)volumeThumbImageForState:(UIControlState)state API_AVAILABLE(ios(6.0));
/// An image for a volume that harms the ears. It is only kept.
@property (nonatomic, strong, nullable) UIImage *volumeWarningSliderImage API_DEPRECATED("This is no longer supported", ios(7.0, 17.0)) API_UNAVAILABLE(visionos);

/// Where the slider goes. A subclass may move it.
- (CGRect)volumeSliderRectForBounds:(CGRect)bounds API_AVAILABLE(ios(6.0));
/// Where the thumb is within the slider for a volume.
- (CGRect)volumeThumbRectForBounds:(CGRect)bounds volumeSliderRect:(CGRect)rect value:(float)value API_AVAILABLE(ios(6.0));

/// Gives the button an image.
- (void)setRouteButtonImage:(nullable UIImage *)image forState:(UIControlState)state API_DEPRECATED("Use AVRoutePickerView.routePickerButtonStyle instead.", ios(6.0, 13.0)) API_UNAVAILABLE(visionos);
/// The image that the program gave the button.
- (nullable UIImage *)routeButtonImageForState:(UIControlState)state API_DEPRECATED("See AVRoutePickerView for possible replacements.", ios(6.0, 13.0)) API_UNAVAILABLE(visionos);
/// Where the button goes. A subclass may move it.
- (CGRect)routeButtonRectForBounds:(CGRect)bounds API_DEPRECATED("See AVRoutePickerView for possible replacements.", ios(6.0, 13.0)) API_UNAVAILABLE(visionos);
@end

/// A first wireless device appeared, or the last one went.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPVolumeViewWirelessRoutesAvailableDidChangeNotification API_DEPRECATED("Use AVRouteDetectorMultipleRoutesDetectedDidChangeNotification instead.", ios(7.0, 13.0)) API_UNAVAILABLE(visionos, watchos, macos);
/// The sound went to a wireless device, or came back from one.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPVolumeViewWirelessRouteActiveDidChangeNotification API_DEPRECATED("Use AVPlayer.externalPlaybackActive KVO instead.", ios(7.0, 13.0)) API_UNAVAILABLE(visionos, watchos, macos);
#endif
