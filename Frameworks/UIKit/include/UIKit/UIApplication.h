#import <Foundation/Foundation.h>
#import <UIKit/UIResponder.h>
#import <UIKit/UIEvent.h>
#import <UIKit/UIWindow.h>

NS_ASSUME_NONNULL_BEGIN

@class UIApplication;

/// Where the app is in its life: in front and taking input, in front but
/// interrupted, or out of sight.
typedef NS_ENUM(NSInteger, UIApplicationState) {
    UIApplicationStateActive,
    UIApplicationStateInactive,
    UIApplicationStateBackground,
} NS_SWIFT_NAME(UIApplication.State);

/// The keys of the dictionary an app is launched, or asked to open a URL, with.
typedef NSString *UIApplicationLaunchOptionsKey NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(UIApplication.LaunchOptionsKey);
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
- (BOOL)application:(id)a0 continueUserActivity:(id)a1 restorationHandler:(void (^)(void))a2;
- (BOOL)application:(id)a0 handleOpenURL:(id)a1;
- (BOOL)application:(id)a0 openURL:(id)a1 sourceApplication:(id)a2 annotation:(id)a3;
- (BOOL)application:(id)a0 shouldAllowExtensionPointIdentifier:(id)a1;
- (BOOL)application:(id)a0 shouldRestoreApplicationState:(id)a1;
- (BOOL)application:(id)a0 shouldRestoreSecureApplicationState:(id)a1;
- (BOOL)application:(id)a0 shouldSaveApplicationState:(id)a1;
- (BOOL)application:(id)a0 shouldSaveSecureApplicationState:(id)a1;
- (BOOL)application:(id)a0 willContinueUserActivityWithType:(id)a1;
- (BOOL)application:(id)a0 willFinishLaunchingWithOptions:(id)a1;
- (BOOL)applicationShouldAutomaticallyLocalizeKeyCommands:(id)a0;
- (NSUInteger)application:(id)a0 supportedInterfaceOrientationsForWindow:(id)a1;
- (id)application:(id)a0 configurationForConnectingSceneSession:(id)a1 options:(id)a2;
- (id)application:(id)a0 handlerForIntent:(id)a1;
- (id)application:(id)a0 viewControllerWithRestorationIdentifierPath:(id)a1 coder:(id)a2;
- (void)application:(id)a0 didChangeStatusBarFrame:(CGRect)a1;
- (void)application:(id)a0 didChangeStatusBarOrientation:(NSInteger)a1;
- (void)application:(id)a0 didDecodeRestorableStateWithCoder:(id)a1;
- (void)application:(id)a0 didDiscardSceneSessions:(id)a1;
- (void)application:(id)a0 didFailToContinueUserActivityWithType:(id)a1 error:(id)a2;
- (void)application:(id)a0 didFailToRegisterForRemoteNotificationsWithError:(id)a1;
- (void)application:(id)a0 didReceiveLocalNotification:(id)a1;
- (void)application:(id)a0 didReceiveRemoteNotification:(id)a1 fetchCompletionHandler:(void (^)(void))a2;
- (void)application:(id)a0 didReceiveRemoteNotification:(id)a1;
- (void)application:(id)a0 didRegisterForRemoteNotificationsWithDeviceToken:(id)a1;
- (void)application:(id)a0 didRegisterUserNotificationSettings:(id)a1;
- (void)application:(id)a0 didUpdateUserActivity:(id)a1;
- (void)application:(id)a0 handleActionWithIdentifier:(id)a1 forLocalNotification:(id)a2 completionHandler:(void (^)(void))a3;
- (void)application:(id)a0 handleActionWithIdentifier:(id)a1 forLocalNotification:(id)a2 withResponseInfo:(id)a3 completionHandler:(void (^)(void))a4;
- (void)application:(id)a0 handleActionWithIdentifier:(id)a1 forRemoteNotification:(id)a2 completionHandler:(void (^)(void))a3;
- (void)application:(id)a0 handleActionWithIdentifier:(id)a1 forRemoteNotification:(id)a2 withResponseInfo:(id)a3 completionHandler:(void (^)(void))a4;
- (void)application:(id)a0 handleEventsForBackgroundURLSession:(id)a1 completionHandler:(void (^)(void))a2;
- (void)application:(id)a0 handleIntent:(id)a1 completionHandler:(void (^)(void))a2;
- (void)application:(id)a0 handleWatchKitExtensionRequest:(id)a1 reply:(void (^)(void))a2;
- (void)application:(id)a0 performActionForShortcutItem:(id)a1 completionHandler:(void (^)(void))a2;
- (void)application:(id)a0 performFetchWithCompletionHandler:(void (^)(void))a1;
- (void)application:(id)a0 userDidAcceptCloudKitShareWithMetadata:(id)a1;
- (void)application:(id)a0 willChangeStatusBarFrame:(CGRect)a1;
- (void)application:(id)a0 willChangeStatusBarOrientation:(NSInteger)a1 duration:(double)a2;
- (void)application:(id)a0 willEncodeRestorableStateWithCoder:(id)a1;
- (void)applicationDidFinishLaunching:(id)a0;
- (void)applicationProtectedDataDidBecomeAvailable:(id)a0;
- (void)applicationProtectedDataWillBecomeUnavailable:(id)a0;
- (void)applicationShouldRequestHealthAuthorization:(id)a0;
- (void)applicationSignificantTimeChange:(id)a0;
@end

/// The one object that stands for the running app: it holds the delegate and
/// the app's state, sends events to windows, and sends actions along the
/// responder chain. Nothing here drives an event loop; a platform layer
/// installs an event pump and the lifecycle calls below.
NS_SWIFT_UI_ACTOR
@interface UIApplication : UIResponder

- (instancetype)init NS_UNAVAILABLE;

/// The app's application object, made when first asked for.
@property (class, nonatomic, readonly) UIApplication *sharedApplication NS_SWIFT_NAME(shared);

/// The object told about the app's life; not retained.
@property (nullable, nonatomic, assign) id<UIApplicationDelegate> delegate;
/// Whether the app is active, inactive or in the background.
@property (nonatomic, readonly) UIApplicationState applicationState;
/// Whether the screen may dim and lock while the app runs.
@property (nonatomic, getter=isIdleTimerDisabled) BOOL idleTimerDisabled;

/// The window that takes keyboard input, and every window of the app,
/// lowest level first.
@property (nullable, nonatomic, readonly) UIWindow *keyWindow;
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

/// Lifecycle, called by the platform layer: launch (the delegate's
/// `didFinishLaunching`, then active), and the moves between active,
/// inactive and background, each telling the delegate.
- (void)_compatLaunchWithDelegate:(nullable id<UIApplicationDelegate>)delegate options:(nullable NSDictionary<UIApplicationLaunchOptionsKey, id> *)options;
- (void)_compatBecomeActive;
- (void)_compatResignActive;
- (void)_compatEnterBackground;
- (void)_compatEnterForeground;
- (void)_compatTerminate;
/// Tells the delegate about a memory warning.
- (void)_compatReceiveMemoryWarning;

/// The hook a platform layer installs to bring in events: `_compatPumpEvents`
/// calls it once, and it hands whatever happened to `sendEvent:`.
@property (nullable, nonatomic, copy) void (^_compatEventPump)(UIApplication *application);
- (void)_compatPumpEvents;
/// Tells gesture recognizers that time has reached a moment (in the
/// timestamps' seconds), so holds and waits can end without a touch event.
- (void)_compatAdvanceTimeTo:(NSTimeInterval)time;

@end

NS_ASSUME_NONNULL_END
