#pragma once
#import <Foundation/Foundation.h>
#import <UIKit/UIResponder.h>
#import <UIKit/UISceneDefinitions.h>
#import <UIKit/UITraitCollection.h>
#import <UIKit/UIOrientation.h>
#import <UIKit/UIWindow.h>

NS_ASSUME_NONNULL_BEGIN

@class UIScene, UIWindowScene, UISceneSession, UIOpenURLContext, UIStoryboard, UIScreen, UIApplicationShortcutItem, UNNotificationResponse;
@class UIEventAttribution, UISceneActivationConditions, UISceneDestructionCondition;
@class UISceneSizeRestrictions, UISceneWindowingBehaviors, UIWindowSceneGeometry, UIWindowSceneGeometryPreferences;
@class UIStatusBarManager, UIScreenshotService, UITitlebar, UISceneClosureConfirmation, UIFocusSystem, CADisplayLink;
@class UITraitCollection, CKShareMetadata, UISceneWindowingControlStyle;
@protocol UISceneDelegate, UICoordinateSpace, UIActivityItemsConfigurationProviding;

/// The names of a scene's classes, and the storyboard of its first window,
/// for scenes of one role.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(13.0), macCatalyst(13.1))
@interface UISceneConfiguration : NSObject <NSCopying, NSSecureCoding>

