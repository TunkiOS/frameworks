#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <QuartzCore/QuartzCore.h>
#import <UIKit/UIScene.h>
#import <UIKit/UIApplication.h>
#import <UIKit/UIViewAnimation.h>
#import <UIKit/UISceneRequests.h>

NS_ASSUME_NONNULL_BEGIN

@class NSToolbar;
@protocol UIActivityItemsConfigurationProviding, UIScreenshotServiceDelegate;

/// A window scene's size and orientation as they are now.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIWindowScene.Geometry)
@interface UIWindowSceneGeometry : NSObject <NSCopying>
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// The window's frame on the Mac's screen; the screen's bounds here.
@property (nonatomic, readonly) CGRect systemFrame API_AVAILABLE(macCatalyst(16.0)) API_UNAVAILABLE(ios, watchos, tvos, visionos);
/// The scene's coordinate space.
@property (nonatomic, readonly) id<UICoordinateSpace> coordinateSpace API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// The orientation of the scene's interface.
@property (nonatomic, readonly) UIInterfaceOrientation interfaceOrientation API_UNAVAILABLE(tvos);
/// Whether the orientation is held, so turning the device does not change it; never here.
@property (nonatomic, getter=isInterfaceOrientationLocked, readonly) BOOL interfaceOrientationLocked API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(visionos, watchos, tvos);
/// Whether the user is resizing the window now; never here.
@property (nonatomic, readonly, getter=isInteractivelyResizing) BOOL interactivelyResizing API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0));
@end

/// What a geometry update asks a window scene for; one of the platform subclasses.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIWindowScene.GeometryPreferences)
@interface UIWindowSceneGeometryPreferences : NSObject
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/// The orientations an iPhone or iPad scene asks to turn to.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UIWindowSceneGeometryPreferences.iOS)
@interface UIWindowSceneGeometryPreferencesIOS : UIWindowSceneGeometryPreferences
/// Preferences with no orientations, which leave the orientation alone.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Preferences for the given orientations.
- (instancetype)initWithInterfaceOrientations:(UIInterfaceOrientationMask)interfaceOrientations;
/// The orientations asked for.
@property (nonatomic, assign) UIInterfaceOrientationMask interfaceOrientations NS_REFINED_FOR_SWIFT;
@end

