#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

@class NSView;

/// One finger on a trackpad or a Touch Bar, as an event reports it at one moment.
API_AVAILABLE(macos(10.6)) NS_SWIFT_SENDABLE
@interface NSTouch : NSObject <NSCopying>
/// What stays the same for the finger from the touch's start to its end.
@property (readonly, strong) id<NSObject, NSCopying> identity;
/// Where the touch is in its life: begun, moved, still, ended or cancelled.
@property (readonly) NSTouchPhase phase;
/// The place on the device, from 0 to 1 on each axis with the origin at the bottom left.
@property (readonly) NSPoint normalizedPosition; 
/// Whether the finger rests on the device without taking part.
@property (readonly, getter=isResting) BOOL resting;
/// The device the touch is on.
@property (nullable, readonly, strong) id device; 
/// The size of the device, in points.
@property (readonly) NSSize deviceSize;
@end

@interface NSTouch (NSTouchBar)
/// Whether the touch is on a screen, as on the Touch Bar, or on a trackpad.
@property(readonly) NSTouchType type API_AVAILABLE(macos(10.12.2));
/// Where a direct touch is, in the view's coordinates, or the window's for nil.
- (NSPoint)locationInView:(nullable NSView *)view API_AVAILABLE(macos(10.12.2));
/// Where a direct touch was at the event before, in the view's coordinates, or the window's for nil.
- (NSPoint)previousLocationInView:(nullable NSView *)view API_AVAILABLE(macos(10.12.2));
@end

NS_ASSUME_NONNULL_END
