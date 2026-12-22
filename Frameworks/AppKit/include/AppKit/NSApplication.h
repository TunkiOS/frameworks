#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSAppearance.h>
#import <AppKit/NSEvent.h>
#import <AppKit/NSMenu.h>
#import <AppKit/NSPasteboard.h>
#import <AppKit/NSResponder.h>
#import <AppKit/NSUserInterfaceValidation.h>
#import <AppKit/NSWindow.h>

@protocol NSApplicationDelegate;

NS_ASSUME_NONNULL_BEGIN

/// Whether and how the program shows itself to the user.
typedef NS_ENUM(NSInteger, NSApplicationActivationPolicy) {
    /// An ordinary application, with a presence in the dock and a menu bar.
    NSApplicationActivationPolicyRegular,
    /// No dock presence or menu bar, but it may be activated.
    NSApplicationActivationPolicyAccessory,
    /// It may not show windows or be activated.
    NSApplicationActivationPolicyProhibited,
} NS_SWIFT_NAME(NSApplication.ActivationPolicy);

/// What the delegate answers when asked whether the program may quit.
typedef NS_ENUM(NSUInteger, NSApplicationTerminateReply) {
    /// Do not quit.
    NSTerminateCancel = 0,
    /// Quit now.
    NSTerminateNow = 1,
    /// Not yet: the delegate will say when, with replyToApplicationShouldTerminate:.
    NSTerminateLater = 2,
} NS_SWIFT_NAME(NSApplication.TerminateReply);

/// The program as a whole: its windows, its main menu, its delegate and the
/// loop that takes events from a queue and sends them out. There is one,
/// made the first time it is asked for. Nothing here talks to an operating
/// system. A platform backend feeds the queue with postEvent:atStart: (from
/// any thread) or with an event source it installs, and may report
/// activation and window changes; the program's own code sees the same
/// calls it would on a Mac. run keeps going until stop: or terminate: is
/// called, and terminate: ends with a handler the backend installs.
NS_SWIFT_UI_ACTOR
@interface NSApplication : NSResponder <NSUserInterfaceValidations, NSMenuItemValidation>

/// The one application; the first call makes it from the class it is sent to, so a subclass asks first to be the one.
@property (class, readonly, strong) __kindof NSApplication *sharedApplication NS_SWIFT_NAME(shared);

/// Makes the application and records it as the shared one, unless there already is one.
- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// The object told about the launch, activation, hiding and quitting. Not retained.
@property (nullable, weak) id<NSApplicationDelegate> delegate;

// MARK: State

/// Whether the application is the active one, the one the keyboard goes to.
@property (getter=isActive, readonly) BOOL active NS_SWIFT_NAME(isActive);
/// Whether the application is hidden.
@property (getter=isHidden, readonly) BOOL hidden NS_SWIFT_NAME(isHidden);
/// Whether run is going: yes from its start until stop: or the end of the program.
@property (getter=isRunning, readonly) BOOL running NS_SWIFT_NAME(isRunning);
/// How the program shows itself. Taken from the main bundle's property list: a bundle with LSBackgroundOnly set is prohibited, one with LSUIElement set is an accessory, any other bundle is regular; a program not in a bundle is prohibited.
- (NSApplicationActivationPolicy)activationPolicy;
/// Changes the policy; always succeeds here.
- (BOOL)setActivationPolicy:(NSApplicationActivationPolicy)activationPolicy;
/// Makes the application active, whatever else was; the delegate and observers are told if it was not.
- (void)activateIgnoringOtherApps:(BOOL)flag NS_SWIFT_NAME(activate(ignoringOtherApps:));
/// Makes the application active.
- (void)activate;
/// Makes the application inactive; the delegate and observers are told if it was active.
- (void)deactivate;
/// Hides the application; the delegate and observers are told.
- (void)hide:(nullable id)sender;
/// Shows the application again.
- (void)unhide:(nullable id)sender;
/// Shows the application again without activating it.
- (void)unhideWithoutActivation;

// MARK: Windows and menus

