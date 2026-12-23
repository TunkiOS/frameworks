#import <UIKit/UIAction.h>
#import <UIKit/UIInteraction.h>
#import <UIKit/UISceneRequests.h>

NS_ASSUME_NONNULL_BEGIN

@class UIWindowSceneActivationAction, UIWindowSceneActivationInteraction;

/// Gives the configuration of the window scene an action opens, or nil for none.
typedef UIWindowSceneActivationConfiguration * _Nullable (^UIWindowSceneActivationActionConfigurationProvider)(__kindof UIWindowSceneActivationAction *action) NS_SWIFT_NAME(UIWindowSceneActivationAction.ConfigurationProvider) API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos);

/// Gives the configuration of the window scene an interaction opens at a point, or nil for none.
typedef UIWindowSceneActivationConfiguration * _Nullable (^UIWindowSceneActivationInteractionConfigurationProvider)(UIWindowSceneActivationInteraction *interaction, CGPoint location) NS_SWIFT_NAME(UIWindowSceneActivationInteraction.ConfigurationProvider) API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos);

/// A menu action that opens content in a new window. Where the app cannot
/// show more than one scene it runs its alternate action instead, or is
/// hidden when it has none.
API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(UIWindowScene.ActivationAction)
@interface UIWindowSceneActivationAction : UIAction
/// The title shown; "Open in New Window" unless set, and again when set to nil.
@property (nonatomic, copy, null_resettable) NSString *title;
/// An action that asks the provider for a configuration when performed.
+ (instancetype)actionWithIdentifier:(nullable UIActionIdentifier)identifier alternateAction:(nullable UIAction *)alternateAction configurationProvider:(UIWindowSceneActivationActionConfigurationProvider)configurationProvider NS_SWIFT_UNAVAILABLE("Use init(title:image:identifier:discoverabilityTitle:attributes:alternate:_:) instead.");
/// The same, for the Swift initializer, which then sets the values it is given.
+ (instancetype)_compatActionWithIdentifier:(nullable UIActionIdentifier)identifier alternateAction:(nullable UIAction *)alternateAction configurationProvider:(UIWindowSceneActivationActionConfigurationProvider)configurationProvider NS_SWIFT_NAME(init(_compatIdentifier:alternate:configurationProvider:));
+ (instancetype)actionWithHandler:(UIActionHandler)handler NS_UNAVAILABLE;
+ (instancetype)actionWithTitle:(NSString *)title image:(nullable UIImage *)image identifier:(nullable UIActionIdentifier)identifier handler:(UIActionHandler)handler NS_UNAVAILABLE;
@end

/// An interaction that opens a view's content in a new window when the user
/// pinches it out. Only one scene is shown here, so it adds no gesture.
API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(UIWindowScene.ActivationInteraction)
@interface UIWindowSceneActivationInteraction : NSObject <UIInteraction>
/// An interaction that asks the provider for a configuration and reports failures to the error handler.
- (instancetype)initWithConfigurationProvider:(UIWindowSceneActivationInteractionConfigurationProvider)configurationProvider errorHandler:(void (^)(NSError *))errorHandler NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(_:errorHandler:));
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

NS_ASSUME_NONNULL_END
