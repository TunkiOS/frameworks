#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSTouchBarItem.h>

NS_ASSUME_NONNULL_BEGIN

/// A touch bar item that shows a value with buttons that step it up and
/// down, and sends its action when it changes.
API_AVAILABLE(macos(10.15), ios(13.0))
@interface NSStepperTouchBarItem : NSTouchBarItem
/// The highest value; 59 unless set.
@property double maxValue;
/// The lowest value; 0 unless set.
@property double minValue;
/// How far a press steps the value; 1 unless set.
@property double increment;
/// The value, kept between the lowest and highest.
@property double value;
/// The object the action is sent to; not kept alive by the item.
@property (weak, nullable) id target;
/// The message sent when the value changes.
@property (nullable) SEL action;
/// The name the customization palette shows; empty until set, and set back
/// to empty by nil.
@property (copy, null_resettable) NSString *customizationLabel;
@end

/// The ways of making steppers.
@interface NSStepperTouchBarItem (NSStepperTouchBarItemFactories)
/// A stepper that shows its value as the formatter writes it.
+ (instancetype)stepperTouchBarItemWithIdentifier:(NSTouchBarItemIdentifier)identifier formatter:(NSFormatter *)formatter;
/// A stepper that shows its value by calling the block to draw it.
+ (instancetype)stepperTouchBarItemWithIdentifier:(NSTouchBarItemIdentifier)identifier drawingHandler:(void (^)(NSRect rect, double value))drawingHandler;
@end

NS_ASSUME_NONNULL_END
