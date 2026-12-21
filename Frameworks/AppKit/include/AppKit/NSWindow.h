#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSAppearance.h>
#import <AppKit/NSEvent.h>
#import <AppKit/NSResponder.h>
#import <AppKit/NSScreen.h>
#import <AppKit/NSColor.h>
#import <AppKit/NSPasteboard.h>

NS_ASSUME_NONNULL_BEGIN

@class NSView;
@class NSBitmapImageRep;
@class NSViewController;
@class NSWindowController;
@protocol NSWindowDelegate;

/// Where a view is placed among its siblings, or a window among the others.
typedef NS_ENUM(NSInteger, NSWindowOrderingMode) {
    /// Directly above the other one.
    NSWindowAbove = 1,
    /// Directly below the other one.
    NSWindowBelow = -1,
    /// Out of the stack altogether.
    NSWindowOut = 0,
} NS_SWIFT_NAME(NSWindow.OrderingMode);

/// The parts a window has: the bits combine, and none is a bare rectangle.
typedef NS_OPTIONS(NSUInteger, NSWindowStyleMask) {
    /// A bare rectangle with no title bar or border.
    NSWindowStyleMaskBorderless = 0,
    /// A title bar.
    NSWindowStyleMaskTitled = 1 << 0,
    /// A close button.
    NSWindowStyleMaskClosable = 1 << 1,
    /// A minimize button.
    NSWindowStyleMaskMiniaturizable = 1 << 2,
    /// A resize control.
    NSWindowStyleMaskResizable = 1 << 3,
    /// A smaller title bar, as a utility panel has.
    NSWindowStyleMaskUtilityWindow = 1 << 4,
    /// A window that is a modal sheet of a document.
    NSWindowStyleMaskDocModalWindow = 1 << 6,
    /// A panel that does not activate the application.
    NSWindowStyleMaskNonactivatingPanel = 1 << 7,
    /// A textured background.
    NSWindowStyleMaskTexturedBackground = 1 << 8,
    /// A title bar and toolbar in one.
    NSWindowStyleMaskUnifiedTitleAndToolbar = 1 << 12,
    /// A dark translucent heads-up panel.
    NSWindowStyleMaskHUDWindow = 1 << 13,
    /// The window can go full screen.
    NSWindowStyleMaskFullScreen = 1 << 14,
    /// The content view extends under the title bar.
    NSWindowStyleMaskFullSizeContentView = 1 << 15,
} NS_SWIFT_NAME(NSWindow.StyleMask);

/// How a window's contents are kept; only buffered is used now.
typedef NS_ENUM(NSUInteger, NSBackingStoreType) {
    /// Kept in a buffer that is flushed to the screen.
    NSBackingStoreRetained = 0,
    /// Not kept: drawn straight to the screen.
    NSBackingStoreNonretained = 1,
    /// Kept in a buffer, the one to use.
    NSBackingStoreBuffered = 2,
} NS_SWIFT_NAME(NSWindow.BackingStoreType);

/// A window on the screen that holds a tree of views and routes events to
/// it. Here it is state: the frame, the content view, key and main status,
/// the first responder and the style. It shows nothing and listens to
/// nothing itself; a platform backend reads the state and feeds events in
/// through sendEvent:.
NS_SWIFT_UI_ACTOR
@interface NSWindow : NSResponder <NSAppearanceCustomization>


/// Makes a window whose content area is the rectangle, in screen coordinates.
- (instancetype)initWithContentRect:(NSRect)contentRect
                          styleMask:(NSWindowStyleMask)style
                            backing:(NSBackingStoreType)backingStoreType
                              defer:(BOOL)flag NS_DESIGNATED_INITIALIZER;
/// Makes a window on the screen; nil leaves it to the main screen.
- (instancetype)initWithContentRect:(NSRect)contentRect
                          styleMask:(NSWindowStyleMask)style
                            backing:(NSBackingStoreType)backingStoreType
                              defer:(BOOL)flag
                             screen:(nullable NSScreen *)screen NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithCoder:(NSCoder *)coder NS_UNAVAILABLE;

// MARK: Frame and content

/// The frame rectangle, title bar included, in screen coordinates.
@property (readonly) NSRect frame;
/// Moves and resizes the window and its content view to fit.
- (void)setFrame:(NSRect)frameRect display:(BOOL)flag;
/// Moves the bottom left corner of the frame.
- (void)setFrameOrigin:(NSPoint)point;
/// Moves the window so its top left corner is at the point.
- (void)setFrameTopLeftPoint:(NSPoint)point;
/// Resizes the content area, keeping the top left corner of the window.
- (void)setContentSize:(NSSize)size;
/// The frame the content rectangle needs for a window of the style.
+ (NSRect)frameRectForContentRect:(NSRect)contentRect styleMask:(NSWindowStyleMask)style NS_SWIFT_NAME(frameRect(forContentRect:styleMask:));
/// The content rectangle inside a frame of a window of the style.
+ (NSRect)contentRectForFrameRect:(NSRect)frameRect styleMask:(NSWindowStyleMask)style NS_SWIFT_NAME(contentRect(forFrameRect:styleMask:));
/// The frame this window needs for the content rectangle.
- (NSRect)frameRectForContentRect:(NSRect)contentRect NS_SWIFT_NAME(frameRect(forContentRect:));
/// The content rectangle inside a frame, for this window.
- (NSRect)contentRectForFrameRect:(NSRect)frameRect NS_SWIFT_NAME(contentRect(forFrameRect:));
/// The area views can lay out in, in window coordinates.
@property (readonly) NSRect contentLayoutRect;
/// The top of the view tree. Setting it takes it out of its old superview and fits it to the content area.
@property (nullable, strong) __kindof NSView *contentView;
/// The smallest size the user can resize to; kept, not enforced here.
@property NSSize minSize;
/// The largest size the user can resize to; kept, not enforced here.
@property NSSize maxSize;
/// The parts of the window. Changing it keeps the content rectangle.
@property NSWindowStyleMask styleMask;
/// The text in the title bar.
@property (copy) NSString *title;
/// The screen most of the window is on, or nil if there are none.
@property (nullable, readonly, strong) NSScreen *screen;
/// How many pixels make a point on the window's screen.
@property (readonly) CGFloat backingScaleFactor;
/// Converts a point from window coordinates to screen coordinates.
- (NSPoint)convertPointToScreen:(NSPoint)point NS_SWIFT_NAME(convertPoint(toScreen:));
/// Converts a point from screen coordinates to window coordinates.
- (NSPoint)convertPointFromScreen:(NSPoint)point NS_SWIFT_NAME(convertPoint(fromScreen:));
/// Converts a rectangle from window coordinates to screen coordinates.
- (NSRect)convertRectToScreen:(NSRect)rect NS_SWIFT_NAME(convertToScreen(_:));
/// Converts a rectangle from screen coordinates to window coordinates.
- (NSRect)convertRectFromScreen:(NSRect)rect NS_SWIFT_NAME(convertFromScreen(_:));

