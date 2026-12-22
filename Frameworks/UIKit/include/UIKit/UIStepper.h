#import <UIKit/UIControl.h>

NS_ASSUME_NONNULL_BEGIN

@class UIImage;

/// A control of two buttons, minus and plus, that step a number through a range.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(tvos, watchos)
@interface UIStepper : UIControl

- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a stepper at the frame's origin; its size is always the stepper's own.
- (instancetype)initWithFrame:(CGRect)frame NS_DESIGNATED_INITIALIZER;
/// Reading a stepper from an archive is not written yet.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// Whether value changed goes out at each step (YES) or when the touch lifts.
@property (nonatomic, getter=isContinuous) BOOL continuous;
/// Whether holding a button keeps stepping.
@property (nonatomic) BOOL autorepeat;
/// Whether stepping past one end goes to the other.
@property (nonatomic) BOOL wraps;
/// The value, kept between the minimum and the maximum; 0 to start with.
@property (nonatomic) double value;
/// The lowest value, 0 to start with; a maximum below it is raised to it.
@property (nonatomic) double minimumValue;
/// The highest value, 100 to start with; a minimum above it is lowered to it.
@property (nonatomic) double maximumValue;
/// How much one step changes the value, 1 to start with; it must be above 0.
@property (nonatomic) double stepValue;

/// Images for a state; a state without one has none.
- (void)setBackgroundImage:(nullable UIImage *)image forState:(UIControlState)state API_AVAILABLE(ios(6.0));
- (nullable UIImage *)backgroundImageForState:(UIControlState)state API_AVAILABLE(ios(6.0));
- (void)setDividerImage:(nullable UIImage *)image forLeftSegmentState:(UIControlState)leftState rightSegmentState:(UIControlState)rightState API_AVAILABLE(ios(6.0));
- (nullable UIImage *)dividerImageForLeftSegmentState:(UIControlState)state rightSegmentState:(UIControlState)state API_AVAILABLE(ios(6.0));
- (void)setIncrementImage:(nullable UIImage *)image forState:(UIControlState)state API_AVAILABLE(ios(6.0));
- (nullable UIImage *)incrementImageForState:(UIControlState)state API_AVAILABLE(ios(6.0));
- (void)setDecrementImage:(nullable UIImage *)image forState:(UIControlState)state API_AVAILABLE(ios(6.0));
- (nullable UIImage *)decrementImageForState:(UIControlState)state API_AVAILABLE(ios(6.0));

@end

NS_ASSUME_NONNULL_END
