#import <UIKit/UICommand.h>
#import <UIKit/UIResponder.h>

NS_ASSUME_NONNULL_BEGIN

/// A command chosen by pressing a key with modifier keys, as well as from a menu.
API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIKeyCommand : UICommand

/// A key command with no key, no title and an action that does nothing.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Reads a key command from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The text the command shows.
@property (nonatomic, copy) NSString *title API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The picture next to the title.
@property (nullable, nonatomic, copy) UIImage *image API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// A longer title, shown where the key commands are listed.
@property (nullable, nonatomic, copy) NSString *discoverabilityTitle API_AVAILABLE(ios(9.0));
/// The action sent when the keys are pressed. The SDK makes it nullable
/// here; it is declared as UICommand's is, since Swift cannot override a
/// property with an optional one, and a key command always has an action.
@property (nonatomic, readonly) SEL action;
/// A value that tells commands with the same action apart.
@property (nullable, nonatomic, readonly) id propertyList API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// How the command behaves and looks.
@property (nonatomic) UIMenuElementAttributes attributes API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// Whether the command shows a check mark.
@property (nonatomic) UIMenuElementState state API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The other titles and actions offered while modifier keys are held.
@property (nonatomic, readonly) NSArray<UICommandAlternate *> *alternates API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The key, as the characters it types or one of the UIKeyInput names.
@property (nullable, nonatomic, readonly) NSString *input;
/// The modifier keys held with it.
@property (nonatomic, readonly) UIKeyModifierFlags modifierFlags;
/// Whether the command wins over what the system does with the same keys.
@property (nonatomic) BOOL wantsPriorityOverSystemBehavior API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos);
/// Whether the keys may be changed to suit the keyboard's layout.
@property (nonatomic) BOOL allowsAutomaticLocalization API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos);
/// Whether the keys may be swapped for their mirror images in right-to-left layouts.
@property (nonatomic) BOOL allowsAutomaticMirroring API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos);

/// Gives a new key command its values; the class factories and Swift's
/// initializer call it.
- (void)_compatConfigureWithTitle:(NSString *)title
                            image:(nullable UIImage *)image
                           action:(SEL)action
                            input:(NSString *)input
                    modifierFlags:(UIKeyModifierFlags)modifierFlags
                     propertyList:(nullable id)propertyList
                       alternates:(NSArray<UICommandAlternate *> *)alternates NS_SWIFT_NAME(_compatConfigure(title:image:action:input:modifierFlags:propertyList:alternates:));

@end

/// The class factories; Swift imports the last two as initializers.
@interface UIKeyCommand (UIKeyCommandFactories)

/// A key command with a title, no alternates.
+ (instancetype)commandWithTitle:(NSString *)title
                           image:(nullable UIImage *)image
                          action:(SEL)action
                           input:(NSString *)input
                   modifierFlags:(UIKeyModifierFlags)modifierFlags
                    propertyList:(nullable id)propertyList
    NS_SWIFT_UNAVAILABLE("Use init(title:image:action:input:modifierFlags:propertyList:alternates:discoverabilityTitle:attributes:state:) instead.") API_UNAVAILABLE(watchos) API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// A key command with a title and alternates.
+ (instancetype)commandWithTitle:(NSString *)title
                           image:(nullable UIImage *)image
                          action:(SEL)action
                           input:(NSString *)input
                   modifierFlags:(UIKeyModifierFlags)modifierFlags
                    propertyList:(nullable id)propertyList
                      alternates:(NSArray<UICommandAlternate *> *)alternates
    NS_SWIFT_UNAVAILABLE("Use init(title:image:action:input:modifierFlags:propertyList:alternates:discoverabilityTitle:attributes:state:) instead.") API_UNAVAILABLE(watchos) API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// A key command with no title.
+ (instancetype)keyCommandWithInput:(NSString *)input modifierFlags:(UIKeyModifierFlags)modifierFlags action:(SEL)action API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// A key command with no title and a discoverability title.
+ (instancetype)keyCommandWithInput:(NSString *)input modifierFlags:(UIKeyModifierFlags)modifierFlags action:(SEL)action discoverabilityTitle:(NSString *)discoverabilityTitle API_DEPRECATED_WITH_REPLACEMENT("keyCommandWithInput:modifierFlags:action:", ios(9.0, 13.0)) API_UNAVAILABLE(visionos, watchos);

+ (instancetype)commandWithTitle:(NSString *)title
                           image:(nullable UIImage *)image
                          action:(SEL)action
                    propertyList:(nullable id)propertyList NS_UNAVAILABLE;
+ (instancetype)commandWithTitle:(NSString *)title
                           image:(nullable UIImage *)image
                          action:(SEL)action
                    propertyList:(nullable id)propertyList
                      alternates:(NSArray<UICommandAlternate *> *)alternates NS_UNAVAILABLE;

@end

/// The key commands a responder offers.
@interface UIResponder (UIResponderKeyCommands)

/// The key commands the responder handles; none unless a subclass gives some.
@property (nullable, nonatomic, readonly) NSArray<UIKeyCommand *> *keyCommands API_AVAILABLE(ios(7.0));

@end

NS_ASSUME_NONNULL_END
