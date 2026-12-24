#import <Foundation/Foundation.h>
#import <UIKit/UIResponder.h>
#import <UIKit/UIEvent.h>
#import <UIKit/UIWindow.h>
#import <UIKit/UIInterface.h>
#import <UIKit/UIOrientation.h>
#import <UIKit/UISceneDefinitions.h>

NS_ASSUME_NONNULL_BEGIN

@class UIApplication, UIImage, UIScene, UISceneSession, UISceneConfiguration, UISceneConnectionOptions;
@class UISceneActivationRequestOptions, UISceneDestructionRequestOptions, UISceneSessionActivationRequest;
@class UILocalNotification, UIUserNotificationSettings, UIApplicationShortcutItem;
@class INIntent, INIntentResponse, CKShareMetadata;
@protocol UIStateRestoring, UIUserActivityRestoring;

/// The look of the status bar's content.
typedef NS_ENUM(NSInteger, UIStatusBarStyle) {
    /// Chosen from the interface style.
    UIStatusBarStyleDefault = 0,
    /// Light content, for dark backgrounds.
    UIStatusBarStyleLightContent API_AVAILABLE(ios(7.0), macCatalyst(13.1)) = 1,
    /// Dark content, for light backgrounds.
    UIStatusBarStyleDarkContent API_AVAILABLE(ios(13.0), macCatalyst(13.1)) = 3,
    /// Old names of the light content style and of an opaque black bar.
    UIStatusBarStyleBlackTranslucent API_DEPRECATED("", ios(2.0, 7.0), macCatalyst(13.1, 13.1)) = 1,
    UIStatusBarStyleBlackOpaque API_DEPRECATED("", ios(2.0, 7.0), macCatalyst(13.1, 13.1)) = 2,
};

/// How the status bar shows or hides.
typedef NS_ENUM(NSInteger, UIStatusBarAnimation) {
    /// At once.
    UIStatusBarAnimationNone,
    /// Fading.
    UIStatusBarAnimationFade API_AVAILABLE(ios(3.2), macCatalyst(13.1)),
    /// Sliding.
    UIStatusBarAnimationSlide API_AVAILABLE(ios(3.2), macCatalyst(13.1)),
};

/// Whether the app may be woken in the background.
typedef NS_ENUM(NSInteger, UIBackgroundRefreshStatus) {
    /// Not on this device, and the user cannot turn it on.
    UIBackgroundRefreshStatusRestricted API_AVAILABLE(ios(7.0), macCatalyst(13.1)),
    /// Turned off for this app.
    UIBackgroundRefreshStatusDenied API_AVAILABLE(ios(7.0), macCatalyst(13.1)),
    /// Turned on for this app.
    UIBackgroundRefreshStatusAvailable API_AVAILABLE(ios(7.0), macCatalyst(13.1)),
} API_AVAILABLE(ios(7.0), macCatalyst(13.1));

/// What a background fetch found.
typedef NS_ENUM(NSUInteger, UIBackgroundFetchResult) {
    /// New data.
    UIBackgroundFetchResultNewData API_AVAILABLE(ios(7.0), macCatalyst(13.1)),
    /// Nothing new.
    UIBackgroundFetchResultNoData API_AVAILABLE(ios(7.0), macCatalyst(13.1)),
    /// The fetch failed.
    UIBackgroundFetchResultFailed API_AVAILABLE(ios(7.0), macCatalyst(13.1)),
} API_AVAILABLE(ios(7.0), macCatalyst(13.1));

/// The kinds of remote notification of the old registration call.
typedef NS_OPTIONS(NSUInteger, UIRemoteNotificationType) {
    UIRemoteNotificationTypeNone API_DEPRECATED("", ios(3.0, 8.0), macCatalyst(13.1, 13.1)) = 0,
    UIRemoteNotificationTypeBadge API_DEPRECATED("", ios(3.0, 8.0), macCatalyst(13.1, 13.1)) = 1 << 0,
    UIRemoteNotificationTypeSound API_DEPRECATED("", ios(3.0, 8.0), macCatalyst(13.1, 13.1)) = 1 << 1,
    UIRemoteNotificationTypeAlert API_DEPRECATED("", ios(3.0, 8.0), macCatalyst(13.1, 13.1)) = 1 << 2,
    UIRemoteNotificationTypeNewsstandContentAvailability API_DEPRECATED("", ios(3.0, 8.0), macCatalyst(13.1, 13.1)) = 1 << 3,
} API_DEPRECATED("", ios(3.0, 8.0), macCatalyst(13.1, 13.1));

/// Identifies a background task.
typedef NSUInteger UIBackgroundTaskIdentifier NS_TYPED_ENUM;
/// The identifier that is no task.
extern const UIBackgroundTaskIdentifier UIBackgroundTaskInvalid API_AVAILABLE(ios(4.0), macCatalyst(13.1));
/// Fetch intervals: as often as the system likes, and never.
extern const NSTimeInterval UIApplicationBackgroundFetchIntervalMinimum NS_SWIFT_NAME(UIApplication.backgroundFetchIntervalMinimum) API_AVAILABLE(ios(7.0), macCatalyst(13.1));
extern const NSTimeInterval UIApplicationBackgroundFetchIntervalNever NS_SWIFT_NAME(UIApplication.backgroundFetchIntervalNever) API_AVAILABLE(ios(7.0), macCatalyst(13.1));

