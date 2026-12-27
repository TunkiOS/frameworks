#import <Foundation/Foundation.h>
#import <UIKit/UIBarButtonItem.h>
#import <UIKit/UISegmentedControl.h>

NS_ASSUME_NONNULL_BEGIN

/// The looks a segmented control could have before iOS 7.
typedef NS_ENUM(NSInteger, UISegmentedControlStyle) {
    /// Large and plain.
    UISegmentedControlStylePlain,
    /// Large with a border.
    UISegmentedControlStyleBordered,
    /// Small, for a bar, following the tint.
    UISegmentedControlStyleBar,
    /// Large and raised, following the tint.
    UISegmentedControlStyleBezeled,
} API_DEPRECATED("The segmentedControlStyle property no longer has any effect", ios(2.0, 7.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);

@interface UISegmentedControl (UISegmentedControlStyle)
/// The look asked for, which has no effect: setting it changes nothing, and it always reads as 5.
@property (nonatomic) UISegmentedControlStyle segmentedControlStyle API_DEPRECATED("The segmentedControlStyle property no longer has any effect", ios(2.0, 7.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
@end

NS_ASSUME_NONNULL_END
