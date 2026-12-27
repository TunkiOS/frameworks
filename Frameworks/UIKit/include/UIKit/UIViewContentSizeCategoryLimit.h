#import <Foundation/Foundation.h>
#import <UIKit/UIInterface.h>
#import <UIKit/UIView.h>

NS_ASSUME_NONNULL_BEGIN

/// Bounds on the text size a view and what is in it get, for an interface that cannot grow, or shrink, without end.
@interface UIView (UIContentSizeCategoryLimit)
/// The smallest category the view takes from what holds it, or nil for no such bound.
@property (nonatomic, copy, nullable) UIContentSizeCategory minimumContentSizeCategory API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
/// The largest category the view takes from what holds it, or nil for no such bound.
@property (nonatomic, copy, nullable) UIContentSizeCategory maximumContentSizeCategory API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
/// A text for debugging that lists the category of each view from the top one down to this one.
@property (nonatomic, copy, readonly) NSString *appliedContentSizeCategoryLimitsDescription API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
@end

NS_ASSUME_NONNULL_END