/// Where the app is in its life: in front and taking input, in front but
/// interrupted, or out of sight.
typedef NS_ENUM(NSInteger, UIApplicationState) {
    /// In front and taking input.
    UIApplicationStateActive API_AVAILABLE(ios(4.0), macCatalyst(13.1)),
    /// In front but not taking input, as while launching or interrupted.
    UIApplicationStateInactive API_AVAILABLE(ios(4.0), macCatalyst(13.1)),
    /// Out of sight.
    UIApplicationStateBackground API_AVAILABLE(ios(4.0), macCatalyst(13.1)),
} NS_SWIFT_NAME(UIApplication.State) API_AVAILABLE(ios(4.0), macCatalyst(13.1));

/// The keys of the dictionary an app is launched with.
typedef NSString *UIApplicationLaunchOptionsKey NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(UIApplication.LaunchOptionsKey);
/// The keys of the dictionary that comes with a URL to open.
typedef NSString *UIApplicationOpenExternalURLOptionsKey NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(UIApplication.OpenExternalURLOptionsKey);
/// The keys of the options an app is handed with a URL to open.
typedef NSString *UIApplicationOpenURLOptionsKey NS_TYPED_ENUM NS_SWIFT_NAME(UIApplication.OpenURLOptionsKey) API_DEPRECATED("Use UIScene lifecycle and equivalent properties on UISceneOpenURLOptions from a UIOpenURLContext in UIScene.ConnectionOptions.URLContexts instead.", ios(9.0, 26.0), tvos(9.0, 26.0), visionos(1.0, 26.0)) API_UNAVAILABLE(watchos);
/// The bundle identifier of the app that asked for the URL to be opened.
extern UIApplicationOpenURLOptionsKey const UIApplicationOpenURLOptionsSourceApplicationKey NS_SWIFT_NAME(sourceApplication) API_DEPRECATED("", ios(9.0, 26.0), tvos(9.0, 26.0), visionos(1.0, 26.0)) API_UNAVAILABLE(watchos);
/// The property list the asking app passed along with the URL.
extern UIApplicationOpenURLOptionsKey const UIApplicationOpenURLOptionsAnnotationKey NS_SWIFT_NAME(annotation) API_DEPRECATED("", ios(9.0, 26.0), tvos(9.0, 26.0), visionos(1.0, 26.0)) API_UNAVAILABLE(watchos);
/// Whether the document is to be opened in place rather than copied.
extern UIApplicationOpenURLOptionsKey const UIApplicationOpenURLOptionsOpenInPlaceKey NS_SWIFT_NAME(openInPlace) API_DEPRECATED("", ios(9.0, 26.0), tvos(9.0, 26.0), visionos(1.0, 26.0)) API_UNAVAILABLE(watchos);
/// The click or tap attribution of the URL, when there is one.
extern UIApplicationOpenURLOptionsKey const UIApplicationOpenURLOptionsEventAttributionKey NS_SWIFT_NAME(eventAttribution) API_DEPRECATED("", ios(14.5, 26.0), visionos(1.0, 26.0)) API_UNAVAILABLE(watchos, tvos);

/// The name of a kind of app extension the app can refuse.
typedef NSString *UIApplicationExtensionPointIdentifier NS_TYPED_ENUM;

