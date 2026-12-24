#import <Foundation/Foundation.h>
#import <AppKit/NSControl.h>
#import <AppKit/NSActionCell.h>

@class NSColor;

NS_ASSUME_NONNULL_BEGIN

/// The shapes of a slider.
typedef NS_ENUM(NSUInteger, NSSliderType) {
    /// A bar with a knob that moves along it.
    NSSliderTypeLinear = 0,
    /// A dial.
    NSSliderTypeCircular = 1,
} NS_SWIFT_NAME(NSSlider.SliderType);

/// The side of the track on which tick marks are drawn.
typedef NS_ENUM(NSUInteger, NSTickMarkPosition) {
    /// Under a horizontal slider.
    NSTickMarkPositionBelow = 0,
    /// Over a horizontal slider.
    NSTickMarkPositionAbove = 1,
    /// To the left of a vertical slider, the same value as above.
    NSTickMarkPositionLeading = NSTickMarkPositionAbove,
    /// To the right of a vertical slider, the same value as below.
    NSTickMarkPositionTrailing = NSTickMarkPositionBelow,
} NS_SWIFT_NAME(NSSlider.TickMarkPosition);

/// The cell of a slider: a number in a range, with optional tick marks that
/// the value may be held to. The value is always inside the range. The
/// geometry is that of the cell's control view, a track area as long as the
/// view; a cell without a view has an empty one.
NS_SWIFT_UI_ACTOR
@interface NSSliderCell : NSActionCell

/// Makes a slider cell with the range 0 to 1 and the value 0; it sends its action while dragged.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a slider cell; the text is not shown.
- (instancetype)initTextCell:(NSString *)string NS_DESIGNATED_INITIALIZER;
/// Makes a slider cell; the image is not shown.
- (instancetype)initImageCell:(nullable NSImage *)image NS_DESIGNATED_INITIALIZER;

/// Whether the cell is followed until the mouse button goes up, whatever the pointer does. Yes.
@property (class, readonly) BOOL prefersTrackingUntilMouseUp;
/// The value at the start of the track. Setting it brings the value into the range.
@property double minValue;
/// The value at the end of the track. Setting it brings the value into the range.
@property double maxValue;
/// The step an arrow key takes with the option key held, or 0 for none.
@property double altIncrementValue;
/// The shape of the slider.
@property NSSliderType sliderType;
/// Whether the track runs up and down. Until set, a track taller than wide does.
@property (readwrite, getter=isVertical) BOOL vertical;
/// The area the track lies in: the bounds of the control view.
@property (readonly) NSRect trackRect;
/// How long the knob is along the track; 20 unless set.
@property (readonly) CGFloat knobThickness;
/// Sets how long the knob is along the track.
- (void)setKnobThickness:(CGFloat)thickness;
/// The rectangle of the knob for the value.
- (NSRect)knobRectFlipped:(BOOL)flipped NS_SWIFT_NAME(knobRect(flipped:));
/// The rectangle of the track bar.
- (NSRect)barRectFlipped:(BOOL)flipped NS_SWIFT_NAME(barRect(flipped:));

/// How many tick marks there are, evenly spread over the range; 0 for none.
@property NSInteger numberOfTickMarks;
/// Which side the tick marks are on.
@property NSTickMarkPosition tickMarkPosition;
/// Whether a value is held to the nearest tick mark.
@property BOOL allowsTickMarkValuesOnly;
/// The value of a tick mark.
- (double)tickMarkValueAtIndex:(NSInteger)index;
/// The rectangle of a tick mark.
- (NSRect)rectOfTickMarkAtIndex:(NSInteger)index;
/// The index of the tick mark whose rectangle holds the point, or NSNotFound.
- (NSInteger)indexOfTickMarkAtPoint:(NSPoint)point;
/// The tick mark value nearest the value.
- (double)closestTickMarkValueToValue:(double)value;

/// Draws the knob in the rectangle.
- (void)drawKnob:(NSRect)knobRect;
/// Draws the knob where the value puts it.
- (void)drawKnob;
/// Draws the track bar in the rectangle.
- (void)drawBarInside:(NSRect)rect flipped:(BOOL)flipped;
/// Draws the tick marks.
- (void)drawTickMarks API_AVAILABLE(macos(10.9));

@end

/// The title and image sliders once had; they show nothing.
@interface NSSliderCell (NSSliderCellDeprecated)
/// Does nothing.
- (void)setTitleCell:(null_unspecified NSCell *)cell API_DEPRECATED("-setTitleCell: had no effect since 10.0", macos(10.0,10.9));
/// Always nil.
- (null_unspecified id)titleCell API_DEPRECATED("-titleCell has returned nil since 10.0", macos(10.0,10.9));
/// Does nothing.
- (void)setTitleColor:(null_unspecified NSColor *)newColor API_DEPRECATED("-setTitleColor: had no effect since 10.0", macos(10.0,10.9)) API_UNAVAILABLE(macCatalyst);
/// Always nil.
- (null_unspecified NSColor *)titleColor API_DEPRECATED("-titleColor has returned nil since 10.0", macos(10.0,10.9)) API_UNAVAILABLE(macCatalyst);
/// Does nothing.
- (void)setTitleFont:(null_unspecified NSFont *)fontObj API_DEPRECATED("-setTitleFont: had no effect since 10.0", macos(10.0,10.9));
/// Always nil.
- (null_unspecified NSFont *)titleFont API_DEPRECATED("-titleFont has returned nil since 10.0", macos(10.0,10.9));
/// Always empty.
- (null_unspecified NSString *)title API_DEPRECATED("-title has returned nil since 10.0", macos(10.0,10.9));
/// Does nothing.
- (void)setTitle:(null_unspecified NSString *)string API_DEPRECATED("-setTitle: had no effect since 10.0", macos(10.0,10.9));
/// Does nothing.
- (void)setImage:(null_unspecified NSImage *)backgroundImage API_DEPRECATED("-setImage: had no effect since 10.0", macos(10.0,10.9));
/// Always nil.
- (null_unspecified NSImage *)image API_DEPRECATED("-image has returned nil since 10.0", macos(10.0,10.9));
@end