/// A configuration of a name for a role.
+ (instancetype)configurationWithName:(nullable NSString *)name sessionRole:(UISceneSessionRole)sessionRole NS_SWIFT_NAME(configuration(name:sessionRole:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
- (instancetype)initWithName:(nullable NSString *)name sessionRole:(UISceneSessionRole)sessionRole NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// A configuration with no name, for the application role.
- (instancetype)init API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// A configuration of a name, for the application role.
- (instancetype)initWithName:(nullable NSString *)name API_AVAILABLE(ios(27.0), macCatalyst(27.0));

/// The configuration's name, as the `Info.plist` lists it.
@property (nonatomic, nullable, readonly) NSString *name API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The role of the sessions it is for.
@property (nonatomic, readonly) UISceneSessionRole role API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The class a scene is made from; a window scene when nil.
@property (nonatomic, nullable) Class sceneClass API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The class of the scene's delegate.
@property (nonatomic, nullable) Class delegateClass API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The storyboard whose first controller the scene's window shows.
@property (nonatomic, nullable, strong) UIStoryboard *storyboard API_AVAILABLE(ios(13.0), macCatalyst(13.1));

@end

/// What stays of a scene while it comes and goes: its role, configuration
/// and identity.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(13.0), macCatalyst(13.1))
@interface UISceneSession : NSObject <NSSecureCoding>

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

/// The scene connected to the session, if any.
@property (nonatomic, readonly, nullable) UIScene *scene API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The session's role.
@property (nonatomic, readonly) UISceneSessionRole role API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The configuration its scene was made from.
@property (nonatomic, readonly, copy) UISceneConfiguration *configuration API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// An identifier that stays the same for the life of the session.
@property (nonatomic, readonly) NSString *persistentIdentifier API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The activity that restores the scene's state.
@property (nonatomic, nullable, strong) NSUserActivity *stateRestorationActivity API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// Values the app keeps with the session.
@property (nonatomic, nullable, copy) NSDictionary<NSString *, id> *userInfo API_AVAILABLE(ios(13.0), macCatalyst(13.1));

@end

/// Why a scene connected: the URLs, activities and actions it was opened
/// for. A scene connected at launch has none.
NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(UIScene.ConnectionOptions)
API_AVAILABLE(ios(13.0), macCatalyst(13.1))
@interface UISceneConnectionOptions : NSObject

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

/// The URLs to open.
@property (nonatomic, readonly, copy) NSSet<UIOpenURLContext *> *URLContexts API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The identifier of the app that asked.
@property (nullable, nonatomic, readonly) NSString *sourceApplication API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The type of a handed-off activity.
@property (nullable, nonatomic, readonly) NSString *handoffUserActivityType API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The activities to continue.
@property (nonatomic, readonly, copy) NSSet<NSUserActivity *> *userActivities API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The notification the user answered.
@property (nullable, nonatomic, readonly) UNNotificationResponse *notificationResponse API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The quick action picked.
@property (nullable, nonatomic, readonly) UIApplicationShortcutItem *shortcutItem API_AVAILABLE(ios(13.0), macCatalyst(13.1));

/// Options with these URLs and activities, from the platform layer.
+ (instancetype)_compatOptionsWithURLs:(NSArray<NSURL *> *)urls userActivities:(NSArray<NSUserActivity *> *)activities sourceApplication:(nullable NSString *)sourceApplication;

@end

/// How a URL came to a scene.
NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(UIScene.OpenURLOptions)
API_AVAILABLE(ios(13.0), macCatalyst(13.1))
@interface UISceneOpenURLOptions : NSObject

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

/// The identifier of the app that sent it.
@property (nullable, nonatomic, readonly) NSString *sourceApplication API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// What the sender attached.
@property (nullable, nonatomic, readonly) id annotation API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// Whether the document is to be opened where it is.
@property (nonatomic, readonly) BOOL openInPlace API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The tap that led to it.
@property (nullable, nonatomic, readonly) UIEventAttribution *eventAttribution API_AVAILABLE(ios(14.5), macCatalyst(14.5));

@end

/// A URL a scene is asked to open, and how it came.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(13.0), macCatalyst(13.1))
@interface UIOpenURLContext : NSObject

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

/// The URL.
@property (nonatomic, readonly, copy) NSURL *URL API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// How it came.
@property (nonatomic, readonly, strong) UISceneOpenURLOptions *options API_AVAILABLE(ios(13.0), macCatalyst(13.1));

@end

/// How a scene asks the system to open a URL.
NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(UIScene.OpenExternalURLOptions)
API_AVAILABLE(ios(13.0), macCatalyst(13.1))
@interface UISceneOpenExternalURLOptions : NSObject
/// Whether only an app's universal link may open it.
@property (nonatomic, readwrite) BOOL universalLinksOnly API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The tap that led to it.
@property (nullable, nonatomic, copy) UIEventAttribution *eventAttribution API_AVAILABLE(ios(14.5), macCatalyst(14.5));
@end

/// Options for asking for a scene.
NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(UIScene.ActivationRequestOptions)
API_AVAILABLE(ios(13.0), macCatalyst(13.1))
@interface UISceneActivationRequestOptions : NSObject
/// The scene that asks.
@property (nullable, nonatomic, readwrite, strong) UIScene *requestingScene API_AVAILABLE(ios(13.0), macCatalyst(13.1));
@end

/// Options for closing a scene.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(13.0), macCatalyst(13.1))
@interface UISceneDestructionRequestOptions : NSObject
@end

/// The rules a scene sets for which content it can take.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(13.0), macCatalyst(13.1))
@interface UISceneActivationConditions : NSObject <NSSecureCoding>
- (instancetype)init NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// Conditions read from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)aDecoder NS_DESIGNATED_INITIALIZER;
/// Content identifiers the scene can show; all, unless set.
@property (nonatomic, copy) NSPredicate *canActivateForTargetContentIdentifierPredicate API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// Content identifiers the scene prefers; none, unless set.
@property (nonatomic, copy) NSPredicate *prefersToActivateForTargetContentIdentifierPredicate API_AVAILABLE(ios(13.0), macCatalyst(13.1));
@end

/// One instance of the app's interface. Its delegate hears it connect,
/// come to the foreground, become active, and go back.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(13.0), macCatalyst(13.1))
@interface UIScene : UIResponder

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
/// A scene for a session.
- (instancetype)initWithSession:(UISceneSession *)session connectionOptions:(UISceneConnectionOptions *)connectionOptions NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(13.0), macCatalyst(13.1));

/// The scene's session.
@property (nonatomic, readonly) UISceneSession *session API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The object told about the scene's life; retained.
@property (nullable, nonatomic, strong) id<UISceneDelegate> delegate API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// Where the scene is in its life.
@property (nonatomic, readonly) UISceneActivationState activationState API_AVAILABLE(ios(13.0), macCatalyst(13.1));

/// Asks the application to open a URL; the handler hears whether it could.
- (void)openURL:(NSURL *)url options:(nullable UISceneOpenExternalURLOptions *)options completionHandler:(void (^__nullable)(BOOL success))completion API_AVAILABLE(ios(13.0), macCatalyst(13.1));

/// The scene's title, shown where the system names it; empty unless set.
@property (null_resettable, nonatomic, copy) NSString *title API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// A line shown under the title; empty unless set.
@property (nonatomic, copy) NSString *subtitle API_AVAILABLE(ios(15.0), macCatalyst(15.0));
/// The rules for which content the scene can take.
@property (nonatomic, strong) UISceneActivationConditions *activationConditions API_AVAILABLE(ios(13.0), macCatalyst(13.1));

@end

/// What a scene's delegate hears. Every method is optional.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(13.0), macCatalyst(13.1))
@protocol UISceneDelegate <NSObject>
@optional
/// The scene is about to connect to its session.
- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session options:(UISceneConnectionOptions *)connectionOptions API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The scene was let go.
- (void)sceneDidDisconnect:(UIScene *)scene API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The scene became active.
- (void)sceneDidBecomeActive:(UIScene *)scene API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The scene is about to stop being active.
- (void)sceneWillResignActive:(UIScene *)scene API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The scene is coming into sight.
- (void)sceneWillEnterForeground:(UIScene *)scene API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The scene went out of sight.
- (void)sceneDidEnterBackground:(UIScene *)scene API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The scene is asked to open URLs.
- (void)scene:(UIScene *)scene openURLContexts:(NSSet<UIOpenURLContext *> *)URLContexts API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The activity that restores the scene's state, saved with its session.
- (nullable NSUserActivity *)stateRestorationActivityForScene:(UIScene *)scene API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The scene's state is to be restored from an activity.
- (void)scene:(UIScene *)scene restoreInteractionStateWithUserActivity:(NSUserActivity *)stateRestorationActivity API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// Continuing a handed-off activity.
- (void)scene:(UIScene *)scene willContinueUserActivityWithType:(NSString *)userActivityType API_AVAILABLE(ios(13.0), macCatalyst(13.1));
- (void)scene:(UIScene *)scene continueUserActivity:(NSUserActivity *)userActivity API_AVAILABLE(ios(13.0), macCatalyst(13.1));
- (void)scene:(UIScene *)scene didFailToContinueUserActivityWithType:(NSString *)userActivityType error:(NSError *)error API_AVAILABLE(ios(13.0), macCatalyst(13.1));
- (void)scene:(UIScene *)scene didUpdateUserActivity:(NSUserActivity *)userActivity API_AVAILABLE(ios(13.0), macCatalyst(13.1));
@end

/// A scene that shows windows on a screen.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(13.0), macCatalyst(13.1))
@interface UIWindowScene : UIScene <UITraitEnvironment>

/// The screen the scene is on.
@property (nonatomic, readonly) UIScreen *screen API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The way up the interface is.
@property (nonatomic, readonly) UIInterfaceOrientation interfaceOrientation API_DEPRECATED("", ios(13.0, 26.0), macCatalyst(13.1, 26.0));
/// The scene's traits: the screen's.
@property (nonatomic, readonly) UITraitCollection *traitCollection API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The scene's windows, in the order they were given to it.
@property (nonatomic, readonly) NSArray<UIWindow *> *windows API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The scene's window that takes keyboard input, if any.
@property (nonatomic, readonly, strong, nullable) UIWindow *keyWindow API_AVAILABLE(ios(15.0), macCatalyst(15.0));
/// Whether the scene fills the screen.
@property (nonatomic, readonly, getter=isFullScreen) BOOL fullScreen API_AVAILABLE(ios(13.0), macCatalyst(16.0));
/// The limits on the scene's size; none here.
@property (nonatomic, readonly, nullable) UISceneSizeRestrictions *sizeRestrictions API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// Asks for another size or orientation; the handler hears that it cannot be done.
- (void)requestGeometryUpdateWithPreferences:(UIWindowSceneGeometryPreferences *)geometryPreferences errorHandler:(nullable void (^)(NSError *error))errorHandler API_AVAILABLE(ios(16.0), macCatalyst(16.0));

@end

/// What a window scene's delegate also hears, and the window it keeps.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(13.0), macCatalyst(13.1))
@protocol UIWindowSceneDelegate <UISceneDelegate>
@optional
/// The scene's main window.
@property (nullable, nonatomic, strong) UIWindow *window API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// A quick action was picked.
- (void)windowScene:(UIWindowScene *)windowScene performActionForShortcutItem:(UIApplicationShortcutItem *)shortcutItem completionHandler:(void (^)(BOOL succeeded))completionHandler API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The scene's space, orientation or traits changed from these.
- (void)windowScene:(UIWindowScene *)windowScene didUpdateCoordinateSpace:(id<UICoordinateSpace>)previousCoordinateSpace interfaceOrientation:(UIInterfaceOrientation)previousInterfaceOrientation traitCollection:(UITraitCollection *)previousTraitCollection API_DEPRECATED("", ios(13.0, 26.0)) API_UNAVAILABLE(tvos);
/// The scene's geometry changed from this one.
- (void)windowScene:(UIWindowScene *)windowScene didUpdateEffectiveGeometry:(UIWindowSceneGeometry *)previousEffectiveGeometry API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// The orientations the scene's interface may take; the application's when not answered.
- (UIInterfaceOrientationMask)supportedInterfaceOrientationsForWindowScene:(UIWindowScene *)windowScene API_AVAILABLE(ios(27.0), visionos(27.0)) API_UNAVAILABLE(tvos, watchos);
/// The user accepted a CloudKit share.
- (void)windowScene:(UIWindowScene *)windowScene userDidAcceptCloudKitShareWithMetadata:(CKShareMetadata *)cloudKitShareMetadata;
/// The window controls the scene would like.
- (UISceneWindowingControlStyle *)preferredWindowingControlStyleForScene:(UIWindowScene *)windowScene API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
@end

/// The scene a window is in.
@interface UIWindow (UIWindowSceneAdditions)
/// A window in a scene, the size of the scene's screen.
- (instancetype)initWithWindowScene:(UIWindowScene *)windowScene API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The scene the window is shown in; setting it moves the window to that scene.
@property (nullable, nonatomic, weak) UIWindowScene *windowScene API_AVAILABLE(ios(13.0), macCatalyst(13.1));
@end

/// Posted as a scene's life moves on; the object is the scene.
extern NSNotificationName const UISceneWillConnectNotification NS_SWIFT_NAME(UIScene.willConnectNotification) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
extern NSNotificationName const UISceneDidDisconnectNotification NS_SWIFT_NAME(UIScene.didDisconnectNotification) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
extern NSNotificationName const UISceneDidActivateNotification NS_SWIFT_NAME(UIScene.didActivateNotification) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
extern NSNotificationName const UISceneWillDeactivateNotification NS_SWIFT_NAME(UIScene.willDeactivateNotification) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
extern NSNotificationName const UISceneWillEnterForegroundNotification NS_SWIFT_NAME(UIScene.willEnterForegroundNotification) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
extern NSNotificationName const UISceneDidEnterBackgroundNotification NS_SWIFT_NAME(UIScene.didEnterBackgroundNotification) API_AVAILABLE(ios(13.0), macCatalyst(13.1));

/// The role of a session whose scene is the app's main interface.
extern UISceneSessionRole const UIWindowSceneSessionRoleApplication NS_SWIFT_NAME(windowApplication) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The role of a session whose scene shows on another display without input.
extern UISceneSessionRole const UIWindowSceneSessionRoleExternalDisplayNonInteractive NS_SWIFT_NAME(windowExternalDisplayNonInteractive) API_AVAILABLE(ios(16.0), macCatalyst(16.0));

NS_ASSUME_NONNULL_END