/// What the app's delegate is told about the app's life. Every method is
/// optional.
@protocol UIApplicationDelegate <NSObject>
@optional
/// The app has launched; the answer says whether it can handle what it was launched for.
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(nullable NSDictionary<UIApplicationLaunchOptionsKey, id> *)launchOptions API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// The app became the active one.
- (void)applicationDidBecomeActive:(UIApplication *)application API_DEPRECATED("", ios(2.0, 26.0), macCatalyst(13.1, 26.0));
/// The app is about to stop being the active one.
- (void)applicationWillResignActive:(UIApplication *)application API_DEPRECATED("", ios(2.0, 26.0), macCatalyst(13.1, 26.0));
/// The app went out of sight.
- (void)applicationDidEnterBackground:(UIApplication *)application API_AVAILABLE(ios(4.0), macCatalyst(13.1));
/// The app is coming back into sight.
- (void)applicationWillEnterForeground:(UIApplication *)application API_DEPRECATED("", ios(4.0, 26.0), macCatalyst(13.1, 26.0));
/// The app is about to end.
- (void)applicationWillTerminate:(UIApplication *)application;
/// The app is using more memory than it should.
- (void)applicationDidReceiveMemoryWarning:(UIApplication *)application;
/// A URL was handed to the app; the answer says whether it was opened.
- (BOOL)application:(UIApplication *)app openURL:(NSURL *)url options:(NSDictionary<UIApplicationOpenURLOptionsKey, id> *)options API_DEPRECATED("", ios(9.0, 26.0), macCatalyst(13.1, 26.0));
/// The app is about to finish launching; the answer says whether it can handle what it was launched for.
- (BOOL)application:(UIApplication *)application willFinishLaunchingWithOptions:(nullable NSDictionary<UIApplicationLaunchOptionsKey, id> *)launchOptions API_AVAILABLE(ios(6.0), macCatalyst(13.1));
/// The launch, as a delegate that takes no options hears it.
- (void)applicationDidFinishLaunching:(UIApplication *)application;
/// The configuration of a scene about to connect.
- (UISceneConfiguration *)application:(UIApplication *)application configurationForConnectingSceneSession:(UISceneSession *)connectingSceneSession options:(UISceneConnectionOptions *)options API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// Sessions the user closed.
- (void)application:(UIApplication *)application didDiscardSceneSessions:(NSSet<UISceneSession *> *)sceneSessions API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The orientations a window may take.
- (UIInterfaceOrientationMask)application:(UIApplication *)application supportedInterfaceOrientationsForWindow:(nullable UIWindow *)window API_DEPRECATED("", ios(6.0, 27.0), macCatalyst(13.1, 27.0));
/// Registering for remote notifications failed.
- (void)application:(UIApplication *)application didFailToRegisterForRemoteNotificationsWithError:(NSError *)error API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// The window the app's interface is in, if the delegate keeps it.
@property (nullable, nonatomic, strong) UIWindow *window API_AVAILABLE(ios(5.0), macCatalyst(13.1));
@optional
/// Whether the app takes up an activity handed over from another device.
- (BOOL)application:(UIApplication *)application continueUserActivity:(NSUserActivity *)userActivity restorationHandler:(void(^)(NSArray<id<UIUserActivityRestoring>> * __nullable restorableObjects))restorationHandler API_DEPRECATED("", ios(8.0, 26.0), macCatalyst(13.1, 26.0));
/// The oldest form of the URL-opening question.
- (BOOL)application:(UIApplication *)application handleOpenURL:(NSURL *)url API_DEPRECATED("", ios(2.0, 9.0), macCatalyst(13.1, 13.1));
/// The older form of the URL-opening question, naming the app the URL came
/// from.
- (BOOL)application:(UIApplication *)application openURL:(NSURL *)url sourceApplication:(nullable NSString *)sourceApplication annotation:(id)annotation API_DEPRECATED("", ios(4.2, 9.0), macCatalyst(13.1, 13.1));
/// Whether a kind of app extension, such as a custom keyboard, may be used;
/// never asked here.
- (BOOL)application:(UIApplication *)application shouldAllowExtensionPointIdentifier:(UIApplicationExtensionPointIdentifier)extensionPointIdentifier API_AVAILABLE(ios(8.0), macCatalyst(13.1));
/// Whether saved interface state is to be restored.
- (BOOL)application:(UIApplication *)application shouldRestoreApplicationState:(NSCoder *)coder API_DEPRECATED("", ios(6.0, 13.2), macCatalyst(13.1, 13.2));
/// Whether saved interface state is to be restored, with secure decoding;
/// never asked here.
- (BOOL)application:(UIApplication *)application shouldRestoreSecureApplicationState:(NSCoder *)coder API_AVAILABLE(ios(13.2), macCatalyst(13.2));
/// Whether interface state is to be saved.
- (BOOL)application:(UIApplication *)application shouldSaveApplicationState:(NSCoder *)coder API_DEPRECATED("", ios(6.0, 13.2), macCatalyst(13.1, 13.2));
/// Whether interface state is to be saved, with secure coding.
- (BOOL)application:(UIApplication *)application shouldSaveSecureApplicationState:(NSCoder *)coder API_AVAILABLE(ios(13.2), macCatalyst(13.2));
/// Whether the app will take up a handed-over activity whose data is still
/// coming.
- (BOOL)application:(UIApplication *)application willContinueUserActivityWithType:(NSString *)userActivityType API_DEPRECATED("", ios(8.0, 26.0), macCatalyst(13.1, 26.0));
/// Whether key commands are adapted to the keyboard layout.
- (BOOL)applicationShouldAutomaticallyLocalizeKeyCommands:(UIApplication *)application API_AVAILABLE(ios(15.0), macCatalyst(15.0));
/// An object that handles a Siri intent.
- (nullable id)application:(UIApplication *)application handlerForIntent:(INIntent *)intent API_AVAILABLE(ios(14.0), macCatalyst(14.0));
/// A controller to restore saved state into.
- (nullable UIViewController *) application:(UIApplication *)application viewControllerWithRestorationIdentifierPath:(NSArray<NSString *> *)identifierComponents coder:(NSCoder *)coder API_AVAILABLE(ios(6.0), macCatalyst(13.1));
/// The status bar changed size.
- (void)application:(UIApplication *)application didChangeStatusBarFrame:(CGRect)oldStatusBarFrame API_DEPRECATED("", ios(2.0, 13.0), macCatalyst(13.1, 13.1));
/// The status bar turned.
- (void)application:(UIApplication *)application didChangeStatusBarOrientation:(UIInterfaceOrientation)oldStatusBarOrientation API_DEPRECATED("", ios(2.0, 13.0), macCatalyst(13.1, 13.1));
/// Saved app state was read back.
- (void)application:(UIApplication *)application didDecodeRestorableStateWithCoder:(NSCoder *)coder API_AVAILABLE(ios(6.0), macCatalyst(13.1));
/// A handed-over activity could not be taken up.
- (void)application:(UIApplication *)application didFailToContinueUserActivityWithType:(NSString *)userActivityType error:(NSError *)error API_DEPRECATED("", ios(8.0, 26.0), macCatalyst(13.1, 26.0));
/// A local notification arrived (the old way).
- (void)application:(UIApplication *)application didReceiveLocalNotification:(UILocalNotification *)notification API_DEPRECATED("", ios(4.0, 10.0), macCatalyst(13.1, 13.1));
/// A push notification arrived, with time to fetch data for it.
- (void)application:(UIApplication *)application didReceiveRemoteNotification:(NSDictionary *)userInfo fetchCompletionHandler:(void (^)(UIBackgroundFetchResult result))completionHandler API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// A push notification arrived (the old way).
- (void)application:(UIApplication *)application didReceiveRemoteNotification:(NSDictionary *)userInfo API_DEPRECATED("", ios(3.0, 10.0), macCatalyst(13.1, 13.1));
/// Registering for push notifications succeeded.
- (void)application:(UIApplication *)application didRegisterForRemoteNotificationsWithDeviceToken:(NSData *)deviceToken API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// The user answered a notification permission request (the old way);
/// never sent here.
- (void)application:(UIApplication *)application didRegisterUserNotificationSettings:(UIUserNotificationSettings *)notificationSettings API_DEPRECATED("", ios(8.0, 10.0), macCatalyst(13.1, 13.1));
/// An activity being handed over was brought up to date.
- (void)application:(UIApplication *)application didUpdateUserActivity:(NSUserActivity *)userActivity API_DEPRECATED("", ios(8.0, 26.0), macCatalyst(13.1, 26.0));
/// The user chose an action of a local notification.
- (void)application:(UIApplication *)application handleActionWithIdentifier:(nullable NSString *)identifier forLocalNotification:(UILocalNotification *)notification completionHandler:(void (^)(void))completionHandler API_DEPRECATED("", ios(8.0, 10.0), macCatalyst(13.1, 13.1));
/// The user chose an action of a local notification, with typed text;
/// never sent here.
- (void)application:(UIApplication *)application handleActionWithIdentifier:(nullable NSString *)identifier forLocalNotification:(UILocalNotification *)notification withResponseInfo:(NSDictionary *)responseInfo completionHandler:(void (^)(void))completionHandler API_DEPRECATED("", ios(9.0, 10.0), macCatalyst(13.1, 13.1));
/// The user chose an action of a push notification.
- (void)application:(UIApplication *)application handleActionWithIdentifier:(nullable NSString *)identifier forRemoteNotification:(NSDictionary *)userInfo completionHandler:(void (^)(void))completionHandler API_DEPRECATED("", ios(8.0, 10.0), macCatalyst(13.1, 13.1));
/// The user chose an action of a push notification, with typed text;
/// never sent here.
- (void)application:(UIApplication *)application handleActionWithIdentifier:(nullable NSString *)identifier forRemoteNotification:(NSDictionary *)userInfo withResponseInfo:(NSDictionary *)responseInfo completionHandler:(void (^)(void))completionHandler API_DEPRECATED("", ios(9.0, 10.0), macCatalyst(13.1, 13.1));
/// A background download or upload session has news.
- (void)application:(UIApplication *)application handleEventsForBackgroundURLSession:(NSString *)identifier completionHandler:(void (^)(void))completionHandler API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// A Siri intent is to be carried out.
- (void)application:(UIApplication *)application handleIntent:(INIntent *)intent completionHandler:(void (^)(INIntentResponse *intentResponse))completionHandler API_DEPRECATED("", ios(11.0, 14.0), macCatalyst(13.1, 14.0));
/// A request came from a watch app.
- (void)application:(UIApplication *)application handleWatchKitExtensionRequest:(nullable NSDictionary *)userInfo reply:(void(^)(NSDictionary * __nullable replyInfo))reply API_AVAILABLE(ios(8.2), macCatalyst(13.1));
/// The user chose a Home Screen quick action.
- (void)application:(UIApplication *)application performActionForShortcutItem:(UIApplicationShortcutItem *)shortcutItem completionHandler:(void(^)(BOOL succeeded))completionHandler API_DEPRECATED("", ios(9.0, 26.0), macCatalyst(13.1, 26.0));
/// The app may fetch new data in the background.
- (void)application:(UIApplication *)application performFetchWithCompletionHandler:(void (^)(UIBackgroundFetchResult result))completionHandler API_DEPRECATED("", ios(7.0, 13.0), macCatalyst(13.1, 13.1));
/// The user accepted a shared iCloud record.
- (void)application:(UIApplication *)application userDidAcceptCloudKitShareWithMetadata:(CKShareMetadata *)cloudKitShareMetadata API_DEPRECATED("", ios(10.0, 26.0), macCatalyst(13.1, 26.0));
/// The status bar is about to change size.
- (void)application:(UIApplication *)application willChangeStatusBarFrame:(CGRect)newStatusBarFrame API_DEPRECATED("", ios(2.0, 13.0), macCatalyst(13.1, 13.1));
/// The status bar is about to turn.
- (void)application:(UIApplication *)application willChangeStatusBarOrientation:(UIInterfaceOrientation)newStatusBarOrientation duration:(NSTimeInterval)duration API_DEPRECATED("", ios(2.0, 13.0), macCatalyst(13.1, 13.1));
/// App state is about to be saved.
- (void)application:(UIApplication *)application willEncodeRestorableStateWithCoder:(NSCoder *)coder API_AVAILABLE(ios(6.0), macCatalyst(13.1));
/// Protected files can be read again.
- (void)applicationProtectedDataDidBecomeAvailable:(UIApplication *)application API_AVAILABLE(ios(4.0), macCatalyst(13.1));
/// Protected files are about to be locked.
- (void)applicationProtectedDataWillBecomeUnavailable:(UIApplication *)application API_AVAILABLE(ios(4.0), macCatalyst(13.1));
/// The app should ask for Health access.
- (void)applicationShouldRequestHealthAuthorization:(UIApplication *)application API_AVAILABLE(ios(9.0), macCatalyst(13.1));
/// The time changed a lot, at midnight or with the time zone, say;
/// never sent here.
- (void)applicationSignificantTimeChange:(UIApplication *)application;
@end

