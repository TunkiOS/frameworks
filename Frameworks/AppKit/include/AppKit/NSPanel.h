#import <Foundation/Foundation.h>
#import <AppKit/NSWindow.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// A window that helps another: an inspector, a palette or a utility.
NS_SWIFT_UI_ACTOR
@interface NSPanel : NSWindow

/// Makes a panel whose content area is the rectangle, in screen coordinates.
- (instancetype)initWithContentRect:(NSRect)contentRect
                          styleMask:(NSWindowStyleMask)style
                            backing:(NSBackingStoreType)backingStoreType
                              defer:(BOOL)flag NS_DESIGNATED_INITIALIZER;
/// Makes a panel on the screen; nil leaves it to the main screen.
- (instancetype)initWithContentRect:(NSRect)contentRect
                          styleMask:(NSWindowStyleMask)style
                            backing:(NSBackingStoreType)backingStoreType
                              defer:(BOOL)flag
                             screen:(nullable NSScreen *)screen NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

/// Whether the panel floats above ordinary windows.
@property (getter=isFloatingPanel) BOOL floatingPanel;
/// Whether the panel takes the keyboard only when a view in it needs it.
@property BOOL becomesKeyOnlyIfNeeded;
/// Whether the panel takes events while a modal window runs.
@property BOOL worksWhenModal;

@end

NS_ASSUME_NONNULL_END
