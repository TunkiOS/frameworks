#import <Foundation/Foundation.h>
#import <AppKit/NSControl.h>
#import <AppKit/NSActionCell.h>
#import <AppKit/NSImageCell.h>
#import <AppKit/NSUserInterfaceCompression.h>

@class NSImage;
@class NSMenu;

NS_ASSUME_NONNULL_BEGIN

/// How clicking a segment changes the selection.
typedef NS_ENUM(NSUInteger, NSSegmentSwitchTracking) {
    /// One segment at a time.
    NSSegmentSwitchTrackingSelectOne = 0,
    /// Any number of segments.
    NSSegmentSwitchTrackingSelectAny = 1,
    /// A segment is pressed only while the mouse is down.
    NSSegmentSwitchTrackingMomentary = 2,
    /// Like momentary, repeating while the mouse is held.
    NSSegmentSwitchTrackingMomentaryAccelerator = 3,
} NS_SWIFT_NAME(NSSegmentedControl.SwitchTracking);

/// The look of a segmented control.
typedef NS_ENUM(NSInteger, NSSegmentStyle) {
    /// What the system chooses.
    NSSegmentStyleAutomatic = 0,
    /// Rounded ends.
    NSSegmentStyleRounded = 1,
    /// Rounded ends, textured.
    NSSegmentStyleTexturedRounded = 2,
    /// A rounded rectangle.
    NSSegmentStyleRoundRect = 3,
    /// Square, textured.
    NSSegmentStyleTexturedSquare = 4,
    /// A capsule.
    NSSegmentStyleCapsule = 5,
    /// Small and square.
    NSSegmentStyleSmallSquare = 6,
    /// Segments with gaps between them.
    NSSegmentStyleSeparated = 8,
} NS_SWIFT_NAME(NSSegmentedControl.Style);

/// The cell of a segmented control: a row of segments with a label or image,
/// a width, a tag and flags each, and a selection that follows the tracking
/// mode. A segment index outside the row is ignored: reads give the empty
/// answer and writes do nothing.
NS_SWIFT_UI_ACTOR
@interface NSSegmentedCell : NSActionCell

/// Makes a cell with no segments.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a cell with no segments; the text is not shown.
- (instancetype)initTextCell:(NSString *)string NS_DESIGNATED_INITIALIZER;
/// Makes a cell with no segments; the image is not shown.
- (instancetype)initImageCell:(nullable NSImage *)image NS_DESIGNATED_INITIALIZER;

/// The number of segments. New ones are empty, enabled and unselected.
@property NSInteger segmentCount;
/// The selected segment, or -1. In select-any mode this is the most recently selected one. Setting it selects that segment, and -1 clears the selection.
@property NSInteger selectedSegment;
/// Selects the first segment with the tag; whether there was one.
- (BOOL)selectSegmentWithTag:(NSInteger)tag;
/// How a click changes the selection.
@property NSSegmentSwitchTracking trackingMode;
/// The look.
@property NSSegmentStyle segmentStyle;
/// Sets the width of a segment; 0 fits it to its content.
- (void)setWidth:(CGFloat)width forSegment:(NSInteger)segment;
/// The width of a segment.
- (CGFloat)widthForSegment:(NSInteger)segment;
/// Sets the image of a segment.
- (void)setImage:(nullable NSImage *)image forSegment:(NSInteger)segment;
/// The image of a segment.
- (nullable NSImage *)imageForSegment:(NSInteger)segment;
/// Sets how the image of a segment is fitted.
- (void)setImageScaling:(NSImageScaling)scaling forSegment:(NSInteger)segment;
/// How the image of a segment is fitted.
- (NSImageScaling)imageScalingForSegment:(NSInteger)segment;
/// Sets the label of a segment.
- (void)setLabel:(NSString *)label forSegment:(NSInteger)segment;
/// The label of a segment, or nil.
- (nullable NSString *)labelForSegment:(NSInteger)segment;
/// Selects or deselects a segment, by the tracking mode.
- (void)setSelected:(BOOL)selected forSegment:(NSInteger)segment;
/// Whether a segment is selected.
- (BOOL)isSelectedForSegment:(NSInteger)segment;
/// Enables or disables a segment.
- (void)setEnabled:(BOOL)enabled forSegment:(NSInteger)segment;
/// Whether a segment is enabled.
- (BOOL)isEnabledForSegment:(NSInteger)segment;
/// Sets the menu of a segment.
- (void)setMenu:(nullable NSMenu *)menu forSegment:(NSInteger)segment;
/// The menu of a segment.
- (nullable NSMenu *)menuForSegment:(NSInteger)segment;
/// Sets the tool tip of a segment.
- (void)setToolTip:(nullable NSString *)toolTip forSegment:(NSInteger)segment;
/// The tool tip of a segment.
- (nullable NSString *)toolTipForSegment:(NSInteger)segment;
/// Sets the tag of a segment.
- (void)setTag:(NSInteger)tag forSegment:(NSInteger)segment;
/// The tag of a segment; 0 if unset.
- (NSInteger)tagForSegment:(NSInteger)segment;