/// The one object that stands for the running app: it holds the delegate and
/// the app's state, sends events to windows, and sends actions along the
/// responder chain. Nothing here drives an event loop; a platform layer
/// installs an event pump and the lifecycle calls below.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(2.0), macCatalyst(13.1))
@interface UIApplication : UIResponder

/// Not available: use the shared application.
- (instancetype)init NS_UNAVAILABLE;

/// The app's application object, made when first asked for.
@property (class, nonatomic, readonly) UIApplication *sharedApplication NS_SWIFT_NAME(shared) API_AVAILABLE(ios(2.0), macCatalyst(13.1));

/// The object told about the app's life; not retained.
@property (nullable, nonatomic, assign) id<UIApplicationDelegate> delegate API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Whether the app is active, inactive or in the background.
@property (nonatomic, readonly) UIApplicationState applicationState API_AVAILABLE(ios(4.0), macCatalyst(13.1));
/// Whether the screen may dim and lock while the app runs.
@property (nonatomic, getter=isIdleTimerDisabled) BOOL idleTimerDisabled API_AVAILABLE(ios(2.0), macCatalyst(13.1));

/// The window that takes keyboard input, and every window of the app,
/// lowest level first.
@property (nullable, nonatomic, readonly) UIWindow *keyWindow API_DEPRECATED("", ios(2.0, 13.0), macCatalyst(13.1, 13.1));
/// The app's windows, lowest level first.
@property (nonatomic, readonly) NSArray<__kindof UIWindow *> *windows API_DEPRECATED("", ios(2.0, 15.0), macCatalyst(13.1, 15.0));

