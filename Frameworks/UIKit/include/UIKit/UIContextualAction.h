#import <Foundation/Foundation.h>

@class UIContextualAction, UIView;

NS_ASSUME_NONNULL_BEGIN

/// The block a contextual action runs: the action, the view that showed it, and a block to call
/// with whether the action was carried out.
typedef void (^UIContextualActionHandler)(UIContextualAction *action, __kindof UIView *sourceView, void(^completionHandler)(BOOL actionPerformed)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(UIContextualAction.Handler);

NS_ASSUME_NONNULL_END
