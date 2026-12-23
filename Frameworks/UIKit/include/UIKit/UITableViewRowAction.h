#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class UITableViewRowAction, UIColor, UIVisualEffect;

/// How a row action looks.
typedef NS_ENUM(NSInteger, UITableViewRowActionStyle) {
    /// A destructive action, on a red background.
    UITableViewRowActionStyleDefault = 0,
    /// The same as the default style.
    UITableViewRowActionStyleDestructive = UITableViewRowActionStyleDefault,
    /// An ordinary action, on a gray background.
    UITableViewRowActionStyleNormal
} API_DEPRECATED("Use UIContextualAction and related APIs instead.", ios(8.0, 13.0), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UITableViewRowAction.Style);

/// An action shown when a table row is swiped, from before contextual actions.
API_DEPRECATED("Use UIContextualAction and related APIs instead.", ios(8.0, 13.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos) NS_SWIFT_UI_ACTOR
@interface UITableViewRowAction : NSObject <NSCopying>

/// The action's style.
@property (nonatomic, readonly) UITableViewRowActionStyle style;
/// The title shown on the action's button.
@property (nonatomic, copy, nullable) NSString *title;
/// The button's background; the style's color by default.
@property (nonatomic, copy, nullable) UIColor *backgroundColor;
/// A visual effect behind the button; nil by default.
@property (nonatomic, copy, nullable) UIVisualEffect *backgroundEffect;

/// Gives a new action its style, title and handler; the class factory calls it.
- (void)_compatConfigureWithStyle:(UITableViewRowActionStyle)style title:(nullable NSString *)title handler:(void (^)(UITableViewRowAction *action, NSIndexPath *indexPath))handler NS_SWIFT_NAME(_compatConfigure(style:title:handler:));
/// Runs the handler for a row; a table calls it when the action's button is tapped.
- (void)_compatPerformForRowAtIndexPath:(NSIndexPath *)indexPath;

@end

@interface UITableViewRowAction (UITableViewRowActionFactories)

/// An action with a style, a title and the block it runs with the row's index path.
+ (instancetype)rowActionWithStyle:(UITableViewRowActionStyle)style title:(nullable NSString *)title handler:(void (^)(UITableViewRowAction *action, NSIndexPath *indexPath))handler API_DEPRECATED("", ios(8.0, 13.0), macCatalyst(13.1, 13.1));

@end

NS_ASSUME_NONNULL_END