/// Nesting count of `beginIgnoringInteractionEvents`: while above zero, touches are not delivered.
- (void)beginIgnoringInteractionEvents API_DEPRECATED("", ios(2.0, 13.0), macCatalyst(13.1, 13.1));
/// Lowers the ignoring count by one.
- (void)endIgnoringInteractionEvents API_DEPRECATED("", ios(2.0, 13.0), macCatalyst(13.1, 13.1));
/// Whether touches are being ignored.
@property (nonatomic, readonly, getter=isIgnoringInteractionEvents) BOOL ignoringInteractionEvents API_DEPRECATED("", ios(2.0, 13.0), macCatalyst(13.1, 13.1));

/// Opens a URL the old way; the answer is whether it could be.
- (BOOL)openURL:(NSURL *)url API_DEPRECATED("", ios(2.0, 10.0), macCatalyst(13.1, 13.1));

/// A flag kept for the app; no indicator is drawn.
@property (nonatomic, getter=isNetworkActivityIndicatorVisible) BOOL networkActivityIndicatorVisible API_DEPRECATED("", ios(2.0, 13.0), macCatalyst(13.1, 13.1));

/// How long the status bar takes to turn.
@property (nonatomic, readonly) NSTimeInterval statusBarOrientationAnimationDuration API_DEPRECATED("", ios(2.0, 13.0), macCatalyst(13.1, 13.1));
/// The status bar's frame, across the top of the screen.
@property (nonatomic, readonly) CGRect statusBarFrame API_DEPRECATED("", ios(2.0, 13.0), macCatalyst(13.1, 13.1));
/// Sets the status bar style.
- (void)setStatusBarStyle:(UIStatusBarStyle)statusBarStyle animated:(BOOL)animated API_DEPRECATED("", ios(2.0, 9.0), macCatalyst(13.1, 13.1));
/// Hides or shows the status bar.
- (void)setStatusBarHidden:(BOOL)hidden withAnimation:(UIStatusBarAnimation)animation API_DEPRECATED("", ios(3.2, 9.0), macCatalyst(13.1, 13.1));
/// Sets the status bar's orientation.
- (void)setStatusBarOrientation:(UIInterfaceOrientation)interfaceOrientation animated:(BOOL)animated API_DEPRECATED("", ios(2.0, 9.0), macCatalyst(13.1, 13.1));

/// The orientations a window may take: the delegate's answer, else those the
/// `Info.plist` lists, else all but upside down.
- (UIInterfaceOrientationMask)supportedInterfaceOrientationsForWindow:(nullable UIWindow *)window API_DEPRECATED("", ios(6.0, 27.0), macCatalyst(13.1, 27.0));

/// The number on the app's icon, kept as a value.
@property (nonatomic) NSInteger applicationIconBadgeNumber API_DEPRECATED("", ios(2.0, 17.0), macCatalyst(13.1, 17.0));
/// Whether shaking undoes; kept as a value, YES to start.
@property (nonatomic) BOOL applicationSupportsShakeToEdit API_AVAILABLE(ios(3.0), macCatalyst(13.1));

