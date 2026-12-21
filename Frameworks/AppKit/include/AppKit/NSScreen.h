#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSGraphics.h>

NS_ASSUME_NONNULL_BEGIN

/// A display, described by state alone: where it is in the global screen
/// coordinates (origin at the bottom left of the main screen, y up), the
/// area free of the menu bar and dock, and its pixel density. Until a
/// platform backend describes the real displays, there is one standard one.
NS_SWIFT_UI_ACTOR
@interface NSScreen : NSObject

- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// The screens, the main one first.
@property (class, readonly, copy) NSArray<NSScreen *> *screens;
/// The screen that has the menu bar, and the key window by default.
@property (class, nullable, readonly, strong) NSScreen *mainScreen NS_SWIFT_NAME(main);
/// The screen with the greatest color depth; the main one here.
@property (class, nullable, readonly, strong) NSScreen *deepestScreen NS_SWIFT_NAME(deepest);

/// The whole screen, in screen coordinates.
@property (readonly) NSRect frame;
/// The part of the screen free of the menu bar and dock.
@property (readonly) NSRect visibleFrame;
/// How many pixels make a point on this screen.
@property (readonly) CGFloat backingScaleFactor;
/// The name of the display.
@property (readonly, copy) NSString *localizedName;
/// The fastest rate the screen refreshes at, in frames per second.
@property (readonly) NSInteger maximumFramesPerSecond;
/// Scales a rectangle from points to pixels by the backing scale factor.
- (NSRect)convertRectToBacking:(NSRect)rect NS_SWIFT_NAME(convertRectToBacking(_:));
/// The inverse of convertRectToBacking:.
- (NSRect)convertRectFromBacking:(NSRect)rect NS_SWIFT_NAME(convertRectFromBacking(_:));

/// For a platform backend: describes this screen. Nothing else changes it.
- (void)_compatSetFrame:(NSRect)frame
           visibleFrame:(NSRect)visibleFrame
     backingScaleFactor:(CGFloat)scale
          localizedName:(NSString *)name
 maximumFramesPerSecond:(NSInteger)framesPerSecond NS_SWIFT_NAME(_compatSet(frame:visibleFrame:backingScaleFactor:localizedName:maximumFramesPerSecond:));
/// For a platform backend: replaces the list of screens, the first being the main one.
+ (void)_compatSetScreens:(NSArray<NSScreen *> *)screens NS_SWIFT_NAME(_compatSet(screens:));

@end

@class CADisplayLink, NSColorSpace;

@interface NSScreen (NSScreenMore)
/// Whether each screen has its own spaces; no.
@property (class, readonly) BOOL screensHaveSeparateSpaces API_AVAILABLE(macos(10.9));
/// The screen's depth: 8 bits a sample of RGB.
@property (readonly) NSWindowDepth depth;
/// The screen's size, resolution, colour space, bits a sample and number.
@property (readonly, copy) NSDictionary<NSDeviceDescriptionKey, id> *deviceDescription;
/// The screen's colour space: sRGB.
@property (nullable, readonly, strong) NSColorSpace *colorSpace API_AVAILABLE(macos(10.6));
/// The rectangle with its edges moved onto whole pixels of the screen by the options.
- (NSRect)backingAlignedRect:(NSRect)rect options:(NSAlignmentOptions)options API_AVAILABLE(macos(10.7));
/// The part of the screen hidden by a camera housing; none.
@property (readonly) NSEdgeInsets safeAreaInsets API_AVAILABLE(macos(12.0));
/// The space left of a camera housing; none.
@property (readonly) NSRect auxiliaryTopLeftArea API_AVAILABLE(macos(12.0)) NS_REFINED_FOR_SWIFT;
/// The space right of a camera housing; none.
@property (readonly) NSRect auxiliaryTopRightArea API_AVAILABLE(macos(12.0)) NS_REFINED_FOR_SWIFT;
/// The largest colour component value shown now: 1, as there is no extended range.
@property (readonly) CGFloat maximumExtendedDynamicRangeColorComponentValue API_AVAILABLE(macos(10.11));
/// The largest colour component value the screen could show: 1.
@property (readonly) CGFloat maximumPotentialExtendedDynamicRangeColorComponentValue API_AVAILABLE(macos(10.15));
/// The largest reference colour component value: 0, as the screen has no reference mode.
@property (readonly) CGFloat maximumReferenceExtendedDynamicRangeColorComponentValue API_AVAILABLE(macos(10.15));
/// The shortest time between frames: one over the refresh rate.
@property (readonly) NSTimeInterval minimumRefreshInterval API_AVAILABLE(macos(12.0));
/// The longest time between frames: one over the refresh rate.
@property (readonly) NSTimeInterval maximumRefreshInterval API_AVAILABLE(macos(12.0));
/// The step between refresh intervals; none.
@property (readonly) NSTimeInterval displayUpdateGranularity API_AVAILABLE(macos(12.0));
/// When the screen last showed a frame: now, by the system's uptime.
@property (readonly) NSTimeInterval lastDisplayUpdateTimestamp API_AVAILABLE(macos(12.0));
/// The depths windows on the screen can have, ending with a zero.
@property (readonly) const NSWindowDepth *supportedWindowDepths NS_RETURNS_INNER_POINTER;
/// Whether the screen can show the colours of the gamut: sRGB always, P3 on a wide-gamut screen.
- (BOOL)canRepresentDisplayGamut:(NSDisplayGamut)displayGamut API_AVAILABLE(macos(10.12));
/// The number Core Graphics knows the display by: the screen number of its device description.
@property (readonly) CGDirectDisplayID CGDirectDisplayID API_AVAILABLE(macos(26.0)) NS_REFINED_FOR_SWIFT;
/// What touch input the screen takes; none.
@property (readonly) NSScreenTouchCapabilities touchCapabilities API_AVAILABLE(macos(27.0));
/// A display link that calls the selector on the target as the screen refreshes.
- (CADisplayLink *)displayLinkWithTarget:(id)target selector:(SEL)selector NS_SWIFT_NAME(displayLink(target:selector:)) API_AVAILABLE(macos(14.0));
@end

/// Members the SDK deprecated before Swift could call them; written in Objective-C.
@interface NSScreen (NSScreenDeprecated)
/// The scale from user space to points: 1.
- (CGFloat)userSpaceScaleFactor API_DEPRECATED("Use -convertRectToBacking: or -backingScaleFactor instead", macos(10.4,10.7));
@end

NS_ASSUME_NONNULL_END