/// The frame a Mac scene's window asks for.
API_AVAILABLE(macCatalyst(16.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIWindowSceneGeometryPreferences.Mac)
@interface UIWindowSceneGeometryPreferencesMac : UIWindowSceneGeometryPreferences
/// Preferences with the null rectangle, which keep the window's frame.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Preferences for a frame on the screen.
- (instancetype)initWithSystemFrame:(CGRect)systemFrame;
/// The frame asked for.
@property (nonatomic, assign) CGRect systemFrame NS_REFINED_FOR_SWIFT;
@end

/// The smallest and largest sizes a scene's window may take.
API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UISceneSizeRestrictions : NSObject
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// The smallest size; zero at first.
@property (nonatomic, assign) CGSize minimumSize;
/// The largest size; unlimited at first.
@property (nonatomic, assign) CGSize maximumSize;
/// Whether the window may fill the screen; yes at first.
@property (nonatomic) BOOL allowsFullScreen API_AVAILABLE(macCatalyst(16.0)) API_UNAVAILABLE(watchos);
@end

/// The window buttons a Mac scene offers.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UISceneWindowingBehaviors : NSObject
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// Whether the window can be closed; yes at first.
@property (nonatomic, getter=isClosable) BOOL closable;
/// Whether the window can be minimized; yes at first.
@property (nonatomic, getter=isMiniaturizable) BOOL miniaturizable;
@end

/// How a window's controls are drawn.
NS_SWIFT_SENDABLE NS_SWIFT_NAME(UIWindowScene.WindowingControlStyle) API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
@interface UISceneWindowingControlStyle : NSObject
/// As the system decides.
@property (class, nonatomic, readonly) UISceneWindowingControlStyle *automaticStyle API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// The controls in one bar with the toolbar.
@property (class, nonatomic, readonly) UISceneWindowingControlStyle *unifiedStyle API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(tvos, visionos, watchos);
/// As little window chrome as possible.
@property (class, nonatomic, readonly) UISceneWindowingControlStyle *minimalStyle API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(tvos, visionos, watchos);
- (instancetype)init NS_UNAVAILABLE;
@end

/// The status bar of a window scene, read-only: the application's style,
/// visibility and frame.
API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UIStatusBarManager : NSObject
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// The style of the bar's content.
@property (nonatomic, readonly) UIStatusBarStyle statusBarStyle;
/// Whether the bar is hidden.
@property (nonatomic, readonly, getter=isStatusBarHidden) BOOL statusBarHidden;
/// The bar's frame in the scene; zero while hidden.
@property (nonatomic, readonly) CGRect statusBarFrame;
@end

/// The service that hands a full-document PDF to a screenshot of a scene.
API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(visionos, watchos) NS_SWIFT_UI_ACTOR
@interface UIScreenshotService : NSObject
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// The object asked for the PDF.
@property (nonatomic, weak, nullable) id<UIScreenshotServiceDelegate> delegate;
/// The scene the service belongs to.
@property (nonatomic, weak, readonly, nullable) UIWindowScene *windowScene;
@end

/// What a screenshot service asks of the app.
API_UNAVAILABLE(visionos, watchos) NS_SWIFT_UI_ACTOR
@protocol UIScreenshotServiceDelegate <NSObject>
@optional
/// Asks for the PDF of the whole document, the index of the page shown and the shown part of it.
- (void)screenshotService:(UIScreenshotService *)screenshotService generatePDFRepresentationWithCompletion:(void (^)(NSData *_Nullable PDFData, NSInteger indexOfCurrentPage, CGRect rectInCurrentPage))completionHandler;
@end

/// Whether the user locked or hid the app with authentication.
API_AVAILABLE(ios(18.0)) API_UNAVAILABLE(visionos, watchos, tvos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(UIScene.SystemProtectionManager)
@interface UISceneSystemProtectionManager : NSObject
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// Whether opening the app asks for authentication; never here.
@property (getter=isUserAuthenticationEnabled, readonly) BOOL userAuthenticationEnabled;
@end

/// The style of the line between a Mac window's title bar and its content.
typedef NS_ENUM(NSInteger, UITitlebarSeparatorStyle) {
    /// As the system decides.
    UITitlebarSeparatorStyleAutomatic,
    /// No separator.
    UITitlebarSeparatorStyleNone,
    /// A line.
    UITitlebarSeparatorStyleLine,
    /// A shadow.
    UITitlebarSeparatorStyleShadow
} API_AVAILABLE(macCatalyst(14.0));

/// Whether a Mac window shows its title.
typedef NS_ENUM(NSInteger, UITitlebarTitleVisibility) {
    /// The title shows, above any toolbar.
    UITitlebarTitleVisibilityVisible,
    /// No title.
    UITitlebarTitleVisibilityHidden
} API_AVAILABLE(macCatalyst(13.0));

/// Where a Mac window's toolbar sits.
typedef NS_ENUM(NSInteger, UITitlebarToolbarStyle) {
    /// As the window's configuration decides.
    UITitlebarToolbarStyleAutomatic,
    /// Under the title.
    UITitlebarToolbarStyleExpanded,
    /// Under the title, its items of equal width.
    UITitlebarToolbarStylePreference,
    /// In one line with the title.
    UITitlebarToolbarStyleUnified,
    /// In one line with the title, with smaller margins.
    UITitlebarToolbarStyleUnifiedCompact
} API_AVAILABLE(macCatalyst(14.0));

/// A Mac window's title bar: its title, toolbar, separator and document.
API_AVAILABLE(macCatalyst(13.0)) NS_SWIFT_UI_ACTOR
@interface UITitlebar : NSObject
/// Whether the title shows; visible at first.
@property UITitlebarTitleVisibility titleVisibility;
/// Where the toolbar sits; automatic at first.
@property (nonatomic) UITitlebarToolbarStyle toolbarStyle API_AVAILABLE(macCatalyst(14.0));
/// The separator under the bar; automatic at first.
@property (nonatomic) UITitlebarSeparatorStyle separatorStyle API_AVAILABLE(macCatalyst(14.0));
/// The window's toolbar, AppKit's.
@property (nonatomic, nullable, strong) NSToolbar *toolbar;
/// Whether the toolbar hides with the menu bar in full screen.
@property (nonatomic) BOOL autoHidesToolbarInFullScreen;
/// The document the window shows, whose icon the title bar carries.
@property (nonatomic, nullable, copy) NSURL *representedURL;
@end

/// A window scene's geometry, chrome and services.
@interface UIWindowScene (UIWindowSceneMembers)
/// The scene's coordinate space: the screen's, as the scene fills it.
@property (nonatomic, readonly) id<UICoordinateSpace> coordinateSpace API_DEPRECATED("", ios(13.0, 26.0));
/// The scene's size and orientation now, a new object each time.
@property (nonatomic, readonly) UIWindowSceneGeometry *effectiveGeometry API_AVAILABLE(ios(16.0));
/// The window buttons the scene offers; nil off the Mac.
@property (nonatomic, readonly, nullable) UISceneWindowingBehaviors *windowingBehaviors API_AVAILABLE(ios(16.0));
/// The scene's status bar.
@property (nonatomic, readonly, nullable) UIStatusBarManager *statusBarManager API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(tvos);
/// The scene's screenshot service.
@property (nonatomic, readonly, nullable) UIScreenshotService *screenshotService API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(visionos);
/// The scene's title bar; nil off the Mac.
@property (nonatomic, readonly, nullable) UITitlebar *titlebar API_AVAILABLE(macCatalyst(13.0));
/// The question asked before the scene closes, copied when set; nil at first.
@property (nonatomic, copy, nullable) UISceneClosureConfirmation *closureConfirmation API_AVAILABLE(ios(27.0));
/// The object that gives the items to share for the scene.
@property (nonatomic, nullable, weak) id<UIActivityItemsConfigurationProviding> activityItemsConfigurationSource API_AVAILABLE(ios(15.0));
/// A display link for the scene's screen.
- (nullable CADisplayLink *)displayLinkWithTarget:(id)target selector:(SEL)selector NS_SWIFT_NAME(displayLink(target:selector:)) API_AVAILABLE(ios(27.0));
@end

/// A scene's state restoration and system protection.
@interface UIScene (UISceneMembers)
/// Asks for more time to restore state before the scene's snapshot goes; does nothing here, as there is no snapshot.
- (void)extendStateRestoration API_AVAILABLE(ios(15.0));
/// Ends a wait asked for by `extendStateRestoration`.
- (void)completeStateRestoration API_AVAILABLE(ios(15.0));
/// The scene's system protection.
@property (nonatomic, readonly, nullable) UISceneSystemProtectionManager *systemProtectionManager API_AVAILABLE(ios(18.0));
/// The conditions under which the system destroys the scene's session; empty at first.
@property (nonatomic, copy) NSSet<UISceneDestructionCondition *> *destructionConditions NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(26.0));
@end

/// A window's remaining members.
@interface UIWindow (UIWindowMembers)
/// Whether the window may become the key window; true unless a subclass says otherwise.
@property (nonatomic, readonly) BOOL canBecomeKeyWindow NS_SWIFT_NAME(canBecomeKey) API_AVAILABLE(ios(15.0));
/// Whether a Mac window may grow to fit its content; no at first.
@property (nonatomic, setter=setCanResizeToFitContent:) BOOL canResizeToFitContent API_AVAILABLE(ios(2.0), macCatalyst(13.1)) API_UNAVAILABLE(watchos);
@end

/// Posted when the user locks or hides the app with authentication.
extern NSNotificationName const UISceneSystemProtectionDidChangeNotification NS_SWIFT_NAME(UIScene.systemProtectionDidChangeNotification) API_AVAILABLE(ios(18.0));

NS_ASSUME_NONNULL_END