/// Background tasks: each begun task has an identifier until it ends. The
/// app is not suspended here, so the time left is unlimited and a task's
/// expiration work runs only if the platform layer expires the tasks.
@property (nonatomic, readonly) NSTimeInterval backgroundTimeRemaining API_AVAILABLE(ios(4.0), macCatalyst(13.1));
/// Starts a background task; the handler runs if it expires.
- (UIBackgroundTaskIdentifier)beginBackgroundTaskWithExpirationHandler:(void (^ __nullable NS_SWIFT_UI_ACTOR)(void))handler API_AVAILABLE(ios(4.0), macCatalyst(13.1)) NS_REQUIRES_SUPER NS_SWIFT_NONISOLATED;
/// Starts a named background task; the handler runs if it expires.
- (UIBackgroundTaskIdentifier)beginBackgroundTaskWithName:(nullable NSString *)taskName expirationHandler:(void (^ __nullable NS_SWIFT_UI_ACTOR)(void))handler API_AVAILABLE(ios(7.0), macCatalyst(13.1)) NS_REQUIRES_SUPER NS_SWIFT_NONISOLATED;
/// Ends a background task.
- (void)endBackgroundTask:(UIBackgroundTaskIdentifier)identifier API_AVAILABLE(ios(4.0), macCatalyst(13.1));
/// Kept for the app; no background fetch happens.
- (void)setMinimumBackgroundFetchInterval:(NSTimeInterval)minimumBackgroundFetchInterval API_DEPRECATED("", ios(7.0, 13.0), macCatalyst(13.1, 13.1));
/// Background refresh is not offered here: denied.
@property (nonatomic, readonly) UIBackgroundRefreshStatus backgroundRefreshStatus API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// Whether protected files can be read; always here.
@property (nonatomic, readonly, getter=isProtectedDataAvailable) BOOL protectedDataAvailable API_AVAILABLE(ios(4.0), macCatalyst(13.1));
/// The layout direction of the app's language.
@property (nonatomic, readonly) UIUserInterfaceLayoutDirection userInterfaceLayoutDirection API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// The text size the user prefers: large.
@property (nonatomic, readonly) UIContentSizeCategory preferredContentSizeCategory API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// Whether the system asks apps to use less; never here.
@property (nonatomic, readonly) BOOL systemPrefersReducedResourceUsage API_AVAILABLE(ios(27.0), macCatalyst(27.0));

/// The scenes connected to the app, the sessions open, and whether the
/// `Info.plist` lets the app have more than one scene.
@property (nonatomic, readonly) NSSet<UIScene *> *connectedScenes API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The sessions of the app's scenes.
@property (nonatomic, readonly) NSSet<UISceneSession *> *openSessions API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// Whether the Info.plist allows more than one scene.
@property (nonatomic, readonly) BOOL supportsMultipleScenes API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// Asks for a new scene, or to bring a session's scene forward. A new scene
/// is connected only if the app supports more than one; otherwise the
/// handler hears that it is not supported.
- (void)activateSceneSessionForRequest:(UISceneSessionActivationRequest *)request errorHandler:(nullable void (^)(NSError *error))errorHandler API_AVAILABLE(ios(17.0), macCatalyst(17.0));
/// Asks for a scene to be shown or made.
- (void)requestSceneSessionActivation:(nullable UISceneSession *)sceneSession userActivity:(nullable NSUserActivity *)userActivity options:(nullable UISceneActivationRequestOptions *)options errorHandler:(nullable void (^)(NSError *error))errorHandler API_DEPRECATED("", ios(13.0, 100000.0), macCatalyst(13.1, 100000.0));
/// Disconnects a session's scene and closes the session.
- (void)requestSceneSessionDestruction:(UISceneSession *)sceneSession options:(nullable UISceneDestructionRequestOptions *)options errorHandler:(nullable void (^)(NSError *error))errorHandler API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// Asks for a session's snapshot to be redrawn; nothing to redraw here.
- (void)requestSceneSessionRefresh:(UISceneSession *)sceneSession API_AVAILABLE(ios(13.0), macCatalyst(13.1));

/// Remote notifications: there is no push service, so registering fails and
/// the delegate hears so.
- (void)registerForRemoteNotifications API_AVAILABLE(ios(8.0), macCatalyst(13.1));
/// Stops push notifications; none arrive here.
- (void)unregisterForRemoteNotifications API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// Whether the app is registered for push notifications; it never is here.
@property (nonatomic, readonly, getter=isRegisteredForRemoteNotifications) BOOL registeredForRemoteNotifications API_AVAILABLE(ios(8.0), macCatalyst(13.1));
/// The old registration for push notifications; nothing arrives.
- (void)registerForRemoteNotificationTypes:(UIRemoteNotificationType)types API_DEPRECATED("", ios(3.0, 8.0), macCatalyst(13.1, 13.1));
/// The push notification types registered the old way; none.
- (UIRemoteNotificationType)enabledRemoteNotificationTypes API_DEPRECATED("", ios(3.0, 8.0), macCatalyst(13.1, 13.1));