/// Every window the program made that still exists, shown or not, oldest first.
@property (readonly, copy) NSArray<NSWindow *> *windows;
/// The window with the number, or nil.
- (nullable NSWindow *)windowWithWindowNumber:(NSInteger)windowNum NS_SWIFT_NAME(window(withWindowNumber:));
/// The menu shown across the top of the screen, or nil.
@property (nullable, strong) NSMenu *mainMenu;
/// The menu that lists the windows, or nil; it is only remembered.
@property (nullable, strong) NSMenu *windowsMenu;
/// The menu for help, or nil; it is only remembered.
@property (nullable, strong) NSMenu *helpMenu;
/// Tells each window about a change that may need a redisplay; only the notifications are sent.
- (void)updateWindows;
/// Marks windows as needing to be updated; the flag is not kept.
- (void)setWindowsNeedUpdate:(BOOL)needUpdate;

// MARK: Running

/// Tells the delegate and observers that launching is about to finish. Safe to call more than once, which tells them again. The matching did-finish-launching comes when the event loop first runs.
- (void)finishLaunching;
/// Finishes launching if that was not done, then takes events and sends them until stop: is called.
- (void)run;
/// Ends run after the event being handled; does nothing when run is not going.
- (void)stop:(nullable id)sender;
/// Asks the delegate whether to quit; unless it says no, tells it and observers the application will terminate and ends the program with the handler a backend installs, or exit(0).
- (void)terminate:(nullable id)sender;
/// Answers a delegate that replied NSTerminateLater: yes finishes quitting, no cancels.
- (void)replyToApplicationShouldTerminate:(BOOL)shouldTerminate;

// MARK: Events

/// Sends the event on: a key-down goes to the key window's views as a key equivalent, then to the main menu, and then to the window like the other events; mouse and other events go to the window they name, and key events with no window to the key window; events no window takes, such as application-defined ones, are dropped.
- (void)sendEvent:(NSEvent *)event NS_SWIFT_NAME(sendEvent(_:));
/// Puts an event in the queue, first or last. Safe to call from any thread.
- (void)postEvent:(NSEvent *)event atStart:(BOOL)atStart NS_SWIFT_NAME(postEvent(_:atStart:));
/// The event last taken from the queue by nextEventMatchingMask:untilDate:inMode:dequeue:.
@property (nullable, readonly, strong) NSEvent *currentEvent;
/// The first queued event whose type is in the mask, taken out of the queue if asked and recorded as the current event. If there is none, waits for one until the date (a nil or past date does not wait), meanwhile running the run loop in the mode, or the event source if a backend installed one; nil if the date passes.
- (nullable NSEvent *)nextEventMatchingMask:(NSEventMask)mask untilDate:(nullable NSDate *)expiration inMode:(NSRunLoopMode)mode dequeue:(BOOL)deqFlag NS_SWIFT_NAME(nextEvent(matching:until:inMode:dequeue:));
/// Drops the queued events in the mask that come before the event, or all of them if the event is nil or not queued.
- (void)discardEventsMatchingMask:(NSEventMask)mask beforeEvent:(nullable NSEvent *)lastEvent NS_SWIFT_NAME(discardEvents(matching:before:));

// MARK: Actions

/// Sends the action to the target, or if there is none to the first object that responds to it, with the sender as its argument; whether anything received it. A target that does not respond is not sent it, where a Mac raises an exception.
- (BOOL)sendAction:(SEL)action to:(nullable id)target from:(nullable id)sender NS_SWIFT_NAME(sendAction(_:to:from:));
/// The object an action goes to when it has no target: the first that responds to it in the responder chains of the key window and the main window, then their delegates, then the application, then its delegate.
- (nullable id)targetForAction:(SEL)action NS_SWIFT_NAME(target(forAction:));
/// The target itself if there is one, whether or not it responds; otherwise what targetForAction: finds.
- (nullable id)targetForAction:(SEL)action to:(nullable id)target from:(nullable id)sender NS_SWIFT_NAME(target(forAction:to:from:));

// MARK: Validation

/// Whether the menu item's action can be performed on the application; yes for all of them.
- (BOOL)validateMenuItem:(NSMenuItem *)menuItem NS_SWIFT_NAME(validateMenuItem(_:));
/// Whether the item's action can be performed on the application; yes for all of them.
- (BOOL)validateUserInterfaceItem:(id <NSValidatedUserInterfaceItem>)item NS_SWIFT_NAME(validateUserInterfaceItem(_:));
/// Performs the action as a responder does, here or up the chain, and failing that has the delegate perform it if it can.
- (BOOL)tryToPerform:(SEL)action with:(nullable id)object NS_SWIFT_NAME(tryToPerform(_:with:));
/// The delegate, when it answers for the types; otherwise nil.
- (nullable id)validRequestorForSendType:(nullable NSPasteboardType)sendType returnType:(nullable NSPasteboardType)returnType;

