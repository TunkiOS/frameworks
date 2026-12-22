#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <QuartzCore/QuartzCore.h>
#import <UIKit/UIEdgeInsets.h>
#import <UIKit/UITraitCollection.h>

NS_ASSUME_NONNULL_BEGIN

@class UIScreen;

@class UIView;

/// How a screen avoids losing its edges on a display that overscans.
typedef NS_ENUM(NSInteger, UIScreenOverscanCompensation) {
    /// The picture is scaled down.
    UIScreenOverscanCompensationScale,
    /// The bounds are inset.
    UIScreenOverscanCompensationInsetBounds,
    /// Nothing is done; the insets say how far to stay in.
    UIScreenOverscanCompensationNone API_AVAILABLE(ios(9.0), macCatalyst(13.1)),
    /// The old name of none.
    UIScreenOverscanCompensationInsetApplicationFrame API_DEPRECATED("", ios(5.0, 9.0), macCatalyst(13.1, 13.1)) = 2,
} NS_SWIFT_NAME(UIScreen.OverscanCompensation);

/// Whether the screen shows colors as a reference display.
typedef NS_ENUM(NSInteger, UIScreenReferenceDisplayModeStatus) {
    UIScreenReferenceDisplayModeStatusNotSupported API_AVAILABLE(ios(16.0), macCatalyst(16.0)),
    UIScreenReferenceDisplayModeStatusNotEnabled API_AVAILABLE(ios(16.0), macCatalyst(16.0)),
    UIScreenReferenceDisplayModeStatusLimited API_AVAILABLE(ios(16.0), macCatalyst(16.0)),
    UIScreenReferenceDisplayModeStatusEnabled API_AVAILABLE(ios(16.0), macCatalyst(16.0)),
} NS_SWIFT_NAME(UIScreen.ReferenceDisplayModeStatus) API_AVAILABLE(ios(16.0), macCatalyst(16.0));

/// A display, described by its size in points and the pixels in each point.
/// Only the state is here: nothing is drawn to it.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(2.0), macCatalyst(13.1))
@interface UIScreen : NSObject <UITraitEnvironment>

/// Not available: use the main screen.
- (instancetype)init NS_UNAVAILABLE;

/// The screen the app runs on.
@property (class, nonatomic, readonly) UIScreen *mainScreen NS_SWIFT_NAME(main) API_DEPRECATED("", ios(2.0, 26.0), macCatalyst(13.1, 26.0));
/// Every screen the app can use; just the main one.
@property (class, nonatomic, readonly) NSArray<UIScreen *> *screens API_DEPRECATED("", ios(3.2, 16.0), macCatalyst(13.1, 16.0));

/// The screen's rectangle in points, with its origin at zero.
@property (nonatomic, readonly) CGRect bounds API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// The screen's rectangle in pixels.
@property (nonatomic, readonly) CGRect nativeBounds API_AVAILABLE(ios(8.0), macCatalyst(13.1));
/// Pixels in a point, as content is drawn.
@property (nonatomic, readonly) CGFloat scale API_AVAILABLE(ios(4.0), macCatalyst(13.1));
/// Pixels in a point, as the display shows them.
@property (nonatomic, readonly) CGFloat nativeScale API_AVAILABLE(ios(8.0), macCatalyst(13.1));
/// The highest rate at which the screen can refresh.
@property (readonly) NSInteger maximumFramesPerSecond API_AVAILABLE(ios(10.3), macCatalyst(13.1));

/// The screen's traits: its scale, a regular size in both directions, the
/// device's idiom, and the system's appearance.
@property (nonatomic, readonly) UITraitCollection *traitCollection;
/// Called after the traits changed; nothing to do here.
- (void)traitCollectionDidChange:(nullable UITraitCollection *)previousTraitCollection;

/// The brightness from 0 to 1, kept as set; one to start.
@property (nonatomic) CGFloat brightness API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// Whether dimming below the hardware's lowest is done in software; kept as set.
@property (nonatomic) BOOL wantsSoftwareDimming API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// How the screen deals with overscan; kept as set.
@property (nonatomic) UIScreenOverscanCompensation overscanCompensation API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// How far to stay in from the edges: none here.
@property (nonatomic, readonly) UIEdgeInsets overscanCompensationInsets API_AVAILABLE(ios(9.0), macCatalyst(13.1));
/// The screen this one mirrors: none.
@property (nullable, nonatomic, readonly, strong) UIScreen *mirroredScreen API_AVAILABLE(ios(4.3), macCatalyst(13.1));
/// Whether the screen is being recorded or mirrored: never here.
@property (nonatomic, readonly, getter=isCaptured) BOOL captured API_DEPRECATED("", ios(11.0, 100000.0), macCatalyst(13.1, 100000.0));
/// The delay from drawing to light, in seconds: none known.
@property (nonatomic, readonly) CFTimeInterval calibratedLatency API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// Not a reference display.
@property (nonatomic, readonly) UIScreenReferenceDisplayModeStatus referenceDisplayModeStatus API_AVAILABLE(ios(16.0), macCatalyst(16.0));
/// Brightness above standard white the screen can show now: none.
@property (nonatomic, readonly) CGFloat currentEDRHeadroom API_AVAILABLE(ios(16.0), macCatalyst(16.0));
/// The most brightness above standard white the screen could show: none.
@property (nonatomic, readonly) CGFloat potentialEDRHeadroom API_AVAILABLE(ios(16.0), macCatalyst(16.0));
/// The view with focus: none, as nothing here takes focus.
@property (nullable, nonatomic, weak, readonly) UIView *focusedView API_DEPRECATED("", ios(9.0, 15.0), macCatalyst(13.1, 15.0));
/// Whether focus is used: no.
@property (readonly, nonatomic) BOOL supportsFocus API_DEPRECATED("", ios(9.0, 15.0), macCatalyst(13.1, 15.0));
/// The screen's bounds less the status bar.
@property (nonatomic, readonly) CGRect applicationFrame API_DEPRECATED("", ios(2.0, 9.0), macCatalyst(13.1, 13.1));
/// A display link that calls the target in step with the screen.
- (nullable CADisplayLink *)displayLinkWithTarget:(id)target selector:(SEL)sel NS_SWIFT_NAME(displayLink(target:selector:)) API_DEPRECATED("", ios(4.0, 27.0), macCatalyst(13.1, 27.0));
/// A view showing what is on the screen now.
- (UIView *)snapshotViewAfterScreenUpdates:(BOOL)afterUpdates API_AVAILABLE(ios(7.0), macCatalyst(13.1));

/// Gives the screen a size in points and a scale, for the code that knows
/// the real display (and the tests).
- (void)_compatConfigureWithBounds:(CGRect)bounds scale:(CGFloat)scale;

@end

NS_ASSUME_NONNULL_END
