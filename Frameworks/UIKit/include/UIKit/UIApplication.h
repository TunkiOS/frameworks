#import <Foundation/Foundation.h>
#import <UIKit/UIResponder.h>
#import <UIKit/UIEvent.h>
#import <UIKit/UIWindow.h>

NS_ASSUME_NONNULL_BEGIN

@class UIApplication;

/// Where the app is in its life: in front and taking input, in front but
/// interrupted, or out of sight.
typedef NS_ENUM(NSInteger, UIApplicationState) {
    /// In front and taking input.
    UIApplicationStateActive,
    /// In front but not taking input, as while launching or interrupted.
    UIApplicationStateInactive,
    /// Out of sight.
    UIApplicationStateBackground,
} NS_SWIFT_NAME(UIApplication.State);

/// The keys of the dictionary an app is launched with.
typedef NSString *UIApplicationLaunchOptionsKey NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(UIApplication.LaunchOptionsKey);
/// The keys of the dictionary that comes with a URL to open.
typedef NSString *UIApplicationOpenExternalURLOptionsKey NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(UIApplication.OpenExternalURLOptionsKey);

/// What the app's delegate is told about the app's life. Every method is
/// optional.
@protocol UIApplicationDelegate <NSObject>
@optional
/// The app has launched; the answer says whether it can handle what it was launched for.
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(nullable NSDictionary<UIApplicationLaunchOptionsKey, id> *)launchOptions;
/// The app became the active one.
- (void)applicationDidBecomeActive:(UIApplication *)application;
/// The app is about to stop being the active one.
- (void)applicationWillResignActive:(UIApplication *)application;
/// The app went out of sight.
- (void)applicationDidEnterBackground:(UIApplication *)application;
/// The app is coming back into sight.
- (void)applicationWillEnterForeground:(UIApplication *)application;
/// The app is about to end.
- (void)applicationWillTerminate:(UIApplication *)application;
/// The app is using more memory than it should.
- (void)applicationDidReceiveMemoryWarning:(UIApplication *)application;
/// A URL was handed to the app; the answer says whether it was opened.
- (BOOL)application:(UIApplication *)app openURL:(NSURL *)url options:(NSDictionary<UIApplicationOpenExternalURLOptionsKey, id> *)options;
/// The window the app's interface is in, if the delegate keeps it.
@property (nullable, nonatomic, strong) UIWindow *window;
@optional
/// Whether the app takes up an activity handed over from another device; never asked here.
- (BOOL)application:(id)a0 continueUserActivity:(id)a1 restorationHandler:(void (^)(void))a2;
/// The oldest form of the URL-opening question; never asked here.
- (BOOL)application:(id)a0 handleOpenURL:(id)a1;
/// The older form of the URL-opening question, naming the app the URL came
/// from; never asked here.
- (BOOL)application:(id)a0 openURL:(id)a1 sourceApplication:(id)a2 annotation:(id)a3;
/// Whether a kind of app extension, such as a custom keyboard, may be used;
/// never asked here.
- (BOOL)application:(id)a0 shouldAllowExtensionPointIdentifier:(id)a1;
/// Whether saved interface state is to be restored; never asked here.
- (BOOL)application:(id)a0 shouldRestoreApplicationState:(id)a1;
/// Whether saved interface state is to be restored, with secure decoding;
/// never asked here.
- (BOOL)application:(id)a0 shouldRestoreSecureApplicationState:(id)a1;
/// Whether interface state is to be saved; never asked here.
- (BOOL)application:(id)a0 shouldSaveApplicationState:(id)a1;
/// Whether interface state is to be saved, with secure coding; never asked here.
- (BOOL)application:(id)a0 shouldSaveSecureApplicationState:(id)a1;
/// Whether the app will take up a handed-over activity whose data is still
/// coming; never asked here.
- (BOOL)application:(id)a0 willContinueUserActivityWithType:(id)a1;
/// The app is about to finish launching; never sent here.
- (BOOL)application:(id)a0 willFinishLaunchingWithOptions:(id)a1;
/// Whether key commands are adapted to the keyboard layout; never asked here.
- (BOOL)applicationShouldAutomaticallyLocalizeKeyCommands:(id)a0;
/// The orientations a window may take; never asked here.
- (NSUInteger)application:(id)a0 supportedInterfaceOrientationsForWindow:(id)a1;
/// The configuration for a new scene; never asked here.
- (id)application:(id)a0 configurationForConnectingSceneSession:(id)a1 options:(id)a2;
/// An object that handles a Siri intent; never asked here.
- (id)application:(id)a0 handlerForIntent:(id)a1;
/// A controller to restore saved state into; never asked here.
- (id)application:(id)a0 viewControllerWithRestorationIdentifierPath:(id)a1 coder:(id)a2;
/// The status bar changed size; never sent here.
- (void)application:(id)a0 didChangeStatusBarFrame:(CGRect)a1;
/// The status bar turned; never sent here.
- (void)application:(id)a0 didChangeStatusBarOrientation:(NSInteger)a1;
/// Saved app state was read back; never sent here.
- (void)application:(id)a0 didDecodeRestorableStateWithCoder:(id)a1;
/// The user closed scenes for good; never sent here.
- (void)application:(id)a0 didDiscardSceneSessions:(id)a1;
/// A handed-over activity could not be taken up; never sent here.
- (void)application:(id)a0 didFailToContinueUserActivityWithType:(id)a1 error:(id)a2;
/// Registering for push notifications failed; never sent here.
- (void)application:(id)a0 didFailToRegisterForRemoteNotificationsWithError:(id)a1;
/// A local notification arrived (the old way); never sent here.
- (void)application:(id)a0 didReceiveLocalNotification:(id)a1;
/// A push notification arrived, with time to fetch data for it; never sent here.
- (void)application:(id)a0 didReceiveRemoteNotification:(id)a1 fetchCompletionHandler:(void (^)(void))a2;
/// A push notification arrived (the old way); never sent here.
- (void)application:(id)a0 didReceiveRemoteNotification:(id)a1;
/// Registering for push notifications succeeded; never sent here.
- (void)application:(id)a0 didRegisterForRemoteNotificationsWithDeviceToken:(id)a1;
/// The user answered a notification permission request (the old way);
/// never sent here.
- (void)application:(id)a0 didRegisterUserNotificationSettings:(id)a1;
/// An activity being handed over was brought up to date; never sent here.
- (void)application:(id)a0 didUpdateUserActivity:(id)a1;
/// The user chose an action of a local notification; never sent here.
- (void)application:(id)a0 handleActionWithIdentifier:(id)a1 forLocalNotification:(id)a2 completionHandler:(void (^)(void))a3;
/// The user chose an action of a local notification, with typed text;
/// never sent here.
- (void)application:(id)a0 handleActionWithIdentifier:(id)a1 forLocalNotification:(id)a2 withResponseInfo:(id)a3 completionHandler:(void (^)(void))a4;
/// The user chose an action of a push notification; never sent here.
- (void)application:(id)a0 handleActionWithIdentifier:(id)a1 forRemoteNotification:(id)a2 completionHandler:(void (^)(void))a3;
/// The user chose an action of a push notification, with typed text;
/// never sent here.
- (void)application:(id)a0 handleActionWithIdentifier:(id)a1 forRemoteNotification:(id)a2 withResponseInfo:(id)a3 completionHandler:(void (^)(void))a4;
/// A background download or upload session has news; never sent here.
- (void)application:(id)a0 handleEventsForBackgroundURLSession:(id)a1 completionHandler:(void (^)(void))a2;
/// A Siri intent is to be carried out; never sent here.
- (void)application:(id)a0 handleIntent:(id)a1 completionHandler:(void (^)(void))a2;
/// A request came from a watch app; never sent here.
- (void)application:(id)a0 handleWatchKitExtensionRequest:(id)a1 reply:(void (^)(void))a2;
/// The user chose a Home Screen quick action; never sent here.
- (void)application:(id)a0 performActionForShortcutItem:(id)a1 completionHandler:(void (^)(void))a2;
/// The app may fetch new data in the background; never sent here.
- (void)application:(id)a0 performFetchWithCompletionHandler:(void (^)(void))a1;
/// The user accepted a shared iCloud record; never sent here.
- (void)application:(id)a0 userDidAcceptCloudKitShareWithMetadata:(id)a1;
/// The status bar is about to change size; never sent here.
- (void)application:(id)a0 willChangeStatusBarFrame:(CGRect)a1;
/// The status bar is about to turn; never sent here.
- (void)application:(id)a0 willChangeStatusBarOrientation:(NSInteger)a1 duration:(double)a2;
/// App state is about to be saved; never sent here.
- (void)application:(id)a0 willEncodeRestorableStateWithCoder:(id)a1;
/// The app has launched (the form without options); never sent here.
- (void)applicationDidFinishLaunching:(id)a0;
/// Protected files can be read again; never sent here.
- (void)applicationProtectedDataDidBecomeAvailable:(id)a0;
/// Protected files are about to be locked; never sent here.
- (void)applicationProtectedDataWillBecomeUnavailable:(id)a0;
/// The app should ask for Health access; never sent here.
- (void)applicationShouldRequestHealthAuthorization:(id)a0;
/// The time changed a lot, at midnight or with the time zone, say;
/// never sent here.
- (void)applicationSignificantTimeChange:(id)a0;
@end

