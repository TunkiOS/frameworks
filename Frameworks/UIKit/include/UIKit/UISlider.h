#import <UIKit/UIControl.h>
#import <UIKit/UISliderTrackConfiguration.h>

NS_ASSUME_NONNULL_BEGIN

@class UIColor, UIImage;

/// How a slider is drawn.
typedef NS_ENUM(NSInteger, UISliderStyle) {
    /// A track with a thumb.
    UISliderStyleDefault,
    /// A track with no thumb.
    UISliderStyleThumbless,
} API_AVAILABLE(ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UISlider.Style);

/// A control that picks a number in a range by dragging a thumb along a track.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(tvos, watchos)
@interface UISlider : UIControl

- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a slider; its height is always the slider's own.
- (instancetype)initWithFrame:(CGRect)frame NS_DESIGNATED_INITIALIZER;
/// Reads a slider from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The value, kept between the minimum and the maximum; 0 to start with.
@property (nonatomic) float value;
/// The lowest value, 0 to start with; a maximum below it is raised to it.
@property (nonatomic) float minimumValue;
/// The highest value, 1 to start with; a minimum above it is lowered to it.
@property (nonatomic) float maximumValue;
/// The picture at the minimum end.
@property (nullable, nonatomic, strong) UIImage *minimumValueImage;
/// The picture at the maximum end.
@property (nullable, nonatomic, strong) UIImage *maximumValueImage;
/// Whether value changed goes out while dragging (YES) or only when the drag ends.
@property (nonatomic, getter=isContinuous) BOOL continuous;
/// How the slider is drawn.
@property (nonatomic) UISliderStyle sliderStyle API_AVAILABLE(ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
/// The track's color before the thumb.
@property (nullable, nonatomic, strong) UIColor *minimumTrackTintColor API_AVAILABLE(ios(5.0));
/// The track's color after the thumb.
@property (nullable, nonatomic, strong) UIColor *maximumTrackTintColor API_AVAILABLE(ios(5.0));
/// The thumb's color.
@property (nullable, nonatomic, strong) UIColor *thumbTintColor API_AVAILABLE(ios(5.0));
/// The ticks and limits of the track; nil for a plain track. Setting one moves the value to fit it.
@property (nonatomic, copy, nullable) UISliderTrackConfiguration *trackConfiguration API_AVAILABLE(ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos) NS_REFINED_FOR_SWIFT;

/// Sets the value without sending an action.
- (void)setValue:(float)value animated:(BOOL)animated;

/// Images for a state; a state without one shows the normal state's.
- (void)setThumbImage:(nullable UIImage *)image forState:(UIControlState)state;
- (void)setMinimumTrackImage:(nullable UIImage *)image forState:(UIControlState)state;
- (void)setMaximumTrackImage:(nullable UIImage *)image forState:(UIControlState)state;
- (nullable UIImage *)thumbImageForState:(UIControlState)state;
- (nullable UIImage *)minimumTrackImageForState:(UIControlState)state;
- (nullable UIImage *)maximumTrackImageForState:(UIControlState)state;
/// The images for the current state.
@property (nullable, nonatomic, readonly) UIImage *currentThumbImage;
@property (nullable, nonatomic, readonly) UIImage *currentMinimumTrackImage;
@property (nullable, nonatomic, readonly) UIImage *currentMaximumTrackImage;

/// Where the value images go; empty when there is none.
- (CGRect)minimumValueImageRectForBounds:(CGRect)bounds;
- (CGRect)maximumValueImageRectForBounds:(CGRect)bounds;
/// Where the track goes.
- (CGRect)trackRectForBounds:(CGRect)bounds;
/// Where the thumb goes for a value.
- (CGRect)thumbRectForBounds:(CGRect)bounds trackRect:(CGRect)rect value:(float)value;

@end

NS_ASSUME_NONNULL_END
