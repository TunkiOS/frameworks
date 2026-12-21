#import <Foundation/Foundation.h>
#import <AppKit/NSEvent.h>
#import <AppKit/NSPasteboard.h>

NS_ASSUME_NONNULL_BEGIN

/// The base of everything that takes part in event handling. A responder
/// knows the next one up the chain; each event message it doesn't handle is
/// passed to that next responder, until one handles it or the chain ends.
NS_SWIFT_UI_ACTOR
@interface NSResponder : NSObject <NSCoding>

- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a responder from an archive; the next responder it names is not read back.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Archives the next responder, as a reference kept only if something else archives it.
- (void)encodeWithCoder:(NSCoder *)coder;

/// The next responder up the chain. Not retained: whoever sets it keeps it alive.
@property (nullable, unsafe_unretained) NSResponder *nextResponder NS_SWIFT_NAME(nextResponder);

/// Whether the responder agrees to be first responder; no unless a subclass says so.
@property (readonly) BOOL acceptsFirstResponder;
/// Told that it is about to become first responder; returning no refuses.
- (BOOL)becomeFirstResponder;
/// Told that it is about to stop being first responder; returning no refuses.
- (BOOL)resignFirstResponder;
/// Whether a control may take first responder from this one for the event; yes by default.
- (BOOL)validateProposedFirstResponder:(NSResponder *)responder forEvent:(nullable NSEvent *)event;

/// Performs the action here if the responder implements it, and otherwise asks the next responder.
- (BOOL)tryToPerform:(SEL)action with:(nullable id)object NS_SWIFT_NAME(tryToPerform(_:with:));
/// Whether the responder handles the key event as a shortcut; no by default, and no until it is passed up.
- (BOOL)performKeyEquivalent:(NSEvent *)event NS_SWIFT_NAME(performKeyEquivalent(with:));
/// The first responder up the chain that can supply and take the data types, or nil.
- (nullable id)validRequestorForSendType:(nullable NSPasteboardType)sendType returnType:(nullable NSPasteboardType)returnType;

/// The undo manager of the nearest responder up the chain that has one.
@property (nullable, readonly, strong) NSUndoManager *undoManager;

/// Called when no responder handled the event message; there is nothing to
/// do here, where an application would beep for a key.
- (void)noResponderFor:(SEL)eventSelector NS_SWIFT_NAME(noResponder(for:));

- (void)mouseDown:(NSEvent *)event NS_SWIFT_NAME(mouseDown(with:));
- (void)rightMouseDown:(NSEvent *)event NS_SWIFT_NAME(rightMouseDown(with:));
- (void)otherMouseDown:(NSEvent *)event NS_SWIFT_NAME(otherMouseDown(with:));
- (void)mouseUp:(NSEvent *)event NS_SWIFT_NAME(mouseUp(with:));
- (void)rightMouseUp:(NSEvent *)event NS_SWIFT_NAME(rightMouseUp(with:));
- (void)otherMouseUp:(NSEvent *)event NS_SWIFT_NAME(otherMouseUp(with:));
- (void)mouseMoved:(NSEvent *)event NS_SWIFT_NAME(mouseMoved(with:));
- (void)mouseDragged:(NSEvent *)event NS_SWIFT_NAME(mouseDragged(with:));
- (void)mouseCancelled:(NSEvent *)event NS_SWIFT_NAME(mouseCancelled(with:));
- (void)scrollWheel:(NSEvent *)event NS_SWIFT_NAME(scrollWheel(with:));
- (void)rightMouseDragged:(NSEvent *)event NS_SWIFT_NAME(rightMouseDragged(with:));
- (void)otherMouseDragged:(NSEvent *)event NS_SWIFT_NAME(otherMouseDragged(with:));
- (void)mouseEntered:(NSEvent *)event NS_SWIFT_NAME(mouseEntered(with:));
- (void)mouseExited:(NSEvent *)event NS_SWIFT_NAME(mouseExited(with:));
- (void)keyDown:(NSEvent *)event NS_SWIFT_NAME(keyDown(with:));
- (void)keyUp:(NSEvent *)event NS_SWIFT_NAME(keyUp(with:));
- (void)flagsChanged:(NSEvent *)event NS_SWIFT_NAME(flagsChanged(with:));
- (void)tabletPoint:(NSEvent *)event NS_SWIFT_NAME(tabletPoint(with:));
- (void)tabletProximity:(NSEvent *)event NS_SWIFT_NAME(tabletProximity(with:));
- (void)cursorUpdate:(NSEvent *)event NS_SWIFT_NAME(cursorUpdate(with:));

/// Gesture, touch and pressure messages, passed up the chain like the rest.
- (void)magnifyWithEvent:(NSEvent *)event;
- (void)rotateWithEvent:(NSEvent *)event;
- (void)swipeWithEvent:(NSEvent *)event;
- (void)smartMagnifyWithEvent:(NSEvent *)event;
- (void)changeModeWithEvent:(NSEvent *)event;
- (void)touchesBeganWithEvent:(NSEvent *)event;
- (void)touchesMovedWithEvent:(NSEvent *)event;
- (void)touchesEndedWithEvent:(NSEvent *)event;
- (void)touchesCancelledWithEvent:(NSEvent *)event;
- (void)quickLookWithEvent:(NSEvent *)event;
- (void)pressureChangeWithEvent:(NSEvent *)event;

/// A key event the user pressed for a context menu; passed up the chain.
- (void)contextMenuKeyDown:(NSEvent *)event NS_SWIFT_NAME(contextMenuKeyDown(_:));
/// The user asked for help on the item under the pointer; passed up the chain.
- (void)helpRequested:(NSEvent *)event;
/// Whether a pen event is for handwriting and not for pointing; no by default.
- (BOOL)shouldBeTreatedAsInkEvent:(NSEvent *)event NS_SWIFT_NAME(shouldBeTreatedAsInkEvent(_:));