// MARK: For a platform backend

/// Installs a function that waits for events. When nextEventMatchingMask:untilDate:inMode:dequeue: has nothing queued it calls the function, which should take what the operating system has for the program, post it with postEvent:atStart:, and return when it has, or by the deadline. Nil removes it.
- (void)_compatSetEventSource:(nullable void (^)(NSDate *deadline))source NS_SWIFT_NAME(_compatSetEventSource(_:));
/// Installs what ends the program after terminate: has decided to quit; without one, exit(0) is called.
- (void)_compatSetTerminationHandler:(nullable void (^)(void))handler NS_SWIFT_NAME(_compatSetTerminationHandler(_:));
/// Records that the operating system made the application active or not; tells the delegate and observers when that changes it.
- (void)_compatSetActive:(BOOL)active NS_SWIFT_NAME(_compatSetActive(_:));

@end

/// References the system declares as not retained (assign, unsafe_unretained or weak). Here each
/// reads nil once its object is gone, where an assign reference of the system would dangle.
@interface NSApplication (UnretainedReferences)

/// The window that receives key events, or nil.
@property (nullable, readonly, weak) NSWindow *keyWindow;
/// The window the application's document or main work is in, or nil.
@property (nullable, readonly, weak) NSWindow *mainWindow;

@end

/// What the application tells its delegate. Every method is optional; each notification has the application as its object.
@protocol NSApplicationDelegate <NSObject>
@optional
/// Launching is about to finish.
- (void)applicationWillFinishLaunching:(NSNotification *)notification;
/// Launching finished; the notification's user info has NSApplicationLaunchIsDefaultLaunchKey as yes.
- (void)applicationDidFinishLaunching:(NSNotification *)notification;
/// Asked when the program is told to quit.
- (NSApplicationTerminateReply)applicationShouldTerminate:(NSApplication *)sender;
/// The program is about to quit.
- (void)applicationWillTerminate:(NSNotification *)notification;
/// The application is about to become active.
- (void)applicationWillBecomeActive:(NSNotification *)notification;
/// The application became active.
- (void)applicationDidBecomeActive:(NSNotification *)notification;
/// The application is about to stop being active.
- (void)applicationWillResignActive:(NSNotification *)notification;
/// The application stopped being active.
- (void)applicationDidResignActive:(NSNotification *)notification;
/// The application is about to be hidden.
- (void)applicationWillHide:(NSNotification *)notification;
/// The application was hidden.
- (void)applicationDidHide:(NSNotification *)notification;
/// The application is about to be shown again.
- (void)applicationWillUnhide:(NSNotification *)notification;
/// The application was shown again.
- (void)applicationDidUnhide:(NSNotification *)notification;
/// The windows are about to be updated.
- (void)applicationWillUpdate:(NSNotification *)notification;
/// The windows were updated.
- (void)applicationDidUpdate:(NSNotification *)notification;
@optional
- (void)application:(nonnull NSApplication *)application openURLs:(nonnull NSArray<NSURL *> *)urls;
- (BOOL)application:(nonnull NSApplication *)sender openFile:(nonnull NSString *)filename;
- (void)application:(nonnull NSApplication *)sender openFiles:(nonnull NSArray<NSString *> *)filenames;
- (BOOL)application:(nonnull NSApplication *)sender openTempFile:(nonnull NSString *)filename;
- (BOOL)applicationShouldOpenUntitledFile:(nonnull NSApplication *)sender;
- (BOOL)applicationOpenUntitledFile:(nonnull NSApplication *)sender;
- (BOOL)application:(nonnull id)sender openFileWithoutUI:(nonnull NSString *)filename;
- (BOOL)application:(nonnull NSApplication *)sender printFile:(nonnull NSString *)filename;
- (NSApplicationPrintReply)application:(nonnull NSApplication *)application printFiles:(nonnull NSArray<NSString *> *)fileNames withSettings:(nonnull NSDictionary<NSPrintInfoAttributeKey,id> *)printSettings showPrintPanels:(BOOL)showPrintPanels;
- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(nonnull NSApplication *)sender;
- (BOOL)applicationShouldHandleReopen:(nonnull NSApplication *)sender hasVisibleWindows:(BOOL)hasVisibleWindows;
- (nullable NSMenu *)applicationDockMenu:(nonnull NSApplication *)sender;
- (nonnull NSError *)application:(nonnull NSApplication *)application willPresentError:(nonnull NSError *)error;
- (void)application:(nonnull NSApplication *)application didRegisterForRemoteNotificationsWithDeviceToken:(nonnull NSData *)deviceToken;
- (void)application:(nonnull NSApplication *)application didFailToRegisterForRemoteNotificationsWithError:(nonnull NSError *)error;
- (void)application:(nonnull NSApplication *)application didReceiveRemoteNotification:(nonnull NSDictionary<NSString *,id> *)userInfo;
- (BOOL)applicationSupportsSecureRestorableState:(nonnull NSApplication *)app;
- (nullable id)application:(nonnull NSApplication *)application handlerForIntent:(nonnull INIntent *)intent;
- (void)application:(nonnull NSApplication *)app willEncodeRestorableState:(nonnull NSCoder *)coder;
- (void)application:(nonnull NSApplication *)app didDecodeRestorableState:(nonnull NSCoder *)coder;
- (BOOL)application:(nonnull NSApplication *)application willContinueUserActivityWithType:(nonnull NSString *)userActivityType;
- (BOOL)application:(nonnull NSApplication *)application continueUserActivity:(nonnull NSUserActivity *)userActivity restorationHandler:(nonnull void (^)(NSArray<id<NSUserActivityRestoring>> * _Nonnull __strong))restorationHandler;
- (void)application:(nonnull NSApplication *)application didFailToContinueUserActivityWithType:(nonnull NSString *)userActivityType error:(nonnull NSError *)error;
- (void)application:(nonnull NSApplication *)application didUpdateUserActivity:(nonnull NSUserActivity *)userActivity;
- (void)application:(nonnull NSApplication *)application userDidAcceptCloudKitShareWithMetadata:(nonnull CKShareMetadata *)metadata;
- (BOOL)application:(nonnull NSApplication *)sender delegateHandlesKey:(nonnull NSString *)key;
- (BOOL)applicationShouldAutomaticallyLocalizeKeyEquivalents:(nonnull NSApplication *)application;
- (void)applicationDidChangeScreenParameters:(nonnull NSNotification *)notification;
- (void)applicationDidChangeOcclusionState:(nonnull NSNotification *)notification;
- (void)applicationProtectedDataWillBecomeUnavailable:(nonnull NSNotification *)notification;
- (void)applicationProtectedDataDidBecomeAvailable:(nonnull NSNotification *)notification;
@end