// MARK: Appearance

/// The opacity of the whole window, from 0 to 1.
@property CGFloat alphaValue;
/// The color the window is painted with before its views are drawn; the window background color by default.
@property (copy) NSColor *backgroundColor API_UNAVAILABLE(macCatalyst);
/// Whether the window is opaque. Yes by default.
@property (getter=isOpaque) BOOL opaque NS_SWIFT_NAME(isOpaque);
/// Whether the window has a shadow. Yes by default.
@property BOOL hasShadow;
/// Whether mouse events pass through the window.
@property BOOL ignoresMouseEvents;
/// Whether mouse-moved events are delivered to the first responder.
@property BOOL acceptsMouseMovedEvents;
/// Whether closing the window releases it; yes by default, and only kept here.
@property (getter=isReleasedWhenClosed) BOOL releasedWhenClosed NS_SWIFT_NAME(isReleasedWhenClosed);

// MARK: Ordering and status

/// The number that names the window to events, or -1 until it has been shown.
@property (readonly) NSInteger windowNumber;
/// Whether the window is on screen.
@property (readonly, getter=isVisible) BOOL visible NS_SWIFT_NAME(isVisible);
/// Puts the window in front of the others and shows it.
- (void)orderFront:(nullable id)sender;
/// Puts the window behind the others.
- (void)orderBack:(nullable id)sender;
/// Puts the window in front, even if it would not be.
- (void)orderFrontRegardless;
/// Takes the window off the screen without closing it.
- (void)orderOut:(nullable id)sender;
/// Shows the window and makes it the key window.
- (void)makeKeyAndOrderFront:(nullable id)sender;
/// Whether the window receives key events.
@property (readonly, getter=isKeyWindow) BOOL keyWindow NS_SWIFT_NAME(isKeyWindow);
/// Whether the window is the main one.
@property (readonly, getter=isMainWindow) BOOL mainWindow NS_SWIFT_NAME(isMainWindow);
/// Whether the window may become the key window: yes if it is titled.
@property (readonly) BOOL canBecomeKeyWindow;
/// Whether the window may become the main window: yes if it is titled or resizable.
@property (readonly) BOOL canBecomeMainWindow;
/// Makes this the key window if it can be.
- (void)makeKeyWindow;
/// Makes this the main window if it can be.
- (void)makeMainWindow;
/// Called when the window became the key window.
- (void)becomeKeyWindow;
/// Called when the window stopped being the key window.
- (void)resignKeyWindow;
/// Called when the window became the main window.
- (void)becomeMainWindow;
/// Called when the window stopped being the main window.
- (void)resignMainWindow;
/// Whether the window is minimized.
@property (readonly, getter=isMiniaturized) BOOL miniaturized NS_SWIFT_NAME(isMiniaturized);
/// Minimizes the window if it is visible.
- (void)miniaturize:(nullable id)sender;
/// Brings back a minimized window.
- (void)deminiaturize:(nullable id)sender;
/// Closes the window if its delegate agrees and it has a close button.
- (void)performClose:(nullable id)sender;
/// Closes the window: tells the delegate and takes it off the screen.
- (void)close;

// MARK: Responders and events

/// Makes the responder first responder if the current one resigns and it accepts. Nil, or the window, resets it.
- (BOOL)makeFirstResponder:(nullable NSResponder *)responder;
/// The view that is made first responder when the window first shows.
@property (nullable, weak) NSView *initialFirstResponder;
/// Routes an event: mouse events to the view under the pointer, or for a drag or release to the view the press started on; key events to the first responder; scroll wheel events to the view under the pointer; and enter and exit events to the owner of their tracking area.
- (void)sendEvent:(NSEvent *)event NS_SWIFT_NAME(sendEvent(_:));
/// Marks the window as needing to display; displays the views that are marked if it is visible.
- (void)displayIfNeeded;
/// Displays the content view tree if the window is visible.
- (void)display;
/// Lays out the views that are marked.
- (void)layoutIfNeeded;

/// The object told about changes to the window. Not retained.
@property (nullable, weak) id<NSWindowDelegate> delegate;

/// The controller whose view is the content view; setting it makes its view the content view.
@property (nullable, strong) NSViewController *contentViewController;
/// The window controller that manages the window. Not retained.
@property (nullable, weak) __kindof NSWindowController *windowController;

/// The bitmap the window's views are drawn into, one pixel to a point times the backing scale, as sRGB with the color multiplied by the alpha; made when first asked for and again when the content size changes.
- (NSBitmapImageRep *)_compatBackingBitmap NS_SWIFT_NAME(_compatBackingBitmap());
/// Draws whatever needs it into the backing bitmap, whether the window is visible or not, and returns the bitmap, for a backend to show.
- (NSBitmapImageRep *)_compatRenderedBitmap NS_SWIFT_NAME(_compatRenderedBitmap());
/// The window whose number it is, or nil. For events, which carry only a number.
+ (nullable NSWindow *)_compatWindowWithNumber:(NSInteger)windowNumber NS_SWIFT_NAME(_compatWindow(withNumber:));
/// Every window that was made and still exists, oldest first, whether or not it was shown. For the application.
+ (NSArray<NSWindow *> *)_compatWindows NS_SWIFT_NAME(_compatWindows());
/// The window that is key, or nil. For the application.
+ (nullable NSWindow *)_compatKeyWindow NS_SWIFT_NAME(_compatKeyWindow());
/// The window that is main, or nil. For the application.
+ (nullable NSWindow *)_compatMainWindow NS_SWIFT_NAME(_compatMainWindow());

@end

/// References the system declares as not retained (assign, unsafe_unretained or weak). Here each
/// reads nil once its object is gone, where an assign reference of the system would dangle.
@interface NSWindow (UnretainedReferences)

/// The responder that receives key events: the window itself when none was chosen.
@property (readonly, weak) NSResponder *firstResponder;

@end

