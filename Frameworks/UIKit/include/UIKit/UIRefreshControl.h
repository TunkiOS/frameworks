#import <UIKit/UIControl.h>

NS_ASSUME_NONNULL_BEGIN

@class UIColor;

/// A control at the top of a scroll view that a pull starts refreshing; it sends value changed
/// when the user starts it.
API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UIRefreshControl : UIControl

/// Makes a control of the default size, 320 by 60 points; a scroll view it is given to sizes it.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a control with a frame.
- (instancetype)initWithFrame:(CGRect)frame NS_DESIGNATED_INITIALIZER;
/// Reading a refresh control from an archive is not written yet.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// Whether a refresh is going on.
@property (nonatomic, readonly, getter=isRefreshing) BOOL refreshing;
/// The color of the spinner; nil until one is set.
@property (null_resettable, nonatomic, strong) UIColor *tintColor;
/// The text under the spinner.
@property (nullable, nonatomic, strong) NSAttributedString *attributedTitle;

/// Starts refreshing, as a pull would, without sending an action.
- (void)beginRefreshing API_AVAILABLE(ios(6.0));
/// Stops refreshing and lets the scroll view's content return.
- (void)endRefreshing API_AVAILABLE(ios(6.0));

@end

NS_ASSUME_NONNULL_END
