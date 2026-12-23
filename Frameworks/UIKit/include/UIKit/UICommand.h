#import <UIKit/UIMenuElement.h>
#import <UIKit/UIMenuLeaf.h>

NS_ASSUME_NONNULL_BEGIN

/// The modifier keys held with a key.
typedef NS_OPTIONS(NSInteger, UIKeyModifierFlags) {
    /// Caps Lock is on.
    UIKeyModifierAlphaShift     = 1 << 16,
    /// Shift.
    UIKeyModifierShift          = 1 << 17,
    /// Control.
    UIKeyModifierControl        = 1 << 18,
    /// Option.
    UIKeyModifierAlternate      = 1 << 19,
    /// Command.
    UIKeyModifierCommand        = 1 << 20,
    /// The key is on the numeric keypad.
    UIKeyModifierNumericPad     = 1 << 21,
} API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos);

@class UICommand;
@class UIImage;

/// Another title and action a command offers while modifier keys are held.
API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UICommandAlternate : NSObject <NSCopying, NSSecureCoding>

/// The text shown while the keys are held.
@property (nonatomic, readonly) NSString *title;
/// The action sent instead of the command's.
@property (nonatomic, readonly) SEL action;
/// The keys that call up this alternate.
@property (nonatomic, readonly) UIKeyModifierFlags modifierFlags;

/// Makes an alternate from its values; the class factory calls it.
- (instancetype)initWithCompatTitle:(NSString *)title
                              action:(SEL)action
                       modifierFlags:(UIKeyModifierFlags)modifierFlags NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(_compatTitle:action:modifierFlags:));
- (instancetype)init NS_UNAVAILABLE;
/// Reads an alternate from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
+ (instancetype)new NS_UNAVAILABLE;

@end

/// The class factory, which Swift imports as an initializer.
@interface UICommandAlternate (UICommandAlternateFactories)

/// An alternate with a title, an action and the keys that call it up.
+ (instancetype)alternateWithTitle:(NSString *)title
                            action:(SEL)action
                     modifierFlags:(UIKeyModifierFlags)modifierFlags API_AVAILABLE(ios(13.0), macCatalyst(13.1));

@end

/// A menu element that sends an action up the responder chain when chosen.
API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UICommand : UIMenuElement <UIMenuLeaf>

/// The text the command shows.
@property (nonatomic, copy) NSString *title;
/// The picture next to the title.
@property (nullable, nonatomic, copy) UIImage *image;
/// The picture shown instead while the command is on.
@property (nullable, nonatomic, copy) UIImage *selectedImage API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos);
/// A longer title, for where the command is searched for or explained.
@property (nullable, nonatomic, copy) NSString *discoverabilityTitle;
/// The action sent when the command is chosen.
@property (nonatomic, readonly) SEL action;
/// A value that tells commands with the same action apart.
@property (nullable, nonatomic, readonly) id propertyList;
/// How the command behaves and looks.
@property (nonatomic) UIMenuElementAttributes attributes;
/// Whether the command shows a check mark.
@property (nonatomic) UIMenuElementState state;
/// Whether holding the command's keys performs it repeatedly.
@property (nonatomic) UIMenuElementRepeatBehavior repeatBehavior API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos);
/// What performed the command, while its action is being sent.
@property (nonatomic, readonly, nullable) id sender;
/// What a popover shown by the command points at, while its action is being sent.
@property (nonatomic, readonly, nullable) id<UIPopoverPresentationControllerSourceItem> presentationSourceItem API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
/// The other titles and actions offered while modifier keys are held.
@property (nonatomic, readonly) NSArray<UICommandAlternate *> *alternates;

/// Makes a command from its values; the class factories and Swift's
/// initializer call it.
- (instancetype)initWithCompatTitle:(NSString *)title
                               image:(nullable UIImage *)image
                              action:(SEL)action
                        propertyList:(nullable id)propertyList
                          alternates:(NSArray<UICommandAlternate *> *)alternates NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(_compatTitle:image:action:propertyList:alternates:));
/// A command with no title and an action that does nothing. The SDK marks
/// init unavailable here; it is declared so that UIKeyCommand, whose init is
/// available, can override it in Swift.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Reads a command from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
+ (instancetype)new NS_UNAVAILABLE;

/// Sends the command's action to the target, or up the responder chain
/// when there is none, from the sender.
- (void)performWithSender:(nullable id)sender target:(nullable id)target API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos);

@end

/// The class factories, which Swift reaches through the initializer of the overlay.
@interface UICommand (UICommandFactories)

/// A command with no alternates.
+ (instancetype)commandWithTitle:(NSString *)title
                           image:(nullable UIImage *)image
                          action:(SEL)action
                    propertyList:(nullable id)propertyList
    NS_SWIFT_UNAVAILABLE("Use init(title:image:action:propertyList:alternates:discoverabilityTitle:attributes:state:) instead.") API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// A command with alternates.
+ (instancetype)commandWithTitle:(NSString *)title
                           image:(nullable UIImage *)image
                          action:(SEL)action
                    propertyList:(nullable id)propertyList
                      alternates:(NSArray<UICommandAlternate *> *)alternates
    NS_SWIFT_UNAVAILABLE("Use init(title:image:action:propertyList:alternates:discoverabilityTitle:attributes:state:) instead.") API_AVAILABLE(ios(13.0), macCatalyst(13.1));

@end

/// The property list of the share command a system menu offers.
extern NSString *const UICommandTagShare API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);

NS_ASSUME_NONNULL_END
