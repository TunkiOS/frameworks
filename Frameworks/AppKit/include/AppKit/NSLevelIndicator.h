#import <Foundation/Foundation.h>
#import <AppKit/NSControl.h>
#import <AppKit/NSActionCell.h>
#import <AppKit/NSSlider.h>

NS_ASSUME_NONNULL_BEGIN

/// The looks of a level indicator.
typedef NS_ENUM(NSUInteger, NSLevelIndicatorStyle) {
    /// A bar that shows how relevant something is.
    NSLevelIndicatorStyleRelevancy,
    /// A bar that fills continuously.
    NSLevelIndicatorStyleContinuousCapacity,
    /// A row of cells, one lit for each unit.
    NSLevelIndicatorStyleDiscreteCapacity,
    /// A row of stars or other images.
    NSLevelIndicatorStyleRating,
} NS_SWIFT_NAME(NSLevelIndicator.Style);

/// When the empty places of a rating are shown.
typedef NS_ENUM(NSInteger, NSLevelIndicatorPlaceholderVisibility) {
    /// Only while the mouse is over an editable indicator.
    NSLevelIndicatorPlaceholderVisibilityAutomatic = 0,
    /// Always.
    NSLevelIndicatorPlaceholderVisibilityAlways = 1,
    /// While the indicator is being edited.
    NSLevelIndicatorPlaceholderVisibilityWhileEditing = 2,
} NS_SWIFT_NAME(NSLevelIndicator.PlaceholderVisibility);

/// The cell of a level indicator: a value in a range with warning and
/// critical thresholds and tick marks. The value is kept as given, even
/// outside the range.
NS_SWIFT_UI_ACTOR
@interface NSLevelIndicatorCell : NSActionCell

/// Makes a cell of the style, with the range 0 to 5.
- (instancetype)initWithLevelIndicatorStyle:(NSLevelIndicatorStyle)levelIndicatorStyle NS_DESIGNATED_INITIALIZER;
/// Makes a discrete capacity cell.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a discrete capacity cell; the text is not shown.
- (instancetype)initTextCell:(NSString *)string NS_DESIGNATED_INITIALIZER;
/// Makes a discrete capacity cell; the image is not shown.
- (instancetype)initImageCell:(nullable NSImage *)image NS_DESIGNATED_INITIALIZER;

/// The look of the indicator.
@property NSLevelIndicatorStyle levelIndicatorStyle;
/// The value of the empty end.
@property double minValue;
/// The value of the full end.
@property double maxValue;
/// The value from which the level is a warning.
@property double warningValue;
/// The value from which the level is critical.
@property double criticalValue;
/// Which side the tick marks are on.
@property NSTickMarkPosition tickMarkPosition;
/// How many tick marks there are.
@property NSInteger numberOfTickMarks;
/// How many of the tick marks are major.
@property NSInteger numberOfMajorTickMarks;
/// The rectangle of a tick mark; empty, as nothing is laid out here.
- (NSRect)rectOfTickMarkAtIndex:(NSInteger)index;
/// The value of a tick mark.
- (double)tickMarkValueAtIndex:(NSInteger)index;

@end

/// A bar, row of cells or row of stars that shows a level; it is a control
/// whose value the user can set when it is editable.
NS_SWIFT_UI_ACTOR
@interface NSLevelIndicator : NSControl

/// Makes a discrete capacity indicator with the range 0 to 5.
- (instancetype)initWithFrame:(NSRect)frameRect NS_DESIGNATED_INITIALIZER;
/// Makes an indicator with an empty frame.
- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// The look of the indicator.
@property NSLevelIndicatorStyle levelIndicatorStyle;
/// Whether the user can set the level.
@property (getter=isEditable) BOOL editable;
/// The value of the empty end.
@property double minValue;
/// The value of the full end.
@property double maxValue;
/// The value from which the level is a warning.
@property double warningValue;
/// The value from which the level is critical.
@property double criticalValue;
/// Which side the tick marks are on.
@property NSTickMarkPosition tickMarkPosition;
/// How many tick marks there are.
@property NSInteger numberOfTickMarks;
/// How many of the tick marks are major.
@property NSInteger numberOfMajorTickMarks;
/// The value of a tick mark.
- (double)tickMarkValueAtIndex:(NSInteger)index;
/// The rectangle of a tick mark.
- (NSRect)rectOfTickMarkAtIndex:(NSInteger)index;

@end

NS_ASSUME_NONNULL_END