/// The reading side of the orientation, as the system declares it.
@interface NSSliderCell (NSSliderCellVerticalGetter)
/// Whether the track runs up and down.
@property (readonly, getter=isVertical) BOOL vertical;
@end

/// A control with a knob that is dragged along a track to set a number in a
/// range. It keeps its value in a slider cell; the action goes out as the
/// knob moves if the slider is continuous, and in any case when the mouse
/// button goes up.
NS_SWIFT_UI_ACTOR
@interface NSSlider : NSControl

/// Makes a slider with the range 0 to 1.
- (instancetype)initWithFrame:(NSRect)frameRect NS_DESIGNATED_INITIALIZER;
/// Makes a slider with an empty frame.
- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// A slider with a target and an action.
+ (NSSlider *)sliderWithTarget:(nullable id)target action:(nullable SEL)action NS_SWIFT_NAME(slider(target:action:));
/// A slider with a value, a range, a target and an action.
+ (NSSlider *)sliderWithValue:(double)value minValue:(double)minValue maxValue:(double)maxValue target:(nullable id)target action:(nullable SEL)action NS_SWIFT_NAME(slider(value:minValue:maxValue:target:action:));

/// The value at the start of the track.
@property double minValue;
/// The value at the end of the track.
@property double maxValue;
/// The value a slider that fills from the middle starts from.
@property double neutralValue;
/// The step an arrow key takes with the option key held.
@property double altIncrementValue;
/// The shape of the slider.
@property NSSliderType sliderType;
/// Whether the track runs up and down.
@property (readwrite, getter=isVertical) BOOL vertical;
/// How long the knob is along the track.
@property (readonly) CGFloat knobThickness;
/// Sets how long the knob is along the track.
- (void)setKnobThickness:(CGFloat)thickness;
/// The color of the filled part of the track, or nil for the default.
@property (nullable, copy) NSColor *trackFillColor API_UNAVAILABLE(macCatalyst);
/// A slider takes the click that brings its window forward.
- (BOOL)acceptsFirstMouse:(nullable NSEvent *)event;

/// How many tick marks there are; 0 for none.
@property NSInteger numberOfTickMarks;
/// Which side the tick marks are on.
@property NSTickMarkPosition tickMarkPosition;
/// Whether a value is held to the nearest tick mark.
@property BOOL allowsTickMarkValuesOnly;
/// The value of a tick mark.
- (double)tickMarkValueAtIndex:(NSInteger)index;
/// The rectangle of a tick mark.
- (NSRect)rectOfTickMarkAtIndex:(NSInteger)index;
/// The index of the tick mark whose rectangle holds the point, or NSNotFound.
- (NSInteger)indexOfTickMarkAtPoint:(NSPoint)point;
/// The tick mark value nearest the value.
- (double)closestTickMarkValueToValue:(double)value;

/// How strongly the filled part of the track shows its tint.
@property NSTintProminence tintProminence API_AVAILABLE(macos(26.0));

@end

/// The title and image sliders once had; they show nothing.
@interface NSSlider (NSSliderDeprecated)
/// Does nothing.
- (void)setTitleCell:(null_unspecified NSCell *)cell API_DEPRECATED("-setTitleCell: had no effect since 10.0", macos(10.0,10.9));
/// Always nil.
- (null_unspecified id)titleCell API_DEPRECATED("-titleCell has returned nil since 10.0", macos(10.0,10.9));
/// Does nothing.
- (void)setTitleColor:(null_unspecified NSColor *)newColor API_DEPRECATED("-setTitleColor: had no effect since 10.0", macos(10.0,10.9)) API_UNAVAILABLE(macCatalyst);
/// Always nil.
- (null_unspecified NSColor *)titleColor API_DEPRECATED("-titleColor has returned nil since 10.0", macos(10.0,10.9)) API_UNAVAILABLE(macCatalyst);
/// Does nothing.
- (void)setTitleFont:(null_unspecified NSFont *)fontObj API_DEPRECATED("-setTitleFont: had no effect since 10.0", macos(10.0,10.9));
/// Always nil.
- (null_unspecified NSFont *)titleFont API_DEPRECATED("-titleFont has returned nil since 10.0", macos(10.0,10.9));
/// Always empty.
- (null_unspecified NSString *)title API_DEPRECATED("-title has returned nil since 10.0", macos(10.0,10.9));
/// Does nothing.
- (void)setTitle:(null_unspecified NSString *)string API_DEPRECATED("-setTitle: had no effect since 10.0", macos(10.0,10.9));
/// Does nothing.
- (void)setImage:(null_unspecified NSImage *)backgroundImage API_DEPRECATED("-setImage: had no effect since 10.0", macos(10.0,10.9));
/// Always nil.
- (null_unspecified NSImage *)image API_DEPRECATED("-image has returned nil since 10.0", macos(10.0,10.9));
@end

/// The reading side of the orientation, as the system declares it.
@interface NSSlider (NSSliderVerticalGetter)
/// Whether the track runs up and down.
@property (readonly, getter=isVertical) BOOL vertical;
@end

NS_ASSUME_NONNULL_END
