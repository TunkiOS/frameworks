#import <Foundation/Foundation.h>
#import <UIKit/UIMenuSystem.h>

NS_ASSUME_NONNULL_BEGIN

/// The system of context menus, through which a program asks for them to be
/// built again.
API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIContextMenuSystem : UIMenuSystem

/// The one context menu system, the same object as `UIMenuSystem.contextSystem`.
@property (class, nonatomic, readonly) UIContextMenuSystem *sharedSystem;

@property (class, nonatomic, readonly) UIMenuSystem *mainSystem NS_UNAVAILABLE;
@property (class, nonatomic, readonly) UIMenuSystem *contextSystem NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