@interface NSApplication (NSAppearanceCustomization) <NSAppearanceCustomization>
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wavailability"
/// The explicitly assigned application appearance.
@property (nullable, strong) NSAppearance *appearance API_AVAILABLE(macos(10.14)) API_UNAVAILABLE(macCatalyst);
/// The application appearance resolved against the desktop.
@property (readonly, strong) NSAppearance *effectiveAppearance API_AVAILABLE(macos(10.14)) API_UNAVAILABLE(macCatalyst);
#pragma clang diagnostic pop
@end

/// Modal windows, user attention requests, presentation options and other application-wide settings. Nothing here reaches the operating system; a backend reads the state.
@interface NSApplication (NSApplicationSettings)

/// Runs a modal loop for a window until `stopModal`, `stopModalWithCode:` or `abortModal` ends it; returns the code.
- (NSModalResponse)runModalForWindow:(NSWindow *)window NS_SWIFT_NAME(runModal(for:));
/// Ends the modal loop with the stop response.
- (void)stopModal;
/// Ends the modal loop with a code.
- (void)stopModalWithCode:(NSModalResponse)returnCode NS_SWIFT_NAME(stopModal(withCode:));
/// Ends the modal loop with the abort response.
- (void)abortModal;
/// The window of the modal loop that is running, or nil.
@property (readonly, strong, nullable) NSWindow *modalWindow;
/// Asks for the user's attention; returns a number to cancel the request with.
- (NSInteger)requestUserAttention:(NSRequestUserAttentionType)requestType;
/// Cancels a request for attention.
- (void)cancelUserAttentionRequest:(NSInteger)request;
/// Calls the block for each window, front first, until it sets the stop flag.
- (void)enumerateWindowsWithOptions:(NSWindowListOptions)options usingBlock:(void (NS_NOESCAPE ^)(NSWindow *window, BOOL *stop))block NS_SWIFT_NAME(enumerateWindows(options:using:));
/// The windows, front to back.
@property (readonly, copy) NSArray<NSWindow *> *orderedWindows;
/// Sends a message to each window, front first; returns the first that answers yes.
- (nullable NSWindow *)makeWindowsPerform:(SEL)selector inOrder:(BOOL)inOrder;
/// Brings every window of the application to the front.
- (void)arrangeInFront:(nullable id)sender;
/// Miniaturizes every window.
- (void)miniaturizeAll:(nullable id)sender;
/// What the system interface hides while the application is active.
@property NSApplicationPresentationOptions presentationOptions;
/// What the system interface hides now.
@property (readonly) NSApplicationPresentationOptions currentSystemPresentationOptions;
/// Whether any of the application's windows can be seen.
@property (readonly) NSApplicationOcclusionState occlusionState;
/// The direction the interface runs in; left to right.
@property (readonly) NSUserInterfaceLayoutDirection userInterfaceLayoutDirection;
/// Whether keyboard navigation reaches every control; no.
@property (readonly, getter=isFullKeyboardAccessEnabled) BOOL fullKeyboardAccessEnabled;
/// Whether protected data can be read; yes.
@property (readonly, getter=isProtectedDataAvailable) BOOL protectedDataAvailable;
/// The menu services are listed in.
@property (nullable, strong) NSMenu *servicesMenu;
/// The object that provides services.
@property (nullable, strong) id servicesProvider;

