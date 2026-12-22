#import <UIKit/UIView.h>

NS_ASSUME_NONNULL_BEGIN

@class UIColor, UIImage;

/// How a progress view is drawn.
typedef NS_ENUM(NSInteger, UIProgressViewStyle) {
    /// The ordinary bar.
    UIProgressViewStyleDefault,
    /// A bar for a toolbar.
    UIProgressViewStyleBar API_UNAVAILABLE(tvos),
} API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIProgressView.Style);

/// A bar that fills from left to right as a task goes on.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(watchos)
@interface UIProgressView : UIView

- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a progress view; its height is always the bar's own.
- (instancetype)initWithFrame:(CGRect)frame NS_DESIGNATED_INITIALIZER;
/// Reading a progress view from an archive is not written yet.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Makes a progress view of a style.
- (instancetype)initWithProgressViewStyle:(UIProgressViewStyle)style;

/// How the bar is drawn.
@property (nonatomic) UIProgressViewStyle progressViewStyle;
/// How full the bar is, kept between 0 and 1.
@property (nonatomic) float progress;
/// The filled part's color.
@property (nonatomic, strong, nullable) UIColor *progressTintColor API_AVAILABLE(ios(5.0));
/// The empty part's color.
@property (nonatomic, strong, nullable) UIColor *trackTintColor API_AVAILABLE(ios(5.0));
/// Images for the filled and the empty part.
@property (nonatomic, strong, nullable) UIImage *progressImage API_AVAILABLE(ios(5.0));
@property (nonatomic, strong, nullable) UIImage *trackImage API_AVAILABLE(ios(5.0));
/// Sets how full the bar is.
- (void)setProgress:(float)progress animated:(BOOL)animated API_AVAILABLE(ios(5.0));
/// A progress object the bar follows: setting one takes its fraction completed.
@property (nonatomic, strong, nullable) NSProgress *observedProgress API_AVAILABLE(ios(9.0));

@end

NS_ASSUME_NONNULL_END