/// What a window tells its delegate. Every method is optional; each notification has the window as its object.
@protocol NSWindowDelegate <NSObject>
@optional
/// Asked before the window closes; no keeps it open.
- (BOOL)windowShouldClose:(NSWindow *)sender;
/// The window is about to close.
- (void)windowWillClose:(NSNotification *)notification;
/// The window became the key window.
- (void)windowDidBecomeKey:(NSNotification *)notification;
/// The window stopped being the key window.
- (void)windowDidResignKey:(NSNotification *)notification;
/// The window became the main window.
- (void)windowDidBecomeMain:(NSNotification *)notification;
/// The window stopped being the main window.
- (void)windowDidResignMain:(NSNotification *)notification;
/// The window is about to resize; the answer is the size to use.
- (NSSize)windowWillResize:(NSWindow *)sender toSize:(NSSize)frameSize;
/// The window changed size.
- (void)windowDidResize:(NSNotification *)notification;
/// The window moved.
- (void)windowDidMove:(NSNotification *)notification;
/// The window is about to be minimized.
- (void)windowWillMiniaturize:(NSNotification *)notification;
/// The window was minimized.
- (void)windowDidMiniaturize:(NSNotification *)notification;
/// The window was brought back from the minimized state.
- (void)windowDidDeminiaturize:(NSNotification *)notification;
@optional
- (nullable id)windowWillReturnFieldEditor:(nonnull NSWindow *)sender toObject:(nullable id)client;
- (NSRect)windowWillUseStandardFrame:(nonnull NSWindow *)window defaultFrame:(NSRect)newFrame;
- (BOOL)windowShouldZoom:(nonnull NSWindow *)window toFrame:(NSRect)newFrame;
- (nullable NSUndoManager *)windowWillReturnUndoManager:(nonnull NSWindow *)window;
- (NSRect)window:(nonnull NSWindow *)window willPositionSheet:(nonnull NSWindow *)sheet usingRect:(NSRect)rect;
- (BOOL)window:(nonnull NSWindow *)window shouldPopUpDocumentPathMenu:(nonnull NSMenu *)menu;
- (BOOL)window:(nonnull NSWindow *)window shouldDragDocumentWithEvent:(nonnull NSEvent *)event from:(NSPoint)dragImageLocation withPasteboard:(nonnull NSPasteboard *)pasteboard;
- (NSSize)window:(nonnull NSWindow *)window willUseFullScreenContentSize:(NSSize)proposedSize;
- (NSApplicationPresentationOptions)window:(nonnull NSWindow *)window willUseFullScreenPresentationOptions:(NSApplicationPresentationOptions)proposedOptions;
- (nullable NSArray<NSWindow *> *)customWindowsToEnterFullScreenForWindow:(nonnull NSWindow *)window;
- (void)window:(nonnull NSWindow *)window startCustomAnimationToEnterFullScreenWithDuration:(NSTimeInterval)duration;
- (void)windowDidFailToEnterFullScreen:(nonnull NSWindow *)window;
- (nullable NSArray<NSWindow *> *)customWindowsToExitFullScreenForWindow:(nonnull NSWindow *)window;
- (void)window:(nonnull NSWindow *)window startCustomAnimationToExitFullScreenWithDuration:(NSTimeInterval)duration;
- (nullable NSArray<NSWindow *> *)customWindowsToEnterFullScreenForWindow:(nonnull NSWindow *)window onScreen:(nonnull NSScreen *)screen;
- (void)window:(nonnull NSWindow *)window startCustomAnimationToEnterFullScreenOnScreen:(nonnull NSScreen *)screen withDuration:(NSTimeInterval)duration;
- (void)windowDidFailToExitFullScreen:(nonnull NSWindow *)window;
- (NSSize)window:(nonnull NSWindow *)window willResizeForVersionBrowserWithMaxPreferredSize:(NSSize)maxPreferredFrameSize maxAllowedSize:(NSSize)maxAllowedFrameSize;
- (void)window:(nonnull NSWindow *)window willEncodeRestorableState:(nonnull NSCoder *)state;
- (void)window:(nonnull NSWindow *)window didDecodeRestorableState:(nonnull NSCoder *)state;
- (NSArray<id<NSPreviewRepresentableActivityItem>> * _Nullable)previewRepresentableActivityItemsForWindow:(nonnull NSWindow *)window;
- (nullable NSWindow *)windowForSharingRequestFromWindow:(nonnull NSWindow *)window;
- (void)windowDidExpose:(nonnull NSNotification *)notification;
- (void)windowWillMove:(nonnull NSNotification *)notification;
- (void)windowDidUpdate:(nonnull NSNotification *)notification;
- (void)windowDidChangeScreen:(nonnull NSNotification *)notification;
- (void)windowDidChangeScreenProfile:(nonnull NSNotification *)notification;
- (void)windowDidChangeBackingProperties:(nonnull NSNotification *)notification;
- (void)windowWillBeginSheet:(nonnull NSNotification *)notification;
- (void)windowDidEndSheet:(nonnull NSNotification *)notification;
- (void)windowWillStartLiveResize:(nonnull NSNotification *)notification;
- (void)windowDidEndLiveResize:(nonnull NSNotification *)notification;
- (void)windowWillEnterFullScreen:(nonnull NSNotification *)notification;
- (void)windowDidEnterFullScreen:(nonnull NSNotification *)notification;
- (void)windowWillExitFullScreen:(nonnull NSNotification *)notification;
- (void)windowDidExitFullScreen:(nonnull NSNotification *)notification;
- (void)windowWillEnterVersionBrowser:(nonnull NSNotification *)notification;
- (void)windowDidEnterVersionBrowser:(nonnull NSNotification *)notification;
- (void)windowWillExitVersionBrowser:(nonnull NSNotification *)notification;
- (void)windowDidExitVersionBrowser:(nonnull NSNotification *)notification;
- (void)windowDidChangeOcclusionState:(nonnull NSNotification *)notification;
@end

@interface NSWindow (WindowAppearanceSource)
/// The object from which this window inherits its appearance.
@property (weak, null_resettable) NSObject<NSAppearanceCustomization> *appearanceSource API_AVAILABLE(macos(10.14));
@end

/// Window settings that a platform backend or the user of a window reads and sets: level, behavior flags, size limits, sheets, child windows, and the saved frame.
@interface NSWindow (NSWindowSettings)

