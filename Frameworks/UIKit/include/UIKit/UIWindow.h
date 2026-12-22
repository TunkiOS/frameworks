#import <UIKit/UIView.h>
#import <UIKit/UIScreen.h>

@class UIViewController;

NS_ASSUME_NONNULL_BEGIN

/// How far in front a window is: higher levels are in front of lower ones.
typedef CGFloat UIWindowLevel NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(UIWindow.Level);

/// The top of a view hierarchy: a view that can be key, keeps its own first
/// responder, and is where touch events enter the views.
NS_SWIFT_UI_ACTOR
@interface UIWindow : UIView

/// Makes a hidden window the size of the main screen.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a hidden window with a frame in screen coordinates.
- (instancetype)initWithFrame:(CGRect)frame NS_DESIGNATED_INITIALIZER;
/// Reading a window from an archive is not written yet; it stops the
/// program.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The screen the window is on; the main screen unless another is set.
@property (nonatomic, strong) UIScreen *screen;
/// The window's depth order among windows.
@property (nonatomic) UIWindowLevel windowLevel;
/// The controller whose view fills the window; setting one takes the old
/// one's view out, puts the new one's in, and runs the appearance calls if
/// the window is shown.
@property (nullable, nonatomic, strong) UIViewController *rootViewController;
/// Whether this is the window that receives keyboard input.
@property (nonatomic, readonly, getter=isKeyWindow) BOOL keyWindow;
/// Makes the window the key one; the previous key window resigns.
- (void)makeKeyWindow;
/// Makes the window the key one and shows it.
- (void)makeKeyAndVisible;
/// Called as the window becomes the key window; does nothing unless a
/// subclass overrides it.
- (void)becomeKeyWindow;
/// Called as the window stops being the key window; does nothing unless
/// a subclass overrides it.
- (void)resignKeyWindow;

/// Sends an event to the views: a touch is hit-tested against the window's
/// views when it begins, goes first to the gesture recognizers of the hit
/// view and its superviews, and then to the hit view until it ends, unless
/// a recognizer holds it back or cancels it.
- (void)sendEvent:(UIEvent *)event NS_SWIFT_NAME(sendEvent(_:));

/// Conversions between the coordinates of two windows; nil is the screen.
- (CGPoint)convertPoint:(CGPoint)point toWindow:(nullable UIWindow *)window NS_SWIFT_NAME(convert(_:to:));
/// A point in another window's coordinates, or the screen's for nil, in
/// this window's.
- (CGPoint)convertPoint:(CGPoint)point fromWindow:(nullable UIWindow *)window NS_SWIFT_NAME(convert(_:from:));
/// A rectangle in this window's coordinates, in another window's or, for
/// nil, the screen's.
- (CGRect)convertRect:(CGRect)rect toWindow:(nullable UIWindow *)window NS_SWIFT_NAME(convert(_:to:));
/// A rectangle in another window's coordinates, or the screen's for nil,
/// in this window's.
- (CGRect)convertRect:(CGRect)rect fromWindow:(nullable UIWindow *)window NS_SWIFT_NAME(convert(_:from:));

@end

NS_ASSUME_NONNULL_END