@end

@class NSImage;

/// Hiding other applications, and the application's icon.
@interface NSApplication (NSApplicationOtherApplications)

/// Asks to hide every other application; this one has no others to hide.
- (void)hideOtherApplications:(nullable id)sender;
/// Asks to show every hidden application; this one has no others to show.
- (void)unhideAllApplications:(nullable id)sender;
/// Keeps the window the current mouse-down event would bring forward where it is; nothing is reordered here.
- (void)preventWindowOrdering;
/// The application's icon: a copy of the one set, else the bundle's, else a blank 128 by 128 image.
@property (null_resettable, strong) NSImage *applicationIconImage;

@end

@class NSDocument, NSGraphicsContext, NSRunningApplication;

@interface NSApplication (NSApplicationMore)
/// Lets another application activate in this one's place; there is no other here, so nothing happens.
- (void)yieldActivationToApplication:(NSRunningApplication *)application API_AVAILABLE(macos(14.0)) NS_SWIFT_NAME(yieldActivation(to:));
/// Starts a modal session for the window, showing it as key, and returns its token.
- (NSModalSession)beginModalSessionForWindow:(NSWindow *)window NS_RETURNS_INNER_POINTER;
/// Sends the events waiting, without waiting for more; continue while the session runs, else the code it was stopped with.
- (NSModalResponse)runModalSession:(NSModalSession)session NS_SWIFT_NAME(runModalSession(_:));
/// Ends a modal session.
- (void)endModalSession:(NSModalSession)session NS_SWIFT_NAME(endModalSession(_:));
/// Writes the exception's name and reason to the log.
- (void)reportException:(NSException *)exception NS_SWIFT_NAME(reportException(_:));
/// Answers a request to open or print; nothing waits for it here.
- (void)replyToOpenOrPrint:(NSApplicationDelegateReply)reply;
/// Retitles the Window menu's item for the window, to the file's name when the title is a path.
- (void)changeWindowsItem:(NSWindow *)win title:(NSString *)string filename:(BOOL)isFilename;
/// Names the kinds of data the application's services take and give; there is no Services menu here.
- (void)registerServicesMenuSendTypes:(NSArray<NSPasteboardType> *)sendTypes returnTypes:(NSArray<NSPasteboardType> *)returnTypes;
/// Shows the standard About panel; there is none here.
- (void)orderFrontStandardAboutPanel:(nullable id)sender;
/// Shows the standard About panel with the options; there is none here.
- (void)orderFrontStandardAboutPanelWithOptions:(NSDictionary<NSAboutPanelOptionKey, id> *)optionsDictionary;
/// Asks for remote notifications; there is no service for them here.
- (void)registerForRemoteNotifications API_AVAILABLE(macos(10.14));
/// Stops remote notifications.
- (void)unregisterForRemoteNotifications API_AVAILABLE(macos(10.7));
/// Whether the application gets remote notifications; no.
@property(readonly, getter=isRegisteredForRemoteNotifications) BOOL registeredForRemoteNotifications API_AVAILABLE(macos(10.14));
/// Asks for remote notifications of the kinds; there is no service for them here.
- (void)registerForRemoteNotificationTypes:(NSRemoteNotificationType)types API_AVAILABLE(macos(10.7)) NS_SWIFT_NAME(registerForRemoteNotifications(matching:));
/// The kinds of remote notification the application gets; none.
@property (readonly) NSRemoteNotificationType enabledRemoteNotificationTypes API_AVAILABLE(macos(10.7));
/// Shows the sheet on the window; when it ends, sends the selector to the delegate with the sheet, the code and the context.
- (void)beginSheet:(NSWindow *)sheet modalForWindow:(NSWindow *)docWindow modalDelegate:(nullable id)modalDelegate didEndSelector:(nullable SEL)didEndSelector contextInfo:(null_unspecified void *)contextInfo API_DEPRECATED("Use -[NSWindow beginSheet:completionHandler:] instead", macos(10.0,10.10));
/// Ends the sheet with the stop code.
- (void)endSheet:(NSWindow *)sheet API_DEPRECATED("Use -[NSWindow endSheet:] instead", macos(10.0,10.10));
/// Ends the sheet with the code.
- (void)endSheet:(NSWindow *)sheet returnCode:(NSInteger)returnCode API_DEPRECATED("Use -[NSWindow endSheet:returnCode:] instead", macos(10.0,10.10));
/// The application's graphics context; always nil.
@property (nullable, readonly, strong) NSGraphicsContext *context API_DEPRECATED("This method always returns nil. If you need access to the current drawing context, use [NSGraphicsContext currentContext] inside of a draw operation.", macos(10.0,10.12));
/// Whether a Customize Touch Bar item is added to the View menu; no, and setting it changes nothing.
@property (getter=isAutomaticCustomizeTouchBarMenuItemEnabled) BOOL automaticCustomizeTouchBarMenuItemEnabled API_AVAILABLE(macos(10.12.2));
/// Brings the shared colour panel to the front.
- (void)orderFrontColorPanel:(nullable id)sender;
/// The open documents, the most recently opened first.
@property (readonly, copy) NSArray<NSDocument *> *orderedDocuments;
/// Adds a source for the Help menu's search; there is no such search here.
- (void)registerUserInterfaceItemSearchHandler:(id<NSUserInterfaceItemSearching>)handler API_AVAILABLE(macos(10.6));
/// Removes a source for the Help menu's search.
- (void)unregisterUserInterfaceItemSearchHandler:(id<NSUserInterfaceItemSearching>)handler API_AVAILABLE(macos(10.6));
@end