/// The level the window floats at; 0 is a normal window.
@property NSWindowLevel level;
/// Whether the user can move the window; yes by default.
@property (getter=isMovable) BOOL movable;
/// Whether dragging the background moves the window; no by default.
@property (getter=isMovableByWindowBackground) BOOL movableByWindowBackground;
/// Whether the window is hidden while the application is inactive; no by default.
@property BOOL hidesOnDeactivate;
/// Whether the application hiding hides this window; yes by default.
@property BOOL canHide;
/// How the window behaves in spaces and full screen.
@property NSWindowCollectionBehavior collectionBehavior;
/// How the window animates when shown or hidden.
@property NSWindowAnimationBehavior animationBehavior;
/// Whether the window's title shows in the title bar.
@property NSWindowTitleVisibility titleVisibility;
/// Whether the title bar draws no background.
@property BOOL titlebarAppearsTransparent;
/// The look of the window's toolbar.
@property NSWindowToolbarStyle toolbarStyle;
/// A line under the title.
@property (copy) NSString *subtitle;
/// The file the window stands for, if any.
@property (nullable, copy) NSURL *representedURL;
/// The path of the file the window stands for, or an empty string.
@property (copy) NSString *representedFilename;
/// Whether the window's document has unsaved changes.
@property (getter=isDocumentEdited) BOOL documentEdited;
/// Whether the window is left out of the application's Window menu.
@property (getter=isExcludedFromWindowsMenu) BOOL excludedFromWindowsMenu;
/// How the window's contents are buffered.
@property NSBackingStoreType backingType;
/// Whether other processes may read the window's contents.
@property NSWindowSharingType sharingType;
/// Whether the window can become visible without a login.
@property BOOL canBecomeVisibleWithoutLogin;
/// Whether the window is on the active space; true when it is visible.
@property (readonly, getter=isOnActiveSpace) BOOL onActiveSpace;
/// Whether the views draw as they need, concurrently; no.
@property BOOL allowsConcurrentViewDrawing;
/// Whether the window redraws when the screen's color profile changes.
@property BOOL displaysWhenScreenProfileChanges;
/// Whether tool tips show while the application is inactive.
@property BOOL allowsToolTipsWhenApplicationIsInactive;
/// Whether the views need display; always no here.
@property BOOL viewsNeedDisplay;
/// Whether the window keeps its contents while resizing.
@property BOOL preservesContentDuringLiveResize;
/// Whether a live resize is in progress; never, here.
@property (readonly) BOOL inLiveResize;

/// The smallest content size the user can resize to.
@property NSSize contentMinSize;
/// The largest content size the user can resize to.
@property NSSize contentMaxSize;
/// The steps the frame resizes in.
@property NSSize resizeIncrements;
/// The ratio the frame keeps while resizing; zero for none.
@property NSSize aspectRatio;
/// The steps the content resizes in.
@property NSSize contentResizeIncrements;
/// The ratio the content keeps while resizing; zero for none.
@property NSSize contentAspectRatio;

/// Centers the window on its screen, a little above the middle.
- (void)center;
/// Places the window's top left at a point and returns the point for the next window, offset down and right.
- (NSPoint)cascadeTopLeftFromPoint:(NSPoint)topLeftPoint NS_SWIFT_NAME(cascadeTopLeft(from:));
/// Shrinks a frame to fit the screen's visible area, keeping its top.
- (NSRect)constrainFrameRect:(NSRect)frameRect toScreen:(nullable NSScreen *)screen;
/// The least width a window of the style needs to show a title.
+ (CGFloat)minFrameWidthWithTitle:(NSString *)title styleMask:(NSWindowStyleMask)style NS_SWIFT_NAME(minFrameWidth(withTitle:styleMask:));
/// The numbers of the windows, front to back.
+ (nullable NSArray<NSNumber *> *)windowNumbersWithOptions:(NSWindowNumberListOptions)options NS_SWIFT_NAME(windowNumbers(options:));

/// A rectangle in window coordinates converted to backing pixels.
- (NSRect)convertRectToBacking:(NSRect)rect NS_SWIFT_NAME(convertToBacking(_:));
/// A rectangle in backing pixels converted to window coordinates.
- (NSRect)convertRectFromBacking:(NSRect)rect NS_SWIFT_NAME(convertFromBacking(_:));
/// A point in window coordinates converted to backing pixels.
- (NSPoint)convertPointToBacking:(NSPoint)point NS_SWIFT_NAME(convertToBacking(_:));
/// A point in backing pixels converted to window coordinates.
- (NSPoint)convertPointFromBacking:(NSPoint)point NS_SWIFT_NAME(convertFromBacking(_:));

/// The windows attached to this one and ordered with it.
@property (readonly, copy, nullable) NSArray<__kindof NSWindow *> *childWindows;
/// The window this one is a child of.
@property (weak, nullable) NSWindow *parentWindow NS_SWIFT_NAME(parent);
/// Attaches a window to this one.
- (void)addChildWindow:(NSWindow *)childWin ordered:(NSWindowOrderingMode)place;
/// Detaches a child window.
- (void)removeChildWindow:(NSWindow *)childWin;

/// Whether the window is a sheet on another window.
@property (readonly, getter=isSheet) BOOL sheet NS_SWIFT_NAME(isSheet);
/// The sheets this window has, oldest first.
@property (readonly, copy) NSArray<__kindof NSWindow *> *sheets;
/// The sheet that is showing, the most recent.
@property (readonly, strong, nullable) NSWindow *attachedSheet;
/// The window a sheet is attached to.
@property (readonly, strong, nullable) NSWindow *sheetParent;
/// Shows a window as a sheet on this one.
- (void)beginSheet:(NSWindow *)sheetWindow completionHandler:(void (^ _Nullable)(NSModalResponse returnCode))handler;
/// Shows a critical sheet on this one.
- (void)beginCriticalSheet:(NSWindow *)sheetWindow completionHandler:(void (^ _Nullable)(NSModalResponse returnCode))handler;
/// Ends a sheet with the stop response.
- (void)endSheet:(NSWindow *)sheetWindow;
/// Ends a sheet, hides it and hands the response to its completion handler.
- (void)endSheet:(NSWindow *)sheetWindow returnCode:(NSModalResponse)returnCode;