/// The one object that stands for the running app: it holds the delegate and
/// the app's state, sends events to windows, and sends actions along the
/// responder chain. Nothing here drives an event loop; a platform layer
/// installs an event pump and the lifecycle calls below.
NS_SWIFT_UI_ACTOR
@interface UIApplication : UIResponder

/// Not available: use the shared application.
- (instancetype)init NS_UNAVAILABLE;

/// The app's application object, made when first asked for.
@property (class, nonatomic, readonly) UIApplication *sharedApplication NS_SWIFT_NAME(shared);

/// The object told about the app's life; not retained.
@property (nullable, nonatomic, assign) id<UIApplicationDelegate> delegate;
/// Whether the app is active, inactive or in the background.
@property (nonatomic, readonly) UIApplicationState applicationState;
/// Whether the screen is kept from dimming and locking while the app runs;
/// only the value is kept here.
@property (nonatomic, getter=isIdleTimerDisabled) BOOL idleTimerDisabled;

/// The window that takes keyboard input.
@property (nullable, nonatomic, readonly) UIWindow *keyWindow;
/// Every window of the app, lowest level first.
@property (nonatomic, readonly) NSArray<UIWindow *> *windows;

/// Hands an event to the window it belongs to: a touch goes to the window it
/// began in, or to the front window that contains it.
- (void)sendEvent:(UIEvent *)event NS_SWIFT_NAME(sendEvent(_:));

