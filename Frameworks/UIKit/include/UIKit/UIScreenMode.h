#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIScreen.h>
#import <UIKit/UIViewAnimation.h>

NS_ASSUME_NONNULL_BEGIN

@protocol UIFocusItem;

/// A resolution a screen can run at.
API_AVAILABLE(ios(3.2)) API_UNAVAILABLE(visionos, watchos) NS_SWIFT_SENDABLE
@interface UIScreenMode : NSObject
/// The width and height, in pixels.
@property (readonly, nonatomic) CGSize size;
/// The width of one pixel over its height.
@property (readonly, nonatomic) CGFloat pixelAspectRatio;
@end

/// The screen's modes and its coordinate spaces.
@interface UIScreen (UIScreenModes)
/// The modes the screen supports.
@property (nonatomic, readonly, copy) NSArray<UIScreenMode *> *availableModes API_AVAILABLE(ios(3.2)) API_UNAVAILABLE(tvos);
/// The mode the display prefers.
@property (nullable, nonatomic, readonly, strong) UIScreenMode *preferredMode API_AVAILABLE(ios(4.3)) API_UNAVAILABLE(tvos);
/// The mode in use; setting one the screen does not list is ignored.
@property (nullable, nonatomic, strong) UIScreenMode *currentMode API_AVAILABLE(ios(3.2));
/// The screen's coordinates as the interface is turned: the screen itself.
@property (readonly) id<UICoordinateSpace> coordinateSpace API_AVAILABLE(ios(8.0));
/// The screen's coordinates in its portrait-up orientation, whatever the interface's.
@property (readonly) id<UICoordinateSpace> fixedCoordinateSpace API_AVAILABLE(ios(8.0));
/// No longer reachable through the screen: asking raises an internal inconsistency exception.
@property (nonatomic, readonly, weak, nullable) id<UIFocusItem> focusedItem API_DEPRECATED("", ios(10.0, 15.0));
@end

/// A screen is a coordinate space: points of its bounds.
@interface UIScreen (UICoordinateSpace) <UICoordinateSpace>
@end

NS_ASSUME_NONNULL_END