/// The string that describes the frame, for saving.
@property (readonly, copy) NSWindowPersistableFrameDescriptor stringWithSavedFrame NS_SWIFT_NAME(frameDescriptor);
/// Sets the frame from a string made by `stringWithSavedFrame`.
- (void)setFrameFromString:(NSWindowPersistableFrameDescriptor)string;
/// Saves the frame in the user defaults under a name.
- (void)saveFrameUsingName:(NSWindowFrameAutosaveName)name NS_SWIFT_NAME(saveFrame(usingName:));
/// Sets the frame from the user defaults; the window's own frame is kept when the saved one is missing.
- (BOOL)setFrameUsingName:(NSWindowFrameAutosaveName)name force:(BOOL)force;
/// Sets the frame from the user defaults.
- (BOOL)setFrameUsingName:(NSWindowFrameAutosaveName)name;
/// Names the frame so that it is saved when it changes; sets it from a saved one if any.
- (BOOL)setFrameAutosaveName:(NSWindowFrameAutosaveName)name;
/// The name the frame is saved under, or an empty string.
@property (readonly, copy) NSWindowFrameAutosaveName frameAutosaveName;
/// Deletes a saved frame.
+ (void)removeFrameUsingName:(NSWindowFrameAutosaveName)name NS_SWIFT_NAME(removeFrame(usingName:));

@end

@class NSButton, NSButtonCell, NSColorSpace, NSGraphicsContext, NSWindowTabGroup;
@protocol NSWindowRestoration;

@interface NSWindow (NSWindowMore)
/// Sets the title to the file's path and keeps it as the represented file.
- (void)setTitleWithRepresentedFilename:(NSString *)filename;
/// Moves and resizes the window, at once whatever the animation flag.
- (void)setFrame:(NSRect)frameRect display:(BOOL)displayFlag animate:(BOOL)animateFlag;
/// Tells the delegate and observers that the window updated.
- (void)update;
/// Whether the window fills its screen's visible area.
@property (getter=isZoomed, readonly) BOOL zoomed;
/// Fills the screen's visible area, or goes back to the frame it had before.
- (void)zoom:(nullable id)sender;
/// Sets the thickness of the border along an edge, never below zero.
- (void)setContentBorderThickness:(CGFloat)thickness forEdge:(NSRectEdge)edge API_AVAILABLE(macos(10.5));
/// The thickness of the border along an edge; 0 until set.
- (CGFloat)contentBorderThicknessForEdge:(NSRectEdge)edge API_AVAILABLE(macos(10.5));
/// Sets whether the border along an edge follows the views; yes until set.
- (void)setAutorecalculatesContentBorderThickness:(BOOL)flag forEdge:(NSRectEdge)edge API_AVAILABLE(macos(10.5));
/// Whether the border along an edge follows the views.
- (BOOL)autorecalculatesContentBorderThicknessForEdge:(NSRectEdge)edge API_AVAILABLE(macos(10.5));
/// Takes the window off screen for NSWindowOut, else brings it to the front.
- (void)orderWindow:(NSWindowOrderingMode)place relativeTo:(NSInteger)otherWin;
/// The title shown when the window is minimized; the window's title until set.
@property (null_resettable, copy) NSString *miniwindowTitle;
/// Whether a modal run of the window keeps the application from quitting; yes until set.
@property BOOL preventsApplicationTerminationWhenModal API_AVAILABLE(macos(10.6));
/// The rectangle with its edges moved onto whole pixels of the window by the options.
- (NSRect)backingAlignedRect:(NSRect)rect options:(NSAlignmentOptions)options API_AVAILABLE(macos(10.7));
/// The deepest the window's backing store may be; 0 for the default.
@property NSWindowDepth depthLimit;
/// The screen the window is on, or the main one.
@property (nullable, readonly, strong) NSScreen *deepestScreen;
/// Recomputes the shadow; there is nothing to recompute here.
- (void)invalidateShadow;
/// Covers the screen with the window, or brings it back.
- (void)toggleFullScreen:(nullable id)sender API_AVAILABLE(macos(10.7));
/// The description of the window's screen.
@property (readonly, copy) NSDictionary<NSDeviceDescriptionKey, id> *deviceDescription;
/// A standard title bar button for the style; none here.
+ (nullable NSButton *)standardWindowButton:(NSWindowButton)b forStyleMask:(NSWindowStyleMask)styleMask;
/// The window's standard title bar button; none here.
- (nullable NSButton *)standardWindowButton:(NSWindowButton)b;
/// The colour space of the window; none until set.
@property (nullable, strong) NSColorSpace *colorSpace API_AVAILABLE(macos(10.6));
/// Visible when the window is shown and not minimized, else nothing.
@property (readonly) NSWindowOcclusionState occlusionState API_AVAILABLE(macos(10.9));
/// The line under the title bar.
@property NSTitlebarSeparatorStyle titlebarSeparatorStyle API_AVAILABLE(macos(11.0));
/// Gives the keyboard to the key view after the first responder.
- (void)selectNextKeyView:(nullable id)sender;
/// Gives the keyboard to the key view before the first responder.
- (void)selectPreviousKeyView:(nullable id)sender;
/// Gives the keyboard to the key view after the view.
- (void)selectKeyViewFollowingView:(NSView *)view;
/// Gives the keyboard to the key view before the view.
- (void)selectKeyViewPrecedingView:(NSView *)view NS_SWIFT_NAME(selectKeyView(preceding:));
/// The way the keyboard is moving among the key views: direct.
@property (readonly) NSSelectionDirection keyViewSelectionDirection;
/// The cell of the button that Return presses.
@property (nullable, retain) NSButtonCell *defaultButtonCell;
/// Whether the key view loop is made from the views' places; no until set.
@property BOOL autorecalculatesKeyViewLoop;
/// Links the views that can take the keyboard in reading order, round a loop.
- (void)recalculateKeyViewLoop;
/// Whether the title bar shows a toolbar button; yes until set.
@property BOOL showsToolbarButton API_DEPRECATED("This property has no effect", macos(10.0, API_TO_BE_DEPRECATED));
/// Whether windows are put in tabs by themselves; no, and setting it changes nothing.
@property (class) BOOL allowsAutomaticWindowTabbing API_AVAILABLE(macos(10.12));
/// When the user wants windows in tabs: in full screen.
@property (class, readonly) NSWindowUserTabbingPreference userTabbingPreference API_AVAILABLE(macos(10.12));
/// How the window takes part in tabs; automatic until set.
@property NSWindowTabbingMode tabbingMode API_AVAILABLE(macos(10.12));
/// The name that windows sharing tabs have in common; empty until set.
@property (copy) NSWindowTabbingIdentifier tabbingIdentifier API_AVAILABLE(macos(10.12));
/// The windows in the window's tab group, when it has more than one.
@property (readonly, copy, nullable) NSArray<NSWindow *> *tabbedWindows API_AVAILABLE(macos(10.12));
/// The window's tab group, made when first asked for.
@property (readonly, weak) NSWindowTabGroup *tabGroup API_AVAILABLE(macos(10.12));
/// Waits for the next event in the mask in the tracking mode and takes it off the queue.
- (nullable NSEvent *)nextEventMatchingMask:(NSEventMask)mask;
/// The next event in the mask, waiting until the date in the mode, as the application gives it.
- (nullable NSEvent *)nextEventMatchingMask:(NSEventMask)mask untilDate:(nullable NSDate *)expiration inMode:(NSRunLoopMode)mode dequeue:(BOOL)deqFlag;
/// Puts the event on the application's queue, at the front or the back.
- (void)postEvent:(NSEvent *)event atStart:(BOOL)flag NS_SWIFT_NAME(postEvent(_:atStart:));
/// The event the application is sending.
@property (nullable, readonly, strong) NSEvent *currentEvent;
/// Where the pointer is in the window's coordinates.
@property (readonly) NSPoint mouseLocationOutsideOfEventStream;
/// Stops the cursor rectangles from setting the cursor.
- (void)disableCursorRects;
/// Lets the cursor rectangles set the cursor.
- (void)enableCursorRects;
/// Asks for the view's cursor rectangles to be made again.
- (void)invalidateCursorRectsForView:(NSView *)view;
/// Makes the cursor rectangles of every view again.
- (void)resetCursorRects;
/// Keeps the kinds of data the window takes when dropped on it.
- (void)registerForDraggedTypes:(NSArray<NSPasteboardType> *)newTypes NS_SWIFT_NAME(registerForDraggedTypes(_:));
/// Forgets the kinds of data the window takes.
- (void)unregisterDraggedTypes;
/// Does nothing.
- (void)useOptimizedDrawing:(BOOL)flag API_DEPRECATED("This method does not do anything and should not be called.", macos(10.0,10.10));
/// Holds back flushing until a matching enableFlushWindow.
- (void)disableFlushWindow NS_SWIFT_NAME(disableFlushing()) API_DEPRECATED("Use +[NSAnimationContext runAnimationGroup:completionHandler:] to perform atomic updates across runloop invocations.", macos(10.0,10.14));
/// Ends one disableFlushWindow.
- (void)enableFlushWindow NS_SWIFT_NAME(enableFlushing()) API_DEPRECATED("Use +[NSAnimationContext runAnimationGroup:completionHandler:] to perform atomic updates across runloop invocations.", macos(10.0,10.14));
/// Whether flushing is held back.
@property (getter=isFlushWindowDisabled, readonly) BOOL flushWindowDisabled NS_SWIFT_NAME(isFlushingDisabled) API_DEPRECATED("Use +[NSAnimationContext runAnimationGroup:completionHandler:] to perform atomic updates across runloop invocations.", macos(10.0,10.14));
/// Draws what needs drawing, unless flushing is held back.
- (void)flushWindow NS_SWIFT_NAME(flush()) API_DEPRECATED("Allow AppKit's automatic deferred display mechanism to take care of flushing any graphics contexts as needed.", macos(10.0,10.14));
/// The same as flushWindow.
- (void)flushWindowIfNeeded NS_SWIFT_NAME(flushIfNeeded()) API_DEPRECATED("Allow AppKit's automatic deferred display mechanism to take care of flushing any graphics contexts as needed.", macos(10.0,10.14));
/// Whether the window draws its views when they need it; yes until set.
@property (getter=isAutodisplay) BOOL autodisplay NS_SWIFT_NAME(isAutodisplaying) API_DEPRECATED("Use +[NSAnimationContext runAnimationGroup:completionHandler:] to temporarily prevent AppKit's automatic deferred display mechanism from drawing.", macos(10.0,10.14));
/// A context drawing into the window's backing store.
@property (nullable, readonly, strong) NSGraphicsContext *graphicsContext API_DEPRECATED("Add instances of NSView to display content in a window.", macos(10.0,10.14));
/// Whether a resize indicator shows; no, and setting it changes nothing.
@property BOOL showsResizeIndicator API_DEPRECATED("This property does not do anything and should not be used.", macos(10.0,15.0));
/// An opaque reference to the window: its own address, as there is no Carbon window.
@property (readonly) void * windowRef NS_RETURNS_INNER_POINTER API_DEPRECATED("This method should not be used.", macos(10.0,15.0));
/// Does nothing.
- (void)disableScreenUpdatesUntilFlush API_DEPRECATED("This method does not do anything and should not be called.", macos(10.0,15.0));
/// Whether the style lets the window be minimized.
@property (getter=isMiniaturizable, readonly) BOOL miniaturizable;
/// Whether the style lets the window be resized.
@property (getter=isResizable, readonly) BOOL resizable;
/// Shows the window at the front, or takes it off screen.
- (void)setIsVisible:(BOOL)flag;
/// Whether the window is restored at the next launch; no until set.
@property (getter=isRestorable) BOOL restorable API_AVAILABLE(macos(10.7));
/// The class that restores the window.
@property (nullable, assign) Class<NSWindowRestoration> restorationClass API_AVAILABLE(macos(10.7));
@end

