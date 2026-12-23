#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

@class UIWindowSceneActivationConfiguration, UIWindowSceneActivationInteraction;

NS_ASSUME_NONNULL_BEGIN

/// Gives the configuration of the window scene an interaction opens at a point, or nil for none.
typedef UIWindowSceneActivationConfiguration * _Nullable (^UIWindowSceneActivationInteractionConfigurationProvider)(UIWindowSceneActivationInteraction *interaction, CGPoint location) NS_SWIFT_NAME(UIWindowSceneActivationInteraction.ConfigurationProvider) API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos);

NS_ASSUME_NONNULL_END
