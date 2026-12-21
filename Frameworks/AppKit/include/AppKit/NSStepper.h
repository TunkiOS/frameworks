#import <Foundation/Foundation.h>
#import <AppKit/NSControl.h>
#import <AppKit/NSActionCell.h>

NS_ASSUME_NONNULL_BEGIN

/// The cell of a stepper: a number in a range that moves by a fixed step. A
/// value outside the range is brought into it.
NS_SWIFT_UI_ACTOR
@interface NSStepperCell : NSActionCell

/// Makes a stepper cell with the range 0 to 59, the step 1, wrapping and repeating.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a stepper cell; the text is not shown.
- (instancetype)initTextCell:(NSString *)string NS_DESIGNATED_INITIALIZER;
/// Makes a stepper cell; the image is not shown.
- (instancetype)initImageCell:(nullable NSImage *)image NS_DESIGNATED_INITIALIZER;

/// The lowest value.
@property double minValue;
/// The highest value.
@property double maxValue;
/// How much one step changes the value.
@property double increment;
/// Whether stepping past an end goes on from the other.
@property BOOL valueWraps;
/// Whether holding a step button repeats the step.
@property BOOL autorepeat;

@end

/// A pair of arrows that move a number up and down by a step. Clicking the
/// upper half steps up and the lower half steps down, then the action is
/// sent. The value stays in its range; a stepper that wraps goes on from the
/// other end of the range.
NS_SWIFT_UI_ACTOR
@interface NSStepper : NSControl

/// Makes a stepper with the range 0 to 59.
- (instancetype)initWithFrame:(NSRect)frameRect NS_DESIGNATED_INITIALIZER;
/// Makes a stepper with an empty frame.
- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// The lowest value.
@property double minValue;
/// The highest value.
@property double maxValue;
/// How much one step changes the value.
@property double increment;
/// Whether stepping past an end goes on from the other.
@property BOOL valueWraps;
/// Whether holding a step button repeats the step.
@property BOOL autorepeat;

@end

NS_ASSUME_NONNULL_END