@class NSCloseCommand, NSDraggingItem, NSDraggingSession, NSImage, NSLayoutConstraint, NSMenu, NSScriptCommand, NSWindowTab;
@protocol NSDraggingSource;

/// The window's remaining members: sizing, depth, full screen, tabs, sharing, events and drags.
@interface NSWindow (NSWindowAdditions)
/// The depth a window's backing store has unless limited.
@property (class, readonly) NSWindowDepth defaultDepthLimit;
/// A guide over the content area, for constraints.
@property (nullable, readonly) id contentLayoutGuide API_AVAILABLE(macos(10.10));
/// The frame new windows cascade from: the window's frame.
@property (readonly) NSRect cascadingReferenceFrame API_AVAILABLE(macos(15.0));
/// How long animating to the frame takes, longer for larger moves.
- (NSTimeInterval)animationResizeTime:(NSRect)newFrame;
/// The modifier keys held while a live resize runs; none outside one.
@property (readonly) NSEventModifierFlags resizeFlags;
/// Sends the action to the window, or else its delegate; whether one of them took it.
- (BOOL)tryToPerform:(SEL)action with:(nullable id)object;
/// The picture shown when the window is minimized; none until set.
@property (nullable, strong) NSImage *miniwindowImage;
/// Whether the window takes events while a modal window runs; no for a plain window.
@property (readonly) BOOL worksWhenModal;
/// Minimizes the window as its button would, or beeps when it cannot be minimized.
- (void)performMiniaturize:(nullable id)sender;
/// Zooms the window as its button would, or beeps when it cannot be zoomed.
- (void)performZoom:(nullable id)sender;
/// The window's drawing in the rectangle, as Encapsulated PostScript.
- (NSData *)dataWithEPSInsideRect:(NSRect)rect;
/// The window's drawing in the rectangle, as PDF.
- (NSData *)dataWithPDFInsideRect:(NSRect)rect;
/// Prints the window's content view.
- (void)print:(nullable id)sender NS_SWIFT_NAME(printWindow(_:));
/// Sets whether the depth limit follows the screen the window is on.
- (void)setDynamicDepthLimit:(BOOL)flag;
/// Whether the depth limit follows the screen; yes until set.
@property (readonly) BOOL hasDynamicDepthLimit;
/// The smallest content size the window may have in full screen.
@property NSSize minFullScreenContentSize API_AVAILABLE(macos(10.11));
/// The largest content size the window may have in full screen.
@property NSSize maxFullScreenContentSize API_AVAILABLE(macos(10.11));
/// Whether the window's screen can show colours of the gamut.
- (BOOL)canRepresentDisplayGamut:(NSDisplayGamut)displayGamut API_AVAILABLE(macos(10.12));
/// The number of the frontmost window under the point, below the given one; 0 when there is none.
+ (NSInteger)windowNumberAtPoint:(NSPoint)point belowWindowWithWindowNumber:(NSInteger)windowNumber API_AVAILABLE(macos(10.6));
/// Moves the window with the mouse from the mouse-down event until the button comes up.
- (void)performWindowDragWithEvent:(NSEvent *)event API_AVAILABLE(macos(10.11));
/// Stops Return from pressing the default button.
- (void)disableKeyEquivalentForDefaultButtonCell;
/// Lets Return press the default button again.
- (void)enableKeyEquivalentForDefaultButtonCell;
/// Shows the next tab of the window's group, round to the first.
- (IBAction)selectNextTab:(nullable id)sender API_AVAILABLE(macos(10.12));
/// Shows the previous tab of the window's group, round to the last.
- (IBAction)selectPreviousTab:(nullable id)sender API_AVAILABLE(macos(10.12));
/// Takes the window out of its tab group into a group of its own.
- (IBAction)moveTabToNewWindow:(nullable id)sender API_AVAILABLE(macos(10.12));
/// Puts every window that shares the tabbing identifier into the window's group.
- (IBAction)mergeAllWindows:(nullable id)sender API_AVAILABLE(macos(10.12));
/// Shows or hides the tab bar of a group with one window.
- (IBAction)toggleTabBar:(nullable id)sender API_AVAILABLE(macos(10.12));
/// Shows or hides the overview of the group's tabs.
- (IBAction)toggleTabOverview:(nullable id)sender API_AVAILABLE(macos(10.13));
/// Puts the other window into the window's group, just after or before it.
- (void)addTabbedWindow:(NSWindow *)window ordered:(NSWindowOrderingMode)ordered API_AVAILABLE(macos(10.12));
/// The window's tab, made when first asked for.
@property (strong, readonly) NSWindowTab *tab API_AVAILABLE(macos(10.13));
/// Hands the window's sharing session to the other window; fails, as nothing is shared here.
- (void)transferWindowSharingToWindow:(NSWindow *)window completionHandler:(void(^)(NSError * _Nullable error))completionHandler API_AVAILABLE(macos(13.3));
/// Whether the window is being shared; never here.
@property (readonly) BOOL hasActiveWindowSharingSession API_AVAILABLE(macos(13.3));
/// Asks to share the other window; fails, as nothing is shared here.
- (void)requestSharingOfWindow:(NSWindow *)window completionHandler:(void (^)(NSError * _Nullable error))completionHandler NS_SWIFT_NAME(requestSharingOfWindow(_:completionHandler:)) API_AVAILABLE(macos(15.0));
/// Asks to share a window shown by the picture and title; the user cannot be asked here, so it fails.
- (void)requestSharingOfWindowUsingPreview:(NSImage *)image title:(NSString *)title completionHandler:(void (^)(NSError * _Nullable error))completionHandler NS_SWIFT_NAME(requestSharingOfWindow(usingPreview:title:completionHandler:)) API_AVAILABLE(macos(15.0));
/// The direction the title bar is laid out in: the application's.
@property (readonly) NSUserInterfaceLayoutDirection windowTitlebarLayoutDirection API_AVAILABLE(macos(10.12));
/// Hands the events in the mask to the handler until it stops or the timeout passes.
- (void)trackEventsMatchingMask:(NSEventMask)mask timeout:(NSTimeInterval)timeout mode:(NSRunLoopMode)mode handler:(void (NS_NOESCAPE ^)(NSEvent *_Nullable event, BOOL *stop))trackingHandler API_AVAILABLE(macos(10.10));
/// Throws away the queued events in the mask that came before the event.
- (void)discardEventsMatchingMask:(NSEventMask)mask beforeEvent:(nullable NSEvent *)lastEvent;
/// Forgets the cursor rectangles of every view.
- (void)discardCursorRects;
/// Whether the cursor rectangles set the cursor.
@property (readonly) BOOL areCursorRectsEnabled;
/// Starts a drag of the items from the event, with the source told how it goes.
- (NSDraggingSession *)beginDraggingSessionWithItems:(NSArray<NSDraggingItem *> *)items event:(NSEvent *)event source:(id<NSDraggingSource>)source NS_SWIFT_NAME(beginDraggingSession(items:event:source:)) API_AVAILABLE(macos(15.0));
/// Drags the image from the point in the window's coordinates.
- (void)dragImage:(NSImage *)image at:(NSPoint)baseLocation offset:(NSSize)initialOffset event:(NSEvent *)event pasteboard:(NSPasteboard *)pboard source:(id)sourceObj slideBack:(BOOL)slideFlag API_DEPRECATED("Use -[NSWindow beginDraggingSessionWithItems:event:source:] instead.", macos(10.0, API_TO_BE_DEPRECATED));
/// A display link that sends the selector to the target as the window's screen refreshes.
- (CADisplayLink *)displayLinkWithTarget:(id)target selector:(SEL)selector NS_SWIFT_NAME(displayLink(target:selector:));
/// Whether the system's own gestures for direct touches are turned off in the window; no until set.
@property BOOL disablesDirectTouchSystemGestures API_AVAILABLE(macos(27.3));
/// Keeps a copy of the window's drawing in the rectangle.
- (void)cacheImageInRect:(NSRect)rect API_DEPRECATED("This method shouldn’t be used as it doesn’t work in all drawing situations; instead, a subview should be used that implements the desired drawing behavior", macos(10.0,10.13));
/// Draws the kept copy back.
- (void)restoreCachedImage API_DEPRECATED("This method shouldn’t be used as it doesn’t work in all drawing situations; instead, a subview should be used that implements the desired drawing behavior", macos(10.0,10.13));
/// Forgets the kept copy.
- (void)discardCachedImage API_DEPRECATED("This method shouldn’t be used as it doesn’t work in all drawing situations; instead, a subview should be used that implements the desired drawing behavior", macos(10.0,10.13));
/// Kept only; it changes nothing.
@property (getter=isOneShot) BOOL oneShot API_DEPRECATED("This property does not do anything and should not be used", macos(10.0,10.14));
/// Kept only; it changes nothing.
@property NSWindowBackingLocation preferredBackingLocation API_DEPRECATED("This property does not do anything and should not be used", macos(10.5,10.14));
/// Where the backing store is: main memory.
@property (readonly) NSWindowBackingLocation backingLocation API_DEPRECATED("This property does not do anything and should not be used", macos(10.5,10.14));
/// Updates the constraints of the views that need it.
- (void)updateConstraintsIfNeeded API_AVAILABLE(macos(10.7));
/// The edge that stays put when the window resizes to fit its constraints along the orientation.
- (NSLayoutAttribute)anchorAttributeForOrientation:(NSLayoutConstraintOrientation)orientation;
/// Sets the edge that stays put; a size or other non-positional attribute raises.
- (void)setAnchorAttribute:(NSLayoutAttribute)attr forOrientation:(NSLayoutConstraintOrientation)orientation;
/// Keeps the constraints to show while debugging; nothing is drawn here.
- (void)visualizeConstraints:(nullable NSArray<NSLayoutConstraint *> *)constraints API_AVAILABLE(macos(10.7));
@end

