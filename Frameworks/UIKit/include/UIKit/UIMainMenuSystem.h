#import <Foundation/Foundation.h>
#import <UIKit/UIMenuSystem.h>

NS_ASSUME_NONNULL_BEGIN

@class UIMainMenuSystemConfiguration;
@protocol UIMenuBuilder;

/// The system of the main menu bar, through which a program sets how the
/// bar is built.
API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIMainMenuSystem : UIMenuSystem

/// The one main menu system, the same object as `UIMenuSystem.mainSystem`.
@property (class, nonatomic, readonly) UIMainMenuSystem *sharedSystem;

/// Keeps the configuration, and a block that builds the menus in place of the
/// responders' `buildMenuWithBuilder:`, and has the menu bar built again.
- (void)setBuildConfiguration:(UIMainMenuSystemConfiguration *)configuration buildHandler:(void(^ _Nullable)(id<UIMenuBuilder> builder))buildHandler NS_REFINED_FOR_SWIFT;

@property (class, nonatomic, readonly) UIMenuSystem *mainSystem NS_UNAVAILABLE;
@property (class, nonatomic, readonly) UIMenuSystem *contextSystem NS_UNAVAILABLE;

/// The configuration last set; nil until one is.
@property (nonatomic, readonly, nullable) UIMainMenuSystemConfiguration *_compatConfiguration;

@end

NS_ASSUME_NONNULL_END
