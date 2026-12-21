#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSNib.h>
#import <AppKit/NSResponder.h>
#import <AppKit/NSStoryboard.h>
#import <AppKit/NSStoryboardSegue.h>
#import <AppKit/NSWindow.h>

@class NSViewController;

NS_ASSUME_NONNULL_BEGIN

/// The object in charge of one window: it holds the window, or the name of the
/// nib to load it from, stands in the responder chain after it, applies the
/// frame autosave name to it, and titles it after its document.
NS_SWIFT_UI_ACTOR
@interface NSWindowController : NSResponder <NSSeguePerforming>

/// Makes a controller for the window, which may be nil.
- (instancetype)initWithWindow:(nullable NSWindow *)window NS_DESIGNATED_INITIALIZER;
/// Makes a controller from an archive, as a storyboard's scene holds one.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Makes a controller whose window is in the nib of that name, owned by the controller.
- (instancetype)initWithWindowNibName:(NSNibName)windowNibName;
/// Makes a controller whose window is in the nib of that name, owned by the owner.
- (instancetype)initWithWindowNibName:(NSNibName)windowNibName owner:(id)owner;
/// Makes a controller whose window is in the nib at the path, owned by the owner.
- (instancetype)initWithWindowNibPath:(NSString *)windowNibPath owner:(id)owner;

/// The name of the nib the window is in.
@property (nullable, readonly, copy) NSNibName windowNibName;
/// The path of the nib the window is in, when one was given.
@property (nullable, readonly, copy) NSString *windowNibPath;
/// The nib's owner: the controller unless another was given.
@property (readonly, weak) id owner;
/// The name the window saves its frame under; given to the window when it is set.
@property (copy) NSWindowFrameAutosaveName windowFrameAutosaveName;
/// Whether the windows of new documents step down and right from the last one.
@property BOOL shouldCascadeWindows;
/// The document the window shows. Not retained.
@property (nullable, assign) id document;
/// Marks the window as having unsaved changes, or not.
- (void)setDocumentEdited:(BOOL)dirtyFlag;
/// Whether closing the window closes the document.
@property BOOL shouldCloseDocument;
/// Titles the window after the document's display name.
- (void)synchronizeWindowTitleWithDocumentName;
/// The window title for the document's display name: the name.
- (NSString *)windowTitleForDocumentDisplayName:(NSString *)displayName;
/// The window's content view controller.
@property (nullable, strong) NSViewController *contentViewController;
/// The window, loaded from the nib when first asked for.
@property (nullable, strong) NSWindow *window;
/// Whether the window has been loaded.
@property (readonly, getter=isWindowLoaded) BOOL windowLoaded;
/// Called before the window is loaded from the nib; does nothing.
- (void)windowWillLoad;
/// Called after the window is loaded from the nib; does nothing.
- (void)windowDidLoad;
/// Loads the window from the nib, with the owner as File's Owner.
- (void)loadWindow;
/// Closes the window.
- (void)close;
/// Shows the window and makes it key.
- (void)showWindow:(nullable id)sender;
/// Closes the window.
- (void)dismissController:(nullable id)sender;

/// The storyboard the controller came from.
@property (nullable, readonly, strong) NSStoryboard *storyboard;
/// Performs the storyboard segue of the identifier, from this controller.
- (void)performSegueWithIdentifier:(NSStoryboardSegueIdentifier)identifier sender:(nullable id)sender;
/// Told before a segue from this controller is performed.
- (void)prepareForSegue:(NSStoryboardSegue *)segue sender:(nullable id)sender;
/// Whether the segue of the identifier should be performed; yes by default.
- (BOOL)shouldPerformSegueWithIdentifier:(NSStoryboardSegueIdentifier)identifier sender:(nullable id)sender;

/// The items shown when the window is shared; none until set.
@property (nullable, copy) NSArray<id<NSPreviewRepresentableActivityItem>> *previewRepresentableActivityItems API_AVAILABLE(macos(13.2)) API_UNAVAILABLE(ios);
@end

/// The factory method of windows for a view controller, declared apart because Swift sees it as an initializer.
@interface NSWindow (NSWindowControllerFactory)
/// Makes a titled, closable, minimizable and resizable window around the controller's view, titled after it.
+ (instancetype)windowWithContentViewController:(NSViewController *)contentViewController;
@end

NS_ASSUME_NONNULL_END
