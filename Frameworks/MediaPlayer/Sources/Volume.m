#import "Internal.h"

// The view of the volume. The platform's volume is the user's, so that the slider is here for programs to lay out, and moves nothing.
#if !TARGET_OS_OSX
#import <UIKit/UIKit.h>

NSString *const MPVolumeViewWirelessRoutesAvailableDidChangeNotification = @"MPVolumeViewWirelessRoutesAvailableDidChangeNotification";
NSString *const MPVolumeViewWirelessRouteActiveDidChangeNotification = @"MPVolumeViewWirelessRouteActiveDidChangeNotification";

// There is no window with the volume.
void MPVolumeSettingsAlertShow(void) {}
void MPVolumeSettingsAlertHide(void) {}
BOOL MPVolumeSettingsAlertIsVisible(void) { return NO; }

/// How high the view wants to be. Observed on macOS 27.0 (Mac Catalyst).
static const CGFloat height = 34;
/// The size of the button. Observed as above.
static const CGSize button = {21.5, 18};

@implementation MPVolumeView {
    UISlider *_slider;
    NSMutableDictionary<NSNumber *, UIImage *> *_routeImages;
}

- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) [self start];
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) [self start];
    return self;
}
- (void)start {
    _showsVolumeSlider = YES;
    _routeImages = [NSMutableDictionary dictionary];
    for (UIView *view in self.subviews) if ([view isKindOfClass:UISlider.class]) _slider = (UISlider *)view;
    if (_slider) return;
    _slider = [[UISlider alloc] initWithFrame:CGRectZero];
    _slider.value = 1;
    [self addSubview:_slider];
}

- (void)setShowsVolumeSlider:(BOOL)shows {
    _showsVolumeSlider = shows;
    _slider.hidden = !shows;
}
- (void)setShowsRouteButton:(BOOL)shows {
    _showsRouteButton = shows;
    [self setNeedsLayout];
}

/// The sound has nowhere else to go.
- (BOOL)areWirelessRoutesAvailable { return NO; }
- (BOOL)isWirelessRouteActive { return NO; }

- (void)setMinimumVolumeSliderImage:(UIImage *)image forState:(UIControlState)state { [_slider setMinimumTrackImage:image forState:state]; }
- (void)setMaximumVolumeSliderImage:(UIImage *)image forState:(UIControlState)state { [_slider setMaximumTrackImage:image forState:state]; }
- (void)setVolumeThumbImage:(UIImage *)image forState:(UIControlState)state { [_slider setThumbImage:image forState:state]; }
- (UIImage *)minimumVolumeSliderImageForState:(UIControlState)state { return [_slider minimumTrackImageForState:state]; }
- (UIImage *)maximumVolumeSliderImageForState:(UIControlState)state { return [_slider maximumTrackImageForState:state]; }
- (UIImage *)volumeThumbImageForState:(UIControlState)state { return [_slider thumbImageForState:state]; }
- (void)setRouteButtonImage:(UIImage *)image forState:(UIControlState)state { _routeImages[@(state)] = image; }
- (UIImage *)routeButtonImageForState:(UIControlState)state { return _routeImages[@(state)] ?: _routeImages[@(UIControlStateNormal)]; }

- (CGRect)volumeSliderRectForBounds:(CGRect)bounds {
    return CGRectMake(bounds.origin.x, CGRectGetMidY(bounds) - height / 2, bounds.size.width, height);
}
- (CGRect)volumeThumbRectForBounds:(CGRect)bounds volumeSliderRect:(CGRect)rect value:(float)value {
    return [_slider thumbRectForBounds:rect trackRect:[_slider trackRectForBounds:rect] value:value];
}
/// It would be at the end, in the middle of the height.
- (CGRect)routeButtonRectForBounds:(CGRect)bounds {
    return CGRectMake(CGRectGetMaxX(bounds) - button.width, CGRectGetMidY(bounds) - button.height / 2, button.width, button.height);
}

- (CGSize)sizeThatFits:(CGSize)size { return CGSizeMake(size.width, height); }
- (void)layoutSubviews {
    [super layoutSubviews];
    _slider.frame = [self volumeSliderRectForBounds:self.bounds];
}

@end
#endif
