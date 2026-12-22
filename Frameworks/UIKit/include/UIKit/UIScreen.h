#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

/// A display, described by its size in points and the pixels in each point.
/// Only the state is here: nothing is drawn to it.
NS_SWIFT_UI_ACTOR
@interface UIScreen : NSObject

/// Not available: use the main screen.
- (instancetype)init NS_UNAVAILABLE;

/// The screen the app runs on; a phone-sized one, 390 by 844 points at
/// three pixels a point, until it is configured.
@property (class, nonatomic, readonly) UIScreen *mainScreen NS_SWIFT_NAME(main);
/// Every screen the app can use; just the main one.
@property (class, nonatomic, readonly) NSArray<UIScreen *> *screens;

/// The screen's rectangle in points, with its origin at zero.
@property (nonatomic, readonly) CGRect bounds;
/// The screen's rectangle in pixels.
@property (nonatomic, readonly) CGRect nativeBounds;
/// Pixels in a point, as content is drawn.
@property (nonatomic, readonly) CGFloat scale;
/// Pixels in a point, as the display shows them.
@property (nonatomic, readonly) CGFloat nativeScale;
/// The highest rate at which the screen can refresh; always 60 for now.
@property (readonly) NSInteger maximumFramesPerSecond;

/// Gives the screen a size in points and a scale, for the code that knows
/// the real display (and the tests).
- (void)_compatConfigureWithBounds:(CGRect)bounds scale:(CGFloat)scale;

@end

NS_ASSUME_NONNULL_END
