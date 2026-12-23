#pragma once
#import <Foundation/Foundation.h>

@class UIScene, UISceneSession;

/// Identifies the purpose of a scene session.
typedef NSString *UISceneSessionRole NS_TYPED_ENUM NS_SWIFT_NAME(UISceneSession.Role) API_AVAILABLE(ios(13.0), macCatalyst(13.1));

/// Where a scene is in its life.
typedef NS_ENUM(NSInteger, UISceneActivationState) {
    /// Not connected to the app.
    UISceneActivationStateUnattached API_AVAILABLE(ios(13.0), macCatalyst(13.1)) = -1,
    /// In front and taking input.
    UISceneActivationStateForegroundActive API_AVAILABLE(ios(13.0), macCatalyst(13.1)),
    /// In front but not taking input.
    UISceneActivationStateForegroundInactive API_AVAILABLE(ios(13.0), macCatalyst(13.1)),
    /// Out of sight.
    UISceneActivationStateBackground API_AVAILABLE(ios(13.0), macCatalyst(13.1)),
} NS_SWIFT_NAME(UIScene.ActivationState) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
