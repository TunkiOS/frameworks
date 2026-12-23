#import <Foundation/Foundation.h>

@class UIWindowSceneActivationConfiguration, UIWindowSceneActivationAction;

NS_ASSUME_NONNULL_BEGIN

/// Gives the configuration of the window scene an action opens, or nil for none.
typedef UIWindowSceneActivationConfiguration * _Nullable (^UIWindowSceneActivationActionConfigurationProvider)(__kindof UIWindowSceneActivationAction *action) NS_SWIFT_NAME(UIWindowSceneActivationAction.ConfigurationProvider) API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos);

NS_ASSUME_NONNULL_END