@interface NSApplication (NSApplicationAdditions)
/// Whether the application should keep high dynamic range content to the standard range.
@property (readonly) BOOL applicationShouldSuppressHighDynamicRangeContent API_AVAILABLE(macos(26.0));
/// Lets the application with the bundle identifier activate in this one's place; there is none to activate here.
- (void)yieldActivationToApplicationWithBundleIdentifier:(NSString *)bundleIdentifier API_AVAILABLE(macos(14.0)) NS_SWIFT_NAME(yieldActivation(toApplicationWithBundleIdentifier:));
/// Sends the selector to the target with the argument on a new thread, inside an autorelease pool.
+ (void)detachDrawingThread:(SEL)selector toTarget:(id)target withObject:(nullable id)argument;
/// Shows the character palette; there is none here.
- (void)orderFrontCharacterPalette:(nullable id)sender;
/// Takes the window's item out of the Windows menu.
- (void)removeWindowsItem:(NSWindow *)win;
/// Adds an item for the window to the Windows menu, titled with the string or the file name of the path; a window with an item keeps it.
- (void)addWindowsItem:(NSWindow *)win title:(NSString *)string filename:(BOOL)isFilename;
/// Brings the window's item in the Windows menu up to date; its title stays as it was given.
- (void)updateWindowsItem:(NSWindow *)win;
/// Asks that the application not be opened again at the next log in; nothing opens it here.
- (void)disableRelaunchOnLogin API_AVAILABLE(macos(10.7));
/// Undoes disableRelaunchOnLogin.
- (void)enableRelaunchOnLogin API_AVAILABLE(macos(10.7));
/// Turns on context help, so the next click shows the help of what it is on.
- (void)activateContextHelpMode:(nullable id)sender;
/// Shows the application's help book; there is no help viewer here.
- (void)showHelp:(nullable id)sender;
/// Shows the panel for customizing the Touch Bar; there is no Touch Bar here.
- (IBAction)toggleTouchBarCustomizationPalette:(nullable id)sender API_AVAILABLE(macos(10.12.2));
/// Runs the page layout panel for the shared print settings.
- (void)runPageLayout:(nullable id)sender;
/// Whether the search string matches, ignoring case, the start of a word in the range of the
/// string; the found range then runs from that start to the end of the word the match ends in.
- (BOOL)searchString:(NSString *)searchString inUserInterfaceItemString:(NSString *)stringToSearch searchRange:(NSRange)searchRange foundRange:(nullable NSRange *)foundRange API_AVAILABLE(macos(10.6)) NS_SWIFT_NAME(searchString(_:inUserInterfaceItemString:range:found:));
/// Restores the saved window with the identifier; none is saved here, so the answer is no.
- (BOOL)restoreWindowWithIdentifier:(NSUserInterfaceItemIdentifier)identifier state:(NSCoder *)state completionHandler:(void (^)(NSWindow * _Nullable, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.7));
/// Holds off the end of state restoration until completeStateRestoration; restoration is not run here.
- (void)extendStateRestoration API_AVAILABLE(macos(10.7));
/// Undoes one extendStateRestoration.
- (void)completeStateRestoration API_AVAILABLE(macos(10.7));
@end