/// Local notifications of the old interface: kept in a list, never shown.
- (void)presentLocalNotificationNow:(UILocalNotification *)notification API_DEPRECATED("", ios(4.0, 10.0), macCatalyst(13.1, 13.1));
/// Schedules a local notification the old way; none is delivered.
- (void)scheduleLocalNotification:(UILocalNotification *)notification API_DEPRECATED("", ios(4.0, 10.0), macCatalyst(13.1, 13.1));
/// Cancels a local notification scheduled the old way.
- (void)cancelLocalNotification:(UILocalNotification *)notification API_DEPRECATED("", ios(4.0, 10.0), macCatalyst(13.1, 13.1));
/// Cancels every local notification scheduled the old way.
- (void)cancelAllLocalNotifications API_DEPRECATED("", ios(4.0, 10.0), macCatalyst(13.1, 13.1));
/// The local notifications scheduled the old way.
@property (nullable, nonatomic, copy) NSArray<UILocalNotification *> *scheduledLocalNotifications API_DEPRECATED("", ios(4.0, 10.0), macCatalyst(13.1, 13.1));
/// Asks for notification permission the old way.
- (void)registerUserNotificationSettings:(UIUserNotificationSettings *)notificationSettings API_DEPRECATED("", ios(8.0, 10.0), macCatalyst(13.1, 13.1));
/// The notification settings asked for the old way.
@property (nonatomic, readonly, nullable) UIUserNotificationSettings *currentUserNotificationSettings API_DEPRECATED("", ios(8.0, 10.0), macCatalyst(13.1, 13.1));

/// Remote control events never come here.
- (void)beginReceivingRemoteControlEvents API_AVAILABLE(ios(4.0), macCatalyst(13.1));
/// Stops receiving remote control events.
- (void)endReceivingRemoteControlEvents API_AVAILABLE(ios(4.0), macCatalyst(13.1));
/// Newsstand icons are gone; nothing happens.
- (void)setNewsstandIconImage:(nullable UIImage *)image API_DEPRECATED("", ios(5.0, 9.0), macCatalyst(13.1, 13.1));

/// Home screen quick actions, kept for the app to read back.
@property (nullable, nonatomic, copy) NSArray<UIApplicationShortcutItem *> *shortcutItems API_AVAILABLE(ios(9.0), macCatalyst(13.1));
/// Alternate icons are not offered here: the handler hears an error.
@property (readonly, nonatomic) BOOL supportsAlternateIcons API_AVAILABLE(ios(10.3), macCatalyst(13.1));
/// Asks for another app icon; the handler gets an error, as icons cannot change here.
- (void)setAlternateIconName:(nullable NSString *)alternateIconName completionHandler:(nullable void (^)(NSError *_Nullable error))completionHandler API_AVAILABLE(ios(10.3), macCatalyst(13.1));
/// The alternate icon in use; nil.
@property (nullable, readonly, nonatomic) NSString *alternateIconName API_AVAILABLE(ios(10.3), macCatalyst(13.1));

/// State restoration steps; nothing is restored here.
- (void)extendStateRestoration API_AVAILABLE(ios(6.0), macCatalyst(13.1));
/// Says state restoration finished; nothing happens here.
- (void)completeStateRestoration API_AVAILABLE(ios(6.0), macCatalyst(13.1));
/// Asks for no launch snapshot; nothing happens here.
- (void)ignoreSnapshotOnNextApplicationLaunch API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// Registers an object for state restoration; nothing is restored here.
+ (void)registerObjectForStateRestoration:(id<UIStateRestoring>)object restorationIdentifier:(NSString *)restorationIdentifier API_AVAILABLE(ios(7.0), macCatalyst(13.1));

/// Keep-alive handlers of the old VoIP interface: refused.
- (BOOL)setKeepAliveTimeout:(NSTimeInterval)timeout handler:(void (^__nullable)(void))keepAliveHandler API_DEPRECATED("", ios(4.0, 9.0), macCatalyst(13.1, 13.1));
/// Removes the keep-alive handler.
- (void)clearKeepAliveTimeout API_DEPRECATED("", ios(4.0, 9.0), macCatalyst(13.1, 13.1));

/// Hands an event to the window it belongs to: a touch goes to the window it
/// began in, or to the front window that contains it.
- (void)sendEvent:(UIEvent *)event NS_SWIFT_NAME(sendEvent(_:)) API_AVAILABLE(ios(2.0), macCatalyst(13.1));

/// Sends an action message. With a target it goes there; without one, it
/// goes to the first object that can take it, from the first responder (or
/// the sender, if it is a responder) up the chain. The answer is whether
/// something took it.
- (BOOL)sendAction:(SEL)action to:(nullable id)target from:(nullable id)sender forEvent:(nullable UIEvent *)event API_AVAILABLE(ios(2.0), macCatalyst(13.1));

/// Whether the app can open the URL: only schemes registered with `_compatRegisterScheme:`.
- (BOOL)canOpenURL:(NSURL *)url NS_SWIFT_NAME(canOpenURL(_:)) API_DEPRECATED("", ios(3.0, 27.0), macCatalyst(13.1, 27.0));
/// Records the URL as opened, if its scheme can be, and tells the handler.
- (void)openURL:(NSURL *)url options:(NSDictionary<UIApplicationOpenExternalURLOptionsKey, id> *)options completionHandler:(void (^ __nullable NS_SWIFT_UI_ACTOR)(BOOL success))completion NS_SWIFT_NAME(open(_:options:completionHandler:)) API_AVAILABLE(ios(10.0), macCatalyst(13.1));

// MARK: Code that runs the app, and the tests