@end

@class NSMenu, NSTouchBar, NSUserActivity;

@interface NSResponder (NSResponderMore)
/// Turns key-down events into text and commands by the standard key bindings: commands go to
/// doCommandBySelector: if the responder has it, else up the chain; text goes to insertText:.
- (void)interpretKeyEvents:(NSArray<NSEvent *> *)eventArray;
/// The menu for the responder.
@property (nullable, strong) NSMenu *menu;
/// The activity the responder keeps for handing off.
@property (nullable, strong) NSUserActivity *userActivity API_AVAILABLE(macos(10.10));
/// Brings the activity up to date; nothing here, as nothing hands activities off.
- (void)updateUserActivityState:(NSUserActivity *)userActivity API_AVAILABLE(macos(10.10));
/// Notes that the state to restore changed; windows are not restored, so nothing here.
- (void)invalidateRestorableState API_AVAILABLE(macos(10.7));
@end

@class NSError, NSOperationQueue, NSWindow;

@interface NSResponder (NSResponderAdditions)
/// Drops the key events held back to be read later; none are held here.
- (void)flushBufferedKeyEvents;
/// Shows the help the help manager keeps for the responder, or passes the request up the chain.
- (void)showContextHelp:(nullable id)sender;
/// The start of a gesture, passed up the chain; such events are no longer sent.
- (void)beginGestureWithEvent:(NSEvent *)event API_DEPRECATED("Begin/end gesture events are no longer delivered. Use the phase property on NSEvent or NSGestureRecognizer instead.", macos(10.5, API_TO_BE_DEPRECATED));
/// The end of a gesture, passed up the chain; such events are no longer sent.
- (void)endGestureWithEvent:(NSEvent *)event API_DEPRECATED("Begin/end gesture events are no longer delivered. Use the phase property on NSEvent or NSGestureRecognizer instead.", macos(10.5, API_TO_BE_DEPRECATED));
/// Whether the responder tracks swipes from scroll events along the axis; no.
- (BOOL)wantsScrollEventsForSwipeTrackingOnAxis:(NSEventGestureAxis)axis API_AVAILABLE(macos(10.7));
/// Whether scroll events along the axis that a view inside does not use come here; no.
- (BOOL)wantsForwardedScrollEventsForAxis:(NSEventGestureAxis)axis API_AVAILABLE(macos(10.7));
/// Another object to send the action to when the responder cannot; none.
- (nullable id)supplementalTargetForAction:(SEL)action sender:(nullable id)sender API_AVAILABLE(macos(10.7));
@end

@interface NSResponder (NSErrorPresentation)
/// Lets the responder change the error, then passes it up the chain; at the end the application
/// shows it as a sheet on the window and tells the delegate whether it recovered.
- (void)presentError:(NSError *)error modalForWindow:(NSWindow *)window delegate:(nullable id)delegate didPresentSelector:(nullable SEL)didPresentSelector contextInfo:(nullable void *)contextInfo;
/// Lets the responder change the error, then passes it up the chain; at the end the application
/// shows it in an alert, and answers whether the error was recovered from.
- (BOOL)presentError:(NSError *)error;
/// The error to show in place of the one given; the same one unless a subclass changes it.
- (NSError *)willPresentError:(NSError *)error;
@end

/// Actions a plain responder does not answer, though they are declared for it: subclasses that
/// can do them implement them.
@interface NSResponder (NSResponderSubclassActions)
/// Runs the find bar action the sender's tag names.
- (void)performTextFinderAction:(nullable id)sender API_AVAILABLE(macos(10.7));
/// Opens a new window as a tab of the window.
- (IBAction)newWindowForTab:(nullable id)sender API_AVAILABLE(macos(10.12));
/// Shows the Writing Tools for the selection.
- (IBAction)showWritingTools:(nullable id)sender API_AVAILABLE(macos(15.2));
@end

/// Members the SDK deprecated before Swift could call them; written in Objective-C.
@interface NSResponder (NSResponderDeprecated)
/// Whether the responder acted on the keyboard mnemonic; never.
- (BOOL)performMnemonic:(NSString *)string API_DEPRECATED("This has always returned NO and had no effect on macOS", macos(10.0,10.8));
/// The interface style of the responder; always none.
- (NSInterfaceStyle)interfaceStyle API_DEPRECATED("", macos(10.0,10.8));
/// Does nothing: the style stays none.
- (void)setInterfaceStyle:(NSInterfaceStyle)interfaceStyle API_DEPRECATED("", macos(10.0,10.8));
@end

@interface NSResponder (NSRestorableState)
/// Writes the responder's own restorable state; none for a plain responder.
- (void)encodeRestorableStateWithCoder:(NSCoder *)coder API_AVAILABLE(macos(10.7));
/// Writes the restorable state, as encodeRestorableStateWithCoder: does, on the calling thread.
- (void)encodeRestorableStateWithCoder:(NSCoder *)coder backgroundQueue:(NSOperationQueue *)queue API_AVAILABLE(macos(10.13));
/// Reads back the responder's own restorable state; none for a plain responder.
- (void)restoreStateWithCoder:(NSCoder *)coder API_AVAILABLE(macos(10.7));
/// The key paths whose values are saved with the responder's state; none.
@property (class, readonly, copy) NSArray<NSString *> *restorableStateKeyPaths API_AVAILABLE(macos(10.7));
/// The classes a restorable key path's saved value may be read back as; none.
+ (NSArray<Class> *)allowedClassesForRestorableStateKeyPath:(NSString *)keyPath API_AVAILABLE(macos(12.0));
@end

NS_ASSUME_NONNULL_END
