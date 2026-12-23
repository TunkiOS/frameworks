#import <Foundation/Foundation.h>
#import <UIKit/UIContextualAction.h>

NS_ASSUME_NONNULL_BEGIN

@class UIContextualAction, UIColor, UIImage, UIView;

/// How a contextual action looks.
typedef NS_ENUM(NSInteger, UIContextualActionStyle) {
    /// An ordinary action, on a gray background.
    UIContextualActionStyleNormal,
    /// An action that removes something, on a red background.
    UIContextualActionStyleDestructive
} NS_SWIFT_NAME(UIContextualAction.Style) API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos) API_UNAVAILABLE(tvos);

/// An action shown when a row of a table or a list is swiped.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos) API_UNAVAILABLE(tvos) NS_SWIFT_UI_ACTOR
@interface UIContextualAction : NSObject

/// The action's style.
@property (nonatomic, readonly) UIContextualActionStyle style;
/// The block the action runs.
@property (nonatomic, copy, readonly) UIContextualActionHandler handler;
/// The title shown on the action's button.
@property (nonatomic, copy, nullable) NSString *title;
/// The button's background; the style's color by default, and again when set to nil.
@property (nonatomic, copy, null_resettable) UIColor *backgroundColor;
/// The image shown on the action's button.
@property (nonatomic, copy, nullable) UIImage *image;

/// Gives a new action its style, title and handler; the class factory calls it.
- (void)_compatConfigureWithStyle:(UIContextualActionStyle)style title:(nullable NSString *)title handler:(UIContextualActionHandler)handler NS_SWIFT_NAME(_compatConfigure(style:title:handler:));

@end

@interface UIContextualAction (UIContextualActionFactories)

/// An action with a style, a title and the block it runs.
+ (instancetype)contextualActionWithStyle:(UIContextualActionStyle)style title:(nullable NSString *)title handler:(UIContextualActionHandler)handler API_AVAILABLE(ios(11.0), macCatalyst(13.1));

@end

/// The actions a swiped row shows on one of its edges.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos) API_UNAVAILABLE(tvos) NS_SWIFT_UI_ACTOR
@interface UISwipeActionsConfiguration : NSObject

/// The actions, the first nearest the edge.
@property (nonatomic, copy, readonly) NSArray<UIContextualAction *> *actions;
/// Whether swiping all the way across carries out the first action; YES by default.
@property (nonatomic) BOOL performsFirstActionWithFullSwipe;

/// Gives a new configuration its actions; the class factory calls it.
- (void)_compatConfigureWithActions:(NSArray<UIContextualAction *> *)actions NS_SWIFT_NAME(_compatConfigure(actions:));

@end

@interface UISwipeActionsConfiguration (UISwipeActionsConfigurationFactories)

/// A configuration of actions, the first nearest the edge.
+ (instancetype)configurationWithActions:(NSArray<UIContextualAction *> *)actions API_AVAILABLE(ios(11.0), macCatalyst(13.1));

@end

NS_ASSUME_NONNULL_END