/// Services requests, answered in Objective-C over the responder's declaration.
@interface NSWindow (NSWindowServices)
/// The delegate, if it can send and take the types, else nil.
- (nullable id)validRequestorForSendType:(nullable NSPasteboardType)sendType returnType:(nullable NSPasteboardType)returnType;
@end

/// What scripts ask a window.
@interface NSWindow (NSScripting)
/// Whether the window has a close button.
@property (readonly) BOOL hasCloseBox;
/// Whether the window has a title bar.
@property (readonly) BOOL hasTitleBar;
/// Whether the window is a panel that floats.
@property (getter=isFloatingPanel, readonly) BOOL floatingPanel;
/// Whether the window is a panel run modally.
@property (getter=isModalPanel, readonly) BOOL modalPanel;
/// Whether the window can be zoomed.
@property (getter=isZoomable, readonly) BOOL zoomable;
/// The window's place, from 1, among the application's windows front to back.
@property NSInteger orderedIndex;
/// Minimizes or restores the window.
- (void)setIsMiniaturized:(BOOL)flag;
/// Zooms or unzooms the window.
- (void)setIsZoomed:(BOOL)flag;
/// Closes the window, for the script's close command.
- (nullable id)handleCloseScriptCommand:(NSCloseCommand *)command NS_SWIFT_NAME(handleClose(_:));
/// Prints the window, for the script's print command.
- (nullable id)handlePrintScriptCommand:(NSScriptCommand *)command;
/// Saves the window's document, for the script's save command.
- (nullable id)handleSaveScriptCommand:(NSScriptCommand *)command;
@end