/// Moves the keyboard focus to the next segment, round to the first.
- (void)makeNextSegmentKey;
/// Moves the keyboard focus to the previous segment, round to the last.
- (void)makePreviousSegmentKey;
/// Draws a segment's image and label in its frame.
- (void)drawSegment:(NSInteger)segment inFrame:(NSRect)frame withView:(NSView *)controlView;
/// The background a segment's content is drawn on.
- (NSBackgroundStyle)interiorBackgroundStyleForSegment:(NSInteger)segment API_AVAILABLE(macos(10.5));

@end

/// A row of segments, a button each, that selects one or several or acts
/// like a row of push buttons. Its cell keeps the segments.
NS_SWIFT_UI_ACTOR
@interface NSSegmentedControl : NSControl

/// Makes a control with no segments.
- (instancetype)initWithFrame:(NSRect)frameRect NS_DESIGNATED_INITIALIZER;
/// Makes a control with no segments and an empty frame.
- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// A control with a text segment for each label.
+ (NSSegmentedControl *)segmentedControlWithLabels:(NSArray<NSString *> *)labels trackingMode:(NSSegmentSwitchTracking)trackingMode target:(nullable id)target action:(nullable SEL)action NS_SWIFT_NAME(segmentedControl(labels:trackingMode:target:action:));
/// A control with an image segment for each image.
+ (NSSegmentedControl *)segmentedControlWithImages:(NSArray<NSImage *> *)images trackingMode:(NSSegmentSwitchTracking)trackingMode target:(nullable id)target action:(nullable SEL)action NS_SWIFT_NAME(segmentedControl(images:trackingMode:target:action:));

