#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// What a tracking area reports and when: the bits combine. One of the
/// reporting kinds and one of the active-when kinds should be present.
typedef NS_OPTIONS(NSUInteger, NSTrackingAreaOptions) {
    /// Report the pointer entering and leaving the area.
    NSTrackingMouseEnteredAndExited = 0x01,
    /// Report the pointer moving inside the area.
    NSTrackingMouseMoved = 0x02,
    /// Ask the owner to update the cursor when it is inside the area.
    NSTrackingCursorUpdate = 0x04,
    /// Active while the owner is the first responder of its window.
    NSTrackingActiveWhenFirstResponder = 0x10,
    /// Active while the window is the key window.
    NSTrackingActiveInKeyWindow = 0x20,
    /// Active while the application is the active one.
    NSTrackingActiveInActiveApp = 0x40,
    /// Active at all times, even when another application is in front.
    NSTrackingActiveAlways = 0x80,
    /// Treat the pointer as already inside when the area is first added.
    NSTrackingAssumeInside = 0x100,
    /// The area is the owner view's visible rectangle, whatever its rect says.
    NSTrackingInVisibleRect = 0x200,
    /// Keep reporting while a mouse button is held down.
    NSTrackingEnabledDuringMouseDrag = 0x400,
} NS_SWIFT_NAME(NSTrackingArea.Options);

/// A rectangle of a view that the window watches the pointer in. Here it is
/// plain state: the rectangle, the options, the owner that hears about the
/// pointer, and a dictionary the owner attached. The window sends the owner
/// the enter and exit messages when it routes those events.
NS_SWIFT_UI_ACTOR
@interface NSTrackingArea : NSObject <NSCopying, NSCoding>

/// Reads an area from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Makes an area. The owner is not retained, so it must outlive the area or remove it.
- (instancetype)initWithRect:(NSRect)rect
                     options:(NSTrackingAreaOptions)options
                       owner:(nullable id)owner
                    userInfo:(nullable NSDictionary *)userInfo NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

/// The area's rectangle, in the owner view's coordinates.
@property (readonly) NSRect rect;
/// What the area reports and when it is active.
@property (readonly) NSTrackingAreaOptions options;
/// The object that receives the messages, or nil.
@property (nullable, readonly, weak) id owner;
/// The dictionary given when the area was made.
@property (nullable, readonly, copy) NSDictionary *userInfo;

@end

NS_ASSUME_NONNULL_END
