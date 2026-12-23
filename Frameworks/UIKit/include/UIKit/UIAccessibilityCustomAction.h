#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class UIImage, UIAccessibilityCustomAction;

/// The block an action runs when it is performed; it answers whether the
/// action succeeded.
typedef BOOL (^UIAccessibilityCustomActionHandler)(UIAccessibilityCustomAction *customAction) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR;

/// An extra action an element offers to assistive technologies, performed
/// by a handler block or by a target and selector.
API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIAccessibilityCustomAction : NSObject

/// Makes an action that sends a selector to a target.
- (instancetype)initWithName:(NSString *)name target:(nullable id)target selector:(SEL)selector;
/// Makes an action with an attributed name that sends a selector to a target.
- (instancetype)initWithAttributedName:(NSAttributedString *)attributedName target:(nullable id)target selector:(SEL)selector API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// Makes an action with an image that sends a selector to a target.
- (instancetype)initWithName:(NSString *)name image:(nullable UIImage *)image target:(nullable id)target selector:(SEL)selector API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos);
/// Makes an action with an attributed name and an image that sends a
/// selector to a target.
- (instancetype)initWithAttributedName:(NSAttributedString *)attributedName image:(nullable UIImage *)image target:(nullable id)target selector:(SEL)selector API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos);
/// Makes an action that runs a block.
- (instancetype)initWithName:(NSString *)name actionHandler:(UIAccessibilityCustomActionHandler)actionHandler API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos);
/// Makes an action with an attributed name that runs a block.
- (instancetype)initWithAttributedName:(NSAttributedString *)attributedName actionHandler:(UIAccessibilityCustomActionHandler)actionHandler API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos);
/// Makes an action with an image that runs a block.
- (instancetype)initWithName:(NSString *)name image:(nullable UIImage *)image actionHandler:(UIAccessibilityCustomActionHandler)actionHandler API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos);
/// Makes an action with an attributed name and an image that runs a block.
- (instancetype)initWithAttributedName:(NSAttributedString *)attributedName image:(nullable UIImage *)image actionHandler:(UIAccessibilityCustomActionHandler)actionHandler API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos);

/// The action's name; setting it gives the attributed name the same text
/// with no attributes.
@property (nonatomic, copy) NSString *name;
/// An image some assistive technologies show for the action.
@property (nullable, nonatomic, strong) UIImage *image;
/// The action's name with attributes; setting it sets the plain name to its
/// text.
@property (nonatomic, copy) NSAttributedString *attributedName API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// The object the selector is sent to; not retained.
@property (nullable, nonatomic, weak) id target;
/// The selector sent to the target, which takes no argument or the action.
@property (nonatomic, assign) SEL selector;
/// The block the action runs, used before the target and selector.
@property (nonatomic, copy, nullable) UIAccessibilityCustomActionHandler actionHandler API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos);
/// The name of the group the action is listed in; nil for the default one.
@property (nullable, nonatomic, copy) NSString *category API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);

@end

NS_ASSUME_NONNULL_END
