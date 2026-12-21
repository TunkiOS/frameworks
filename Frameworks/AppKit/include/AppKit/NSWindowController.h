#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSNib.h>
#import <AppKit/NSResponder.h>
#import <AppKit/NSStoryboard.h>
#import <AppKit/NSStoryboardSegue.h>

NS_ASSUME_NONNULL_BEGIN

@class NSWindow, NSViewController;

/// Manages a window, loaded on first use from a nib or given directly.
NS_SWIFT_UI_ACTOR
@interface NSWindowController : NSResponder

/// Makes a controller of the window.
- (instancetype)initWithWindow:(nullable NSWindow *)window NS_DESIGNATED_INITIALIZER;
/// Makes a controller from an archive, as a storyboard's scene holds one.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Makes a controller whose window is in the nib of that name, with the controller as File's Owner.
- (instancetype)initWithWindowNibName:(NSNibName)windowNibName;
/// Makes a controller whose window is in the nib of that name, with the owner as File's Owner.
- (instancetype)initWithWindowNibName:(NSNibName)windowNibName owner:(id)owner;

/// The name of the nib the window is loaded from.
@property (nullable, copy, readonly) NSNibName windowNibName;
/// File's Owner of the window's nib.
@property (weak, readonly) id owner;
/// The window, loaded from the nib the first time it is asked for.
@property (nullable, strong) NSWindow *window;
/// Whether the window has been loaded.
@property (getter=isWindowLoaded, readonly) BOOL windowLoaded NS_SWIFT_NAME(isWindowLoaded);
/// The controller of the window's content.
@property (nullable, strong) NSViewController *contentViewController;
/// The storyboard the controller came from.
@property (nullable, readonly, strong) NSStoryboard *storyboard;
/// Whether windows the controller shows are placed below and to the right of the last one.
@property BOOL shouldCascadeWindows;

/// Told before the window is loaded from the nib.
- (void)windowWillLoad;
/// Told after the window has been loaded from the nib.
- (void)windowDidLoad;
/// Loads the window from the nib.
- (void)loadWindow;
/// Closes the window.
- (void)close;
/// Brings the window to the front and makes it key.
- (void)showWindow:(nullable id)sender;

/// Performs the storyboard segue of the identifier, from this controller.
- (void)performSegueWithIdentifier:(NSStoryboardSegueIdentifier)identifier sender:(nullable id)sender;
/// Told before a segue from this controller is performed.
- (void)prepareForSegue:(NSStoryboardSegue *)segue sender:(nullable id)sender;
/// Whether the segue of the identifier should be performed; yes by default.
- (BOOL)shouldPerformSegueWithIdentifier:(NSStoryboardSegueIdentifier)identifier sender:(nullable id)sender;

@end

NS_ASSUME_NONNULL_END
