#import <Foundation/Foundation.h>
#import <UIKit/UIFocus.h>

NS_ASSUME_NONNULL_BEGIN

/// The text a focus debugger command prints.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UIFocusDebuggerOutput <NSObject>
@end

/// Commands, meant for a debugger's console, that describe focus.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIFocusDebugger : NSObject
/// The list of commands.
+ (id<UIFocusDebuggerOutput>)help;
/// What holds focus.
+ (id<UIFocusDebuggerOutput>)status;
/// Whether the item can be focused and, if not, why.
+ (id<UIFocusDebuggerOutput>)checkFocusabilityForItem:(id<UIFocusItem>)item;
/// Where a focus request from the environment would go.
+ (id<UIFocusDebuggerOutput>)simulateFocusUpdateRequestFromEnvironment:(id<UIFocusEnvironment>)environment;
/// The focus groups in the environment.
+ (id<UIFocusDebuggerOutput>)focusGroupsForEnvironment:(id<UIFocusEnvironment>)environment;
/// The environment's preferred environments, followed down.
+ (id<UIFocusDebuggerOutput>)preferredFocusEnvironmentsForEnvironment:(id<UIFocusEnvironment>)environment;
@end

NS_ASSUME_NONNULL_END
