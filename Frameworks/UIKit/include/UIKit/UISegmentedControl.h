#import <UIKit/UIControl.h>
#import <UIKit/UIBarCommon.h>

NS_ASSUME_NONNULL_BEGIN

@class UIImage, UIColor;

enum {
    /// The selected index when no segment is selected.
    UISegmentedControlNoSegment = -1
} API_UNAVAILABLE(watchos);

/// The place of a segment among the others, for appearance settings.
typedef NS_ENUM(NSInteger, UISegmentedControlSegment) {
    /// Any segment.
    UISegmentedControlSegmentAny = 0,
    /// The first segment.
    UISegmentedControlSegmentLeft = 1,
    /// A segment between the first and the last.
    UISegmentedControlSegmentCenter = 2,
    /// The last segment.
    UISegmentedControlSegmentRight = 3,
    /// The only segment.
    UISegmentedControlSegmentAlone = 4,
} API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UISegmentedControl.Segment);

/// A row of segments, each a title or an image, of which one can be selected.
API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(watchos)
NS_SWIFT_UI_ACTOR
@interface UISegmentedControl : UIControl

- (instancetype)init NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithFrame:(CGRect)frame NS_DESIGNATED_INITIALIZER;
/// Reads a segmented control from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Makes a control with a segment for each string or image, sized to fit them.
- (instancetype)initWithItems:(nullable NSArray *)items NS_DESIGNATED_INITIALIZER;
/// Makes a control with a segment for each action, showing its title or image.
- (instancetype)initWithFrame:(CGRect)frame actions:(NSArray<UIAction *> *)actions API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);

/// Inserts a segment that shows and runs an action.
- (void)insertSegmentWithAction:(UIAction *)action atIndex:(NSUInteger)segment animated:(BOOL)animated NS_SWIFT_NAME(insertSegment(action:at:animated:)) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// Replaces a segment's action, title and image with an action's.
- (void)setAction:(UIAction *)action forSegmentAtIndex:(NSUInteger)segment API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// The action of a segment, if it has one.
- (nullable UIAction *)actionForSegmentAtIndex:(NSUInteger)segment API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// The index of the segment whose action has an identifier, or NSNotFound.
- (NSInteger)segmentIndexForActionIdentifier:(UIActionIdentifier)actionIdentifier NS_SWIFT_NAME(segmentIndex(identifiedBy:)) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);

/// Whether a tapped segment is selected only while touched.
@property (nonatomic, getter=isMomentary) BOOL momentary;
/// How many segments there are.
@property (nonatomic, readonly) NSUInteger numberOfSegments;
/// Whether segments without a width of their own are as wide as their content, rather than equal.
@property (nonatomic) BOOL apportionsSegmentWidthsByContent API_AVAILABLE(ios(5.0));

/// Inserts a titled segment; an index past the end appends.
- (void)insertSegmentWithTitle:(nullable NSString *)title atIndex:(NSUInteger)segment animated:(BOOL)animated;
/// Inserts a segment with an image; an index past the end appends.
- (void)insertSegmentWithImage:(nullable UIImage *)image atIndex:(NSUInteger)segment animated:(BOOL)animated;
/// Removes a segment; an index past the end removes the last.
- (void)removeSegmentAtIndex:(NSUInteger)segment animated:(BOOL)animated;
/// Removes every segment and the selection.
- (void)removeAllSegments;

/// A segment's title, which replaces its image.
- (void)setTitle:(nullable NSString *)title forSegmentAtIndex:(NSUInteger)segment;
- (nullable NSString *)titleForSegmentAtIndex:(NSUInteger)segment;
/// A segment's image, which replaces its title.
- (void)setImage:(nullable UIImage *)image forSegmentAtIndex:(NSUInteger)segment;
- (nullable UIImage *)imageForSegmentAtIndex:(NSUInteger)segment;
/// A segment's own width; zero or less lets the control choose.
- (void)setWidth:(CGFloat)width forSegmentAtIndex:(NSUInteger)segment;
- (CGFloat)widthForSegmentAtIndex:(NSUInteger)segment;
/// How far a segment's content is moved from its center.
- (void)setContentOffset:(CGSize)offset forSegmentAtIndex:(NSUInteger)segment;
- (CGSize)contentOffsetForSegmentAtIndex:(NSUInteger)segment;
/// Whether a segment can be tapped.
- (void)setEnabled:(BOOL)enabled forSegmentAtIndex:(NSUInteger)segment;
- (BOOL)isEnabledForSegmentAtIndex:(NSUInteger)segment;

/// The selected segment, or UISegmentedControlNoSegment.
@property (nonatomic) NSInteger selectedSegmentIndex;
/// The color of the selected segment; nil for the system's.
@property (nullable, nonatomic, strong) UIColor *selectedSegmentTintColor API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);

/// The text attributes of the titles in a state; a state without its own uses the normal state's.
- (void)setTitleTextAttributes:(nullable NSDictionary<NSAttributedStringKey, id> *)attributes forState:(UIControlState)state API_AVAILABLE(ios(5.0));
- (nullable NSDictionary<NSAttributedStringKey, id> *)titleTextAttributesForState:(UIControlState)state API_AVAILABLE(ios(5.0));

/// The background image of a state at a bar metrics; those for the default metrics take the place of the track and the
/// raised segment, and give the control its height.
- (void)setBackgroundImage:(nullable UIImage *)backgroundImage forState:(UIControlState)state barMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(5.0));
- (nullable UIImage *)backgroundImageForState:(UIControlState)state barMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(5.0));
/// The divider image between segments in two states at a bar metrics; the segments leave room for those of the default
/// metrics.
- (void)setDividerImage:(nullable UIImage *)dividerImage forLeftSegmentState:(UIControlState)leftState rightSegmentState:(UIControlState)rightState barMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(5.0));
- (nullable UIImage *)dividerImageForLeftSegmentState:(UIControlState)leftState rightSegmentState:(UIControlState)rightState barMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(5.0));
/// How far the content of a kind of segment moves at a bar metrics; that for any kind counts where the segment's own has none.
- (void)setContentPositionAdjustment:(UIOffset)adjustment forSegmentType:(UISegmentedControlSegment)leftCenterRightOrAlone barMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(5.0));
- (UIOffset)contentPositionAdjustmentForSegmentType:(UISegmentedControlSegment)leftCenterRightOrAlone barMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(5.0));

@end

NS_ASSUME_NONNULL_END
