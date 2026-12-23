#import <Foundation/Foundation.h>
#import <UIKit/UIScene.h>

NS_ASSUME_NONNULL_BEGIN

@class UIAlertAction, UITargetedPreview, UIWindowScenePlacement;

/// How a window scene asked for while one is in front joins its window's tab group.
typedef NS_ENUM(NSInteger, UISceneCollectionJoinBehavior) {
    /// As the system's preferences say.
    UISceneCollectionJoinBehaviorAutomatic,
    /// Into the window's group when the preferences allow tabs.
    UISceneCollectionJoinBehaviorPreferred,
    /// Never into a group.
    UISceneCollectionJoinBehaviorDisallowed,
    /// Into the requesting scene's group, if there is one.
    UISceneCollectionJoinBehaviorPreferredWithoutActivating,
} API_AVAILABLE(macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos, visionos) NS_SWIFT_NAME(UIScene.CollectionJoinBehavior);

/// How a new window scene should be shown.
typedef NS_ENUM(NSUInteger, UIWindowScenePresentationStyle) {
    /// As the system decides.
    UIWindowScenePresentationStyleAutomatic,
    /// In a window of its own.
    UIWindowScenePresentationStyleStandard,
    /// In front, over the requesting scene.
    UIWindowScenePresentationStyleProminent
} NS_SWIFT_NAME(UIWindowScene.PresentationStyle) API_UNAVAILABLE(watchos);

/// How a closing window scene animates away.
typedef NS_ENUM(NSInteger, UIWindowSceneDismissalAnimation) {
    /// As the system decides.
    UIWindowSceneDismissalAnimationStandard = 1,
    /// As when the user commits an action.
    UIWindowSceneDismissalAnimationCommit = 2,
    /// As when the user abandons an action.
    UIWindowSceneDismissalAnimationDecline = 3,
} API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIWindowScene.DismissalAnimation);

/// The tab group behavior of an activation request.
@interface UISceneActivationRequestOptions (UISceneCollectionJoining)
/// How the new scene joins a tab group; automatic at first.
@property (nonatomic, readwrite) UISceneCollectionJoinBehavior collectionJoinBehavior API_AVAILABLE(macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos, visionos);
@end

/// A request to open a scene: a new one of a role, or an existing session's.
API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT
@interface UISceneSessionActivationRequest : NSObject <NSCopying>
/// The role of the scene asked for.
@property (nonatomic, readonly) UISceneSessionRole role;
/// The session to bring back, if any.
@property (nonatomic, nullable, readonly) UISceneSession *session;
/// An activity handed to the scene.
@property (nonatomic, nullable, strong) NSUserActivity *userActivity;
/// Options of the request, copied when set.
@property (nonatomic, nullable, copy) UISceneActivationRequestOptions *options;
/// A request for a new application window scene.
+ (instancetype)request NS_SWIFT_NAME(request());
/// A request for a new scene of a role.
+ (instancetype)requestWithRole:(UISceneSessionRole)role NS_SWIFT_NAME(request(role:));
/// A request for an existing session's scene.
+ (instancetype)requestWithSession:(UISceneSession *)session NS_SWIFT_NAME(request(session:));
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/// A condition under which the system destroys a scene's session.
API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@interface UISceneDestructionCondition : NSObject <NSCopying>
/// When the user dismisses the scene.
+ (instancetype)userInitiatedDismissal NS_SWIFT_NAME(userInitiatedDismissal()) API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(ios, watchos, tvos);
/// When the system disconnects the scene.
+ (instancetype)systemDisconnection NS_SWIFT_NAME(systemDisconnection()) API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(ios, watchos, tvos);
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/// The question asked before a window scene closes: a title, a message and
/// the actions, after which the system adds a destructive Close and a
/// Cancel action.
__attribute__((objc_subclassing_restricted)) NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(tvos, watchos, visionos)
@interface UISceneClosureConfirmation : NSObject <NSCopying, NSSecureCoding>
/// A confirmation with a title, a message and the app's own actions.
+ (instancetype)confirmationWithTitle:(nullable NSString *)title message:(nullable NSString *)message actions:(NSArray<UIAlertAction *> *)actions NS_SWIFT_NAME(confirmation(title:message:actions:));
+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
@end

/// Where a new window scene should appear.
API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT
@interface UIWindowScenePlacement : NSObject <NSCopying>
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/// The system's usual place for a new window.
API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT
@interface UIWindowSceneStandardPlacement : UIWindowScenePlacement
/// A standard placement; each call makes a new one, equal to the others.
+ (instancetype)standardPlacement NS_SWIFT_NAME(standardPlacement());
@end

