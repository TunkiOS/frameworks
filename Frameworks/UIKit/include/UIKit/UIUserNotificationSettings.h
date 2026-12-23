#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class UIUserNotificationCategory, UIUserNotificationAction;

/// What a notification may do when it arrives.
typedef NS_OPTIONS(NSUInteger, UIUserNotificationType) {
    /// Nothing the user sees or hears.
    UIUserNotificationTypeNone = 0,
    /// Change the badge on the app's icon.
    UIUserNotificationTypeBadge = 1 << 0,
    /// Play a sound.
    UIUserNotificationTypeSound = 1 << 1,
    /// Show an alert.
    UIUserNotificationTypeAlert = 1 << 2,
} API_DEPRECATED("", ios(8.0, 10.0)) API_UNAVAILABLE(tvos, visionos, watchos);

/// How an action takes its input.
typedef NS_ENUM(NSUInteger, UIUserNotificationActionBehavior) {
    /// A plain button.
    UIUserNotificationActionBehaviorDefault,
    /// A button that asks the user for text first.
    UIUserNotificationActionBehaviorTextInput
} API_DEPRECATED("", ios(9.0, 10.0)) API_UNAVAILABLE(tvos, visionos, watchos);

/// Where the app runs when an action is chosen.
typedef NS_ENUM(NSUInteger, UIUserNotificationActivationMode) {
    /// The app comes to the foreground.
    UIUserNotificationActivationModeForeground,
    /// The app runs in the background, unless it is already in front.
    UIUserNotificationActivationModeBackground
} API_DEPRECATED("", ios(8.0, 10.0)) API_UNAVAILABLE(tvos, visionos, watchos);

/// How much room a notification's actions have.
typedef NS_ENUM(NSUInteger, UIUserNotificationActionContext) {
    /// The full set of actions, as in an alert.
    UIUserNotificationActionContextDefault,
    /// The few actions that fit where room is short, as in a banner.
    UIUserNotificationActionContextMinimal
} API_DEPRECATED("", ios(8.0, 10.0)) API_UNAVAILABLE(tvos, visionos, watchos);

/// The key of a text input action's parameters that holds its button's title.
extern NSString *const UIUserNotificationTextInputActionButtonTitleKey API_DEPRECATED("", ios(9.0, 10.0)) API_UNAVAILABLE(tvos, visionos, watchos);
/// The key of an action's response that holds the text the user typed.
extern NSString *const UIUserNotificationActionResponseTypedTextKey API_DEPRECATED("", ios(9.0, 10.0)) API_UNAVAILABLE(tvos, visionos, watchos);

/// The kinds of notification the app asks to use, and its action categories.
API_DEPRECATED("", ios(8.0, 10.0)) API_UNAVAILABLE(tvos, visionos, watchos) NS_SWIFT_UI_ACTOR
@interface UIUserNotificationSettings : NSObject

/// Settings for the given kinds and categories; nil categories make an empty set.
+ (instancetype)settingsForTypes:(UIUserNotificationType)types categories:(nullable NSSet<UIUserNotificationCategory *> *)categories NS_SWIFT_NAME(settings(types:categories:));

/// The kinds of notification.
@property (nonatomic, readonly) UIUserNotificationType types;
/// The action categories, copies of those given.
@property (nullable, nonatomic, copy, readonly) NSSet<UIUserNotificationCategory *> *categories;

@end

/// A named group of actions a notification can offer, one list per context.
API_DEPRECATED("", ios(8.0, 10.0)) API_UNAVAILABLE(tvos, visionos, watchos) NS_SWIFT_UI_ACTOR
@interface UIUserNotificationCategory : NSObject <NSCopying, NSMutableCopying, NSSecureCoding>

/// A category with no identifier and no actions.
- (instancetype)init NS_DESIGNATED_INITIALIZER API_UNAVAILABLE(tvos);
/// Reads a category from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER API_UNAVAILABLE(tvos);

/// The name notifications use to pick the category.
@property (nullable, nonatomic, copy, readonly) NSString *identifier API_UNAVAILABLE(tvos);

/// The actions for a context; nil when none were set for it.
- (nullable NSArray<UIUserNotificationAction *> *)actionsForContext:(UIUserNotificationActionContext)context API_UNAVAILABLE(tvos);

@end

/// A category whose identifier and actions can be changed.
API_DEPRECATED("", ios(8.0, 10.0)) API_UNAVAILABLE(tvos, visionos, watchos) NS_SWIFT_UI_ACTOR
@interface UIMutableUserNotificationCategory : UIUserNotificationCategory

/// The name notifications use to pick the category.
@property (nullable, nonatomic, copy) NSString *identifier;

/// Sets the actions for a context; nil removes them.
- (void)setActions:(nullable NSArray<UIUserNotificationAction *> *)actions forContext:(UIUserNotificationActionContext)context;

@end

/// A button a notification offers.
API_DEPRECATED("", ios(8.0, 10.0)) API_UNAVAILABLE(tvos, visionos, watchos) NS_SWIFT_UI_ACTOR
@interface UIUserNotificationAction : NSObject <NSCopying, NSMutableCopying, NSSecureCoding>

/// An action with nothing set: a plain button that brings the app forward.
- (instancetype)init NS_DESIGNATED_INITIALIZER API_UNAVAILABLE(tvos);
/// Reads an action from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER API_UNAVAILABLE(tvos);

/// The name the app is told when the action is chosen.
@property (nullable, nonatomic, copy, readonly) NSString *identifier API_UNAVAILABLE(tvos);
/// The button's title.
@property (nullable, nonatomic, copy, readonly) NSString *title API_UNAVAILABLE(tvos);
/// Whether the action asks for text.
@property (nonatomic, assign, readonly) UIUserNotificationActionBehavior behavior API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(tvos);
/// Values that adjust the behavior, such as the text button's title.
@property (nonatomic, copy, readonly) NSDictionary *parameters API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(tvos);
/// Where the app runs when the action is chosen.
@property (nonatomic, assign, readonly) UIUserNotificationActivationMode activationMode API_UNAVAILABLE(tvos);
/// Whether the device must be unlocked first.
@property (nonatomic, assign, readonly, getter=isAuthenticationRequired) BOOL authenticationRequired API_UNAVAILABLE(tvos);
/// Whether the action destroys something, and is shown so.
@property (nonatomic, assign, readonly, getter=isDestructive) BOOL destructive API_UNAVAILABLE(tvos);

@end

/// An action whose values can be changed.
API_DEPRECATED("", ios(8.0, 10.0)) API_UNAVAILABLE(tvos, visionos, watchos) NS_SWIFT_UI_ACTOR
@interface UIMutableUserNotificationAction : UIUserNotificationAction

/// The name the app is told.
@property (nullable, nonatomic, copy) NSString *identifier;
/// The button's title.
@property (nullable, nonatomic, copy) NSString *title;
/// Whether the action asks for text.
@property (nonatomic, assign) UIUserNotificationActionBehavior behavior API_AVAILABLE(ios(9.0));
/// Values that adjust the behavior.
@property (nonatomic, copy) NSDictionary *parameters API_AVAILABLE(ios(9.0));
/// Where the app runs.
@property (nonatomic, assign) UIUserNotificationActivationMode activationMode;
/// Whether the device must be unlocked first.
@property (nonatomic, assign, getter=isAuthenticationRequired) BOOL authenticationRequired;
/// Whether the action destroys something.
@property (nonatomic, assign, getter=isDestructive) BOOL destructive;

@end

NS_ASSUME_NONNULL_END