/// Sends an action message. With a target it goes there; without one, it
/// goes to the first object that can take it, from the first responder (or
/// the sender, if it is a responder) up the chain. The answer is whether
/// something took it.
- (BOOL)sendAction:(SEL)action to:(nullable id)target from:(nullable id)sender forEvent:(nullable UIEvent *)event;

/// Whether the app can open the URL: only schemes registered with `_compatRegisterScheme:`.
- (BOOL)canOpenURL:(NSURL *)url NS_SWIFT_NAME(canOpenURL(_:));
/// Records the URL as opened, if its scheme can be, and tells the handler.
- (void)openURL:(NSURL *)url options:(NSDictionary<UIApplicationOpenExternalURLOptionsKey, id> *)options completionHandler:(void (^_Nullable)(BOOL success))completion NS_SWIFT_NAME(open(_:options:completionHandler:));

// MARK: Code that runs the app, and the tests

/// Makes a URL scheme one that can be opened.
- (void)_compatRegisterScheme:(NSString *)scheme;
/// The URLs `openURL:...` was asked for, in order.
@property (nonatomic, readonly) NSArray<NSURL *> *_compatOpenedURLs;
/// Hands the delegate a URL that came in from outside.
- (BOOL)_compatReceiveURL:(NSURL *)url options:(nullable NSDictionary<UIApplicationOpenExternalURLOptionsKey, id> *)options;

/// Lifecycle, called by the platform layer. Launch sets the delegate (if
/// one is given), tells it the app finished launching while inactive, then
/// makes the app active.
- (void)_compatLaunchWithDelegate:(nullable id<UIApplicationDelegate>)delegate options:(nullable NSDictionary<UIApplicationLaunchOptionsKey, id> *)options;
/// Becomes active and tells the delegate; nothing if already active.
- (void)_compatBecomeActive;
/// Tells the delegate, then becomes inactive; only an active app does.
- (void)_compatResignActive;
/// Goes to the background, resigning first if active, then tells the
/// delegate.
- (void)_compatEnterBackground;
/// Tells the delegate, then comes back from the background as inactive.
- (void)_compatEnterForeground;
/// Tells the delegate the app is about to end.
- (void)_compatTerminate;
/// Tells the delegate about a memory warning.
- (void)_compatReceiveMemoryWarning;

/// The hook a platform layer installs to bring in events; it hands whatever
/// happened to `sendEvent:`.
@property (nullable, nonatomic, copy) void (^_compatEventPump)(UIApplication *application);
/// Calls the event pump once, if one is installed.
- (void)_compatPumpEvents;
/// Tells gesture recognizers that time has reached a moment (in the
/// timestamps' seconds), so holds and waits can end without a touch event.
- (void)_compatAdvanceTimeTo:(NSTimeInterval)time;

@end

NS_ASSUME_NONNULL_END