/// Makes a URL scheme one that can be opened.
- (void)_compatRegisterScheme:(NSString *)scheme;
/// The URLs `openURL:...` was asked for, in order.
@property (nonatomic, readonly) NSArray<NSURL *> *_compatOpenedURLs;
/// Hands the delegate a URL that came in from outside.
- (BOOL)_compatReceiveURL:(NSURL *)url options:(nullable NSDictionary<UIApplicationOpenURLOptionsKey, id> *)options;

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
/// Launches as `UIApplicationMain` does, short of running the main run
/// loop: reads the `Info.plist` of `bundle` (the main bundle when nil),
/// makes the delegate of the class named, tells it of the launch, and
/// connects the first scene when the app has a scene manifest or its
/// delegate configures scenes; without one, the app itself becomes active.
- (void)_compatLaunchWithDelegateClassName:(nullable NSString *)delegateClassName info:(nullable NSDictionary<NSString *, id> *)info;
/// The shared application, made first of the class named when it is a
/// subclass of UIApplication and none was made yet.
+ (UIApplication *)_compatApplicationOfClassNamed:(nullable NSString *)className;
/// Ends every background task, running its expiration work.
- (void)_compatExpireBackgroundTasks;

/// The hook a platform layer installs to bring in events; it hands whatever
/// happened to `sendEvent:`.
@property (nullable, nonatomic, copy) void (^_compatEventPump)(UIApplication *application);
/// Calls the event pump once, if one is installed.
- (void)_compatPumpEvents;
/// Tells gesture recognizers that time has reached a moment (in the
/// timestamps' seconds), so holds and waits can end without a touch event.
- (void)_compatAdvanceTimeTo:(NSTimeInterval)time;

@end

/// Members the SDK deprecates in the version of Mac Catalyst that brought
/// them in, implemented in Objective-C.
@interface UIApplication (UIApplicationEarliestMembers)
/// Hides or shows the status bar.
- (void)setStatusBarHidden:(BOOL)hidden animated:(BOOL)animated API_DEPRECATED("", ios(2.0, 3.2), macCatalyst(13.1, 13.1));
/// Proximity sensing of the oldest interface; there is no sensor.
@property (nonatomic, getter=isProximitySensingEnabled) BOOL proximitySensingEnabled API_DEPRECATED("", ios(2.0, 3.0), macCatalyst(13.1, 13.1));
@end

/// The status bar, as values: its style, whether it is hidden and the
/// interface's orientation. They are read-only here, as the runtime reports
/// them, and set through the category below; the accessors are written in
/// Objective-C (UnretainedReferences.m).
@interface UIApplication (UIApplicationStatusBarValues)
/// The status bar style.
@property (nonatomic, readonly) UIStatusBarStyle statusBarStyle API_DEPRECATED("", ios(2.0, 13.0), macCatalyst(13.1, 13.1));
/// Whether the status bar is hidden.
@property (nonatomic, readonly, getter=isStatusBarHidden) BOOL statusBarHidden API_DEPRECATED("", ios(2.0, 13.0), macCatalyst(13.1, 13.1));
/// The orientation the status bar is drawn in.
@property (nonatomic, readonly) UIInterfaceOrientation statusBarOrientation API_DEPRECATED("", ios(2.0, 13.0), macCatalyst(13.1, 13.1));
@end

/// The status bar values, settable as they were before the window scene's
/// status bar manager took them over. The category above reads them.
@interface UIApplication (UIApplicationStatusBarSetters)
/// The orientation the status bar is drawn in.
@property (readwrite, nonatomic) UIInterfaceOrientation statusBarOrientation API_DEPRECATED("", ios(2.0, 9.0), macCatalyst(13.1, 13.1));
/// The status bar style.
@property (readwrite, nonatomic) UIStatusBarStyle statusBarStyle API_DEPRECATED("", ios(2.0, 9.0), macCatalyst(13.1, 13.1));
/// Whether the status bar is hidden.
@property (readwrite, nonatomic, getter=isStatusBarHidden) BOOL statusBarHidden API_DEPRECATED("", ios(2.0, 9.0), macCatalyst(13.1, 13.1));
@end

/// Makes the application object (of the principal class, or of the class
/// the `Info.plist` names) and its delegate (of the class named), launches
/// the app, and runs the main run loop. It does not return.
extern int UIApplicationMain(int argc, char *_Nullable argv[_Nonnull], NSString *_Nullable principalClassName, NSString *_Nullable delegateClassName);

/// Posted as the app's life moves on; the object is the application.
extern NSNotificationName const UIApplicationDidFinishLaunchingNotification NS_SWIFT_NAME(UIApplication.didFinishLaunchingNotification);
extern NSNotificationName const UIApplicationDidBecomeActiveNotification NS_SWIFT_NAME(UIApplication.didBecomeActiveNotification);
extern NSNotificationName const UIApplicationWillResignActiveNotification NS_SWIFT_NAME(UIApplication.willResignActiveNotification);
extern NSNotificationName const UIApplicationDidEnterBackgroundNotification NS_SWIFT_NAME(UIApplication.didEnterBackgroundNotification) API_AVAILABLE(ios(4.0), macCatalyst(13.1));
extern NSNotificationName const UIApplicationWillEnterForegroundNotification NS_SWIFT_NAME(UIApplication.willEnterForegroundNotification) API_AVAILABLE(ios(4.0), macCatalyst(13.1));
extern NSNotificationName const UIApplicationWillTerminateNotification NS_SWIFT_NAME(UIApplication.willTerminateNotification);
extern NSNotificationName const UIApplicationDidReceiveMemoryWarningNotification NS_SWIFT_NAME(UIApplication.didReceiveMemoryWarningNotification);

NS_ASSUME_NONNULL_END