/// The number of segments.
@property NSInteger segmentCount;
/// The selected segment, or -1.
@property NSInteger selectedSegment;
/// The same as the selected segment.
@property (readonly) NSInteger indexOfSelectedItem;
/// Selects the first segment with the tag; whether there was one.
- (BOOL)selectSegmentWithTag:(NSInteger)tag;
/// How a click changes the selection.
@property NSSegmentSwitchTracking trackingMode;
/// The look.
@property NSSegmentStyle segmentStyle;
/// Sets the width of a segment; 0 fits it to its content.
- (void)setWidth:(CGFloat)width forSegment:(NSInteger)segment;
/// The width of a segment.
- (CGFloat)widthForSegment:(NSInteger)segment;
/// Sets the image of a segment.
- (void)setImage:(nullable NSImage *)image forSegment:(NSInteger)segment;
/// The image of a segment.
- (nullable NSImage *)imageForSegment:(NSInteger)segment;
/// Sets how the image of a segment is fitted.
- (void)setImageScaling:(NSImageScaling)scaling forSegment:(NSInteger)segment;
/// How the image of a segment is fitted.
- (NSImageScaling)imageScalingForSegment:(NSInteger)segment;
/// Sets the label of a segment.
- (void)setLabel:(NSString *)label forSegment:(NSInteger)segment;
/// The label of a segment, or nil.
- (nullable NSString *)labelForSegment:(NSInteger)segment;
/// Sets the menu of a segment.
- (void)setMenu:(nullable NSMenu *)menu forSegment:(NSInteger)segment;
/// The menu of a segment.
- (nullable NSMenu *)menuForSegment:(NSInteger)segment;
/// Selects or deselects a segment, by the tracking mode.
- (void)setSelected:(BOOL)selected forSegment:(NSInteger)segment;
/// Whether a segment is selected.
- (BOOL)isSelectedForSegment:(NSInteger)segment;
/// Enables or disables a segment.
- (void)setEnabled:(BOOL)enabled forSegment:(NSInteger)segment;
/// Whether a segment is enabled.
- (BOOL)isEnabledForSegment:(NSInteger)segment;
/// Sets the tool tip of a segment.
- (void)setToolTip:(nullable NSString *)toolTip forSegment:(NSInteger)segment;
/// The tool tip of a segment.
- (nullable NSString *)toolTipForSegment:(NSInteger)segment;
/// Sets the tag of a segment.
- (void)setTag:(NSInteger)tag forSegment:(NSInteger)segment;
/// The tag of a segment; 0 if unset.
- (NSInteger)tagForSegment:(NSInteger)segment;

/// Sets whether a segment shows that it has a menu.
- (void)setShowsMenuIndicator:(BOOL)showsMenuIndicator forSegment:(NSInteger)segment API_AVAILABLE(macos(10.13));
/// Whether a segment shows that it has a menu.
- (BOOL)showsMenuIndicatorForSegment:(NSInteger)segment API_AVAILABLE(macos(10.13));
/// What the control is used for.
@property NSSegmentedControlRole role API_AVAILABLE(macos(27.0));
/// Whether a drag that rests over a segment clicks it.
@property (getter=isSpringLoaded) BOOL springLoaded API_AVAILABLE(macos(10.10.3));
/// How hard the selected segment of an accelerator control is pressed; only an accelerator control has one.
@property (readonly) double doubleValueForSelectedSegment API_AVAILABLE(macos(10.10.3));
/// The color of the selected segment's bezel, or nil for the system's.
@property (nullable, copy) NSColor *selectedSegmentBezelColor API_AVAILABLE(macos(10.12.2)) API_UNAVAILABLE(macCatalyst);
/// Sets how a segment's content is aligned.
- (void)setAlignment:(NSTextAlignment)alignment forSegment:(NSInteger)segment API_AVAILABLE(macos(10.13));
/// How a segment's content is aligned; centered unless set.
- (NSTextAlignment)alignmentForSegment:(NSInteger)segment API_AVAILABLE(macos(10.13));
/// How the segments share the control's width.
@property NSSegmentDistribution segmentDistribution API_AVAILABLE(macos(10.13));
/// Keeps the options for the control's layout.
- (void)compressWithPrioritizedCompressionOptions:(NSArray<NSUserInterfaceCompressionOptions *> *)prioritizedOptions API_AVAILABLE(macos(10.13));
/// The smallest size the segments take.
- (NSSize)minimumSizeWithPrioritizedCompressionOptions:(NSArray<NSUserInterfaceCompressionOptions *> *)prioritizedOptions API_AVAILABLE(macos(10.13));
/// The options last applied.
@property (readonly, copy) NSUserInterfaceCompressionOptions *activeCompressionOptions API_AVAILABLE(macos(10.13));
/// The shape of the border.
@property NSControlBorderShape borderShape API_AVAILABLE(macos(26.0));

@end

NS_ASSUME_NONNULL_END