/// Snapshots used when the window is restored.
@interface NSWindow (NSUserInterfaceRestoration)
/// Stops the window's snapshot from being used to restore it, until a matching enable.
- (void)disableSnapshotRestoration;
/// Ends one disableSnapshotRestoration.
- (void)enableSnapshotRestoration;
@end

/// Members the SDK deprecated before Swift could call them; written in Objective-C.
@interface NSWindow (NSWindowDeprecated)
/// A point in the window's coordinates in screen coordinates.
- (NSPoint)convertBaseToScreen:(NSPoint)point API_DEPRECATED("Use -convertRectToScreen: or -convertPointToScreen: instead", macos(10.0,10.7));
/// A point in screen coordinates in the window's coordinates.
- (NSPoint)convertScreenToBase:(NSPoint)point API_DEPRECATED("Use -convertRectFromScreen or -convertPointFromScreen: instead", macos(10.0,10.7));
/// The scale from user space to points: 1.
- (CGFloat)userSpaceScaleFactor API_DEPRECATED("Use -convertRectToBacking: and -backingScaleFactor instead", macos(10.4,10.7));
/// No window: there are no Carbon windows to wrap.
- (nullable NSWindow *)initWithWindowRef:(void * /* WindowRef */)windowRef API_DEPRECATED("This method should not be used.", macos(10.0,15.0));
/// Does nothing.
+ (void)menuChanged:(NSMenu *)menu API_DEPRECATED("This method does not do anything and should not be called.", macos(10.0,10.11));
/// No graphics state: 0.
- (NSInteger)gState API_DEPRECATED("This method is unused and should not be called.", macos(10.0,10.10));
/// Yes: every window can show colour.
- (BOOL)canStoreColor API_DEPRECATED("This method does not do anything and should not be called.", macos(10.0,10.10));
@end

NS_ASSUME_NONNULL_END

#import <AppKit/NSAnimation.h>
#import <AppKit/NSMenu.h>
#import <AppKit/NSUserInterfaceValidation.h>
#import <AppKit/NSUserInterfaceItemIdentification.h>

NS_ASSUME_NONNULL_BEGIN

/// A window as an animatable property container, an identified object, and a validator of its
/// menu items and actions.
@interface NSWindow (NSWindowAnimatablePropertyContainer) <NSAnimatablePropertyContainer, NSMenuItemValidation, NSUserInterfaceValidations, NSUserInterfaceItemIdentification>
/// Whether the window can do the item's action now.
- (BOOL)validateUserInterfaceItem:(id<NSValidatedUserInterfaceItem>)item;
@end

NS_ASSUME_NONNULL_END
