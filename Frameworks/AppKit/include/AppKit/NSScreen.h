#import <Foundation/Foundation.h>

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

NS_ASSUME_NONNULL_END
