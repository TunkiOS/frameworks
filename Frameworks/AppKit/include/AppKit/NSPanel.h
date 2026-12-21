#import <AppKit/NSWindow.h>

NS_ASSUME_NONNULL_BEGIN

/// A window that serves another: an inspector, a palette or a dialog. It
/// may float above other windows, and it does not become the main window.
@interface NSPanel : NSWindow

/// Whether the panel floats above ordinary windows.
@property (getter=isFloatingPanel) BOOL floatingPanel;
/// Whether the panel becomes key only when a view in it needs typing.
@property BOOL becomesKeyOnlyIfNeeded;
/// Whether the panel takes events while another window runs modally.
@property BOOL worksWhenModal;

@end

NS_ASSUME_NONNULL_END