/// In front, drawing attention.
API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(tvos, watchos) NS_REFINED_FOR_SWIFT
@interface UIWindowSceneProminentPlacement : UIWindowScenePlacement
/// A prominent placement; each call makes a new one, equal to the others.
+ (instancetype)prominentPlacement NS_SWIFT_NAME(prominentPlacement());
@end

/// Options for opening a window scene.
API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIWindowScene.ActivationRequestOptions)
@interface UIWindowSceneActivationRequestOptions : UISceneActivationRequestOptions
/// How the scene is shown; automatic at first.
@property (nonatomic, readwrite) UIWindowScenePresentationStyle preferredPresentationStyle API_DEPRECATED("", ios(15.0, 17.0)) API_UNAVAILABLE(watchos);
/// Where it is placed, copied when set; nil at first.
@property (nonatomic, nullable, copy) UIWindowScenePlacement *placement NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@end

/// Options for closing a window scene.
API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos)
@interface UIWindowSceneDestructionRequestOptions : UISceneDestructionRequestOptions
/// How the window goes away; standard at first.
@property (nonatomic, readwrite) UIWindowSceneDismissalAnimation windowDismissalAnimation;
@end

/// What opens a new window scene from an interaction: an activity and options.
API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_NAME(UIWindowScene.ActivationConfiguration)
@interface UIWindowSceneActivationConfiguration : NSObject
/// The activity the scene opens with.
@property (nonatomic, readonly, strong) NSUserActivity *userActivity;
/// The options of the request.
@property (nonatomic, nullable, strong) UIWindowSceneActivationRequestOptions *options;
/// The preview the new window grows from.
@property (nonatomic, nullable, strong) UITargetedPreview *preview;
/// A configuration for an activity.
- (instancetype)initWithUserActivity:(NSUserActivity *)userActivity NS_DESIGNATED_INITIALIZER NS_REFINED_FOR_SWIFT;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/// A scene shown on hardware attached to the device, such as an external
/// display.
NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macCatalyst, tvos, visionos, watchos)
@interface UISceneAccessory : NSObject
/// An accessory scene for a display the user cannot touch.
+ (instancetype)externalNonInteractiveSceneAccessoryWithConfiguration:(UISceneConfiguration *)sceneConfiguration NS_SWIFT_NAME(externalNonInteractive(sceneConfiguration:));
/// The same, with values handed to the scene.
+ (instancetype)externalNonInteractiveSceneAccessoryWithConfiguration:(UISceneConfiguration *)sceneConfiguration userInfo:(id)userInfo NS_SWIFT_NAME(externalNonInteractive(sceneConfiguration:userInfo:));
/// An accessory scene for the camera's capture interface.
+ (instancetype)cameraCaptureSceneAccessoryWithConfiguration:(UISceneConfiguration *)sceneConfiguration API_AVAILABLE(ios(27.1)) API_UNAVAILABLE(macCatalyst, tvos, visionos, watchos) NS_SWIFT_NAME(cameraCapture(sceneConfiguration:));
/// The same, with values handed to the scene.
+ (instancetype)cameraCaptureSceneAccessoryWithConfiguration:(UISceneConfiguration *)sceneConfiguration userInfo:(id)userInfo API_AVAILABLE(ios(27.1)) API_UNAVAILABLE(macCatalyst, tvos, visionos, watchos) NS_SWIFT_NAME(cameraCapture(sceneConfiguration:userInfo:));
- (instancetype)init NS_UNAVAILABLE;
@end

/// An app's registration of an accessory scene.
NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macCatalyst, tvos, visionos, watchos)
@interface UISceneAccessoryRegistration : NSObject
/// Whether the hardware is there; never, here.
@property (nonatomic, readonly, getter=isAvailable) BOOL available;
/// Whether the app wants the accessory scene.
@property (nonatomic, readwrite, getter=isEnabled) BOOL enabled;
- (instancetype)init NS_UNAVAILABLE;
@end

/// The values an accessory scene was connected with.
@interface UISceneConnectionOptions (UISceneAccessory)
/// The user info of the accessory that made the scene; nil for other scenes.
@property (nonatomic, readonly, strong, nullable) id sceneAccessoryUserInfo API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macCatalyst, tvos, visionos, watchos);
@end

NS_ASSUME_NONNULL_END