/// Members the SDK deprecated before Swift could call them; written in Objective-C.
@interface NSApplication (NSApplicationDeprecated)
/// Runs the window modally, as runModalForWindow: does; the other window is not used.
- (NSInteger)runModalForWindow:(null_unspecified NSWindow *)window relativeToWindow:(null_unspecified NSWindow *)docWindow API_DEPRECATED("Use -[NSWindow beginSheet:completionHandler:] instead", macos(10.0,10.0));
/// Begins a modal session for the window, as beginModalSessionForWindow: does; the other window is not used.
- (NSModalSession)beginModalSessionForWindow:(null_unspecified NSWindow *)window relativeToWindow:(null_unspecified NSWindow *)docWindow NS_RETURNS_INNER_POINTER API_DEPRECATED("Use -[NSWindow beginSheet:completionHandler:] instead", macos(10.0,10.0));
@end

/// A delegate message the SDK also declares on the application, which does not answer it.
@interface NSApplication (NSApplicationUnansweredMessages)
/// Prints the files; only a delegate answers it.
- (void)application:(null_unspecified NSApplication *)sender printFiles:(null_unspecified NSArray<NSString *> *)filenames API_DEPRECATED("", macos(10.3,10.4));
@end

/// Refreshes the system's list of services; no application here registers any, so there is nothing to refresh.
extern void NSUpdateDynamicServices(void) API_UNAVAILABLE(macCatalyst);
/// Performs the named service on the pasteboard's data; no application here offers services, so it returns NO, as macOS does for a service it lacks.
extern BOOL NSPerformService(NSString *itemName, NSPasteboard * _Nullable pboard) API_UNAVAILABLE(macCatalyst);
/// Whether the named service shows in the Services menu: always YES.
extern BOOL NSShowsServicesMenuItem(NSString *itemName) API_UNAVAILABLE(macCatalyst);
/// Changes nothing and returns 0; whether a service shows is the user's choice.
extern NSInteger NSSetShowsServicesMenuItem(NSString *itemName, BOOL enabled) API_UNAVAILABLE(macCatalyst);
/// Keeps the object as the provider of the named services; the application's own provider is not changed.
extern void NSRegisterServicesProvider(id _Nullable provider, NSServiceProviderName name) API_UNAVAILABLE(macCatalyst);
/// Lets go of the provider kept for the name.
extern void NSUnregisterServicesProvider(NSServiceProviderName name) API_UNAVAILABLE(macCatalyst);

/// Makes the shared application, for a program that runs its own event loop; returns YES.
extern BOOL NSApplicationLoad(void) API_UNAVAILABLE(macCatalyst);
/// Makes the shared application of the Info.plist's principal class, loads
/// the main nib or storyboard, and runs the application.
extern int NSApplicationMain(int argc, const char * _Nonnull argv[]) API_UNAVAILABLE(macCatalyst);

NS_ASSUME_NONNULL_END
