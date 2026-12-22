#import <UIKit/UIView.h>

NS_ASSUME_NONNULL_BEGIN

@class UIColor;

/// The size of an activity indicator.
typedef NS_ENUM(NSInteger, UIActivityIndicatorViewStyle) {
    /// The small one, 20 points across.
    UIActivityIndicatorViewStyleMedium API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) = 100,
    /// The big one, 37 points across.
    UIActivityIndicatorViewStyleLarge API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) = 101,
    /// Older names of the big and the small ones.
    UIActivityIndicatorViewStyleWhiteLarge API_DEPRECATED_WITH_REPLACEMENT("UIActivityIndicatorViewStyleLarge", ios(2.0, 13.0), tvos(9.0, 13.0)) API_UNAVAILABLE(visionos, watchos) = 0,
    UIActivityIndicatorViewStyleWhite API_DEPRECATED_WITH_REPLACEMENT("UIActivityIndicatorViewStyleMedium", ios(2.0, 13.0), tvos(9.0, 13.0)) API_UNAVAILABLE(visionos, watchos) = 1,
    UIActivityIndicatorViewStyleGray API_DEPRECATED_WITH_REPLACEMENT("UIActivityIndicatorViewStyleMedium", ios(2.0, 13.0)) API_UNAVAILABLE(tvos, visionos, watchos) = 2,
} API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIActivityIndicatorView.Style);

/// A spinner that shows a task is going on; hidden while stopped, unless told otherwise.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(watchos)
@interface UIActivityIndicatorView : UIView

/// Makes an indicator of a style, sized for it.
- (instancetype)initWithActivityIndicatorStyle:(UIActivityIndicatorViewStyle)style NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(style:));
- (instancetype)initWithFrame:(CGRect)frame NS_DESIGNATED_INITIALIZER;
/// Reading an indicator from an archive is not written yet.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The indicator's size.
@property (nonatomic) UIActivityIndicatorViewStyle activityIndicatorViewStyle NS_SWIFT_NAME(style);
/// Whether the indicator hides while it is stopped; YES to start with.
@property (nonatomic) BOOL hidesWhenStopped;
/// The spokes' color; nil brings back the default.
@property (null_resettable, readwrite, nonatomic, strong) UIColor *color API_AVAILABLE(ios(5.0));

/// Starts the spinning and shows the indicator.
- (void)startAnimating;
/// Stops the spinning, hiding the indicator if it hides when stopped.
- (void)stopAnimating;
/// Whether it is spinning.
@property (nonatomic, readonly, getter=isAnimating) BOOL animating;

@end

NS_ASSUME_NONNULL_END
