#import <UIKit/UIControl.h>
#import <UIKit/UIButtonConfiguration.h>
#import <UIKit/UIStringDrawing.h>

NS_ASSUME_NONNULL_BEGIN

@class UIImage, UIFont, UIColor, UIImageView, UILabel, UIImageSymbolConfiguration, UIMenu;

/// The kinds of button.
typedef NS_ENUM(NSInteger, UIButtonType) {
    /// A button that draws only what it is given.
    UIButtonTypeCustom = 0,
    /// A button with the system's look: tinted text.
    UIButtonTypeSystem API_AVAILABLE(ios(7.0)),
    UIButtonTypeDetailDisclosure,
    UIButtonTypeInfoLight,
    UIButtonTypeInfoDark,
    UIButtonTypeContactAdd,
    /// A button for the TV's focus look.
    UIButtonTypePlain API_AVAILABLE(tvos(11.0)) API_UNAVAILABLE(ios, watchos),
    /// A button that closes something.
    UIButtonTypeClose API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(tvos, watchos),
    /// The older name of the system button.
    UIButtonTypeRoundedRect = UIButtonTypeSystem
} API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIButton.ButtonType);

/// What a button does in its context, which can change its look.
typedef NS_ENUM(NSInteger, UIButtonRole) {
    UIButtonRoleNormal,
    /// The main choice.
    UIButtonRolePrimary,
    /// The choice that backs out.
    UIButtonRoleCancel,
    /// The choice that destroys something.
    UIButtonRoleDestructive
} API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIButton.Role);

/// A block a button calls to bring its configuration up to date with its state.
typedef void (^UIButtonConfigurationUpdateHandler)(__kindof UIButton *button) NS_SWIFT_NAME(UIButton.ConfigurationUpdateHandler) API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);

/// A control that sends its primary action when tapped, showing a title and
/// an image, each kept per state, or a configuration.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(watchos)
@interface UIButton : UIControl

- (instancetype)init NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithFrame:(CGRect)frame NS_DESIGNATED_INITIALIZER;
/// Reading a button from an archive is not written yet.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// Shows an action's title and image as the normal state's.
- (void)_compatShowAction:(UIAction *)action NS_SWIFT_NAME(_compatShow(_:));
/// The values behind the font, line break mode and title shadow offset, which Swift cannot see on Mac Catalyst.
@property (nonatomic, strong, setter=_compatSetTitleFont:) UIFont *_compatTitleFont NS_SWIFT_NAME(_compatTitleFont);
@property (nonatomic, setter=_compatSetTitleLineBreakMode:) NSLineBreakMode _compatTitleLineBreakMode NS_SWIFT_NAME(_compatTitleLineBreakMode);
@property (nonatomic, setter=_compatSetTitleShadowOffset:) CGSize _compatTitleShadowOffset NS_SWIFT_NAME(_compatTitleShadowOffset);
/// Makes the button the kind of a type; the factories call it.
- (void)_compatSetButtonType:(UIButtonType)buttonType NS_SWIFT_NAME(_compatSetButtonType(_:));

/// The look of the button; nil for the older title and image per state.
@property (nonatomic, readwrite, copy, nullable) UIButtonConfiguration *configuration NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
/// Asks for `updateConfiguration` to run.
- (void)setNeedsUpdateConfiguration API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
/// Brings the configuration up to date with the state; then calls the update handler.
- (void)updateConfiguration API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
/// Called when the configuration needs to follow a change of state.
@property (nonatomic, readwrite, copy, nullable) UIButtonConfigurationUpdateHandler configurationUpdateHandler API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
/// Whether a change of state updates the configuration by itself; YES to start with.
@property (nonatomic, readwrite, assign) BOOL automaticallyUpdatesConfiguration API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);

/// The kind of button it was made as.
@property (nonatomic, readonly) UIButtonType buttonType;
/// What the button does in its context.
@property (nonatomic) UIButtonRole role API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// Whether the pointer changes the button's look as it moves over it.
@property (nonatomic, readwrite, assign, getter=isPointerInteractionEnabled) BOOL pointerInteractionEnabled API_AVAILABLE(ios(13.4)) API_UNAVAILABLE(watchos, tvos);
/// A menu shown by a long press, or by a tap if it shows as the primary action.
@property (nonatomic, readwrite, copy, nullable) UIMenu *menu API_AVAILABLE(ios(14.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// Whether the primary action toggles the selection.
@property (nonatomic, readwrite, assign) BOOL changesSelectionAsPrimaryAction API_AVAILABLE(ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos);

/// Values per state; a state without its own shows the normal state's, and a
/// highlighted state that is not selected the highlighted one's first.
- (void)setTitle:(nullable NSString *)title forState:(UIControlState)state;
- (void)setTitleColor:(nullable UIColor *)color forState:(UIControlState)state;
- (void)setTitleShadowColor:(nullable UIColor *)color forState:(UIControlState)state;
- (void)setImage:(nullable UIImage *)image forState:(UIControlState)state;
- (void)setBackgroundImage:(nullable UIImage *)image forState:(UIControlState)state;
- (void)setAttributedTitle:(nullable NSAttributedString *)title forState:(UIControlState)state API_AVAILABLE(ios(6.0));
- (nullable NSString *)titleForState:(UIControlState)state;
- (nullable UIColor *)titleColorForState:(UIControlState)state;
- (nullable UIColor *)titleShadowColorForState:(UIControlState)state;
- (nullable UIImage *)imageForState:(UIControlState)state;
- (nullable UIImage *)backgroundImageForState:(UIControlState)state;
- (nullable NSAttributedString *)attributedTitleForState:(UIControlState)state API_AVAILABLE(ios(6.0));

/// The values of the current state.
@property (nullable, nonatomic, readonly, strong) NSString *currentTitle;
@property (nonatomic, readonly, strong) UIColor *currentTitleColor;
@property (nullable, nonatomic, readonly, strong) UIColor *currentTitleShadowColor;
@property (nullable, nonatomic, readonly, strong) UIImage *currentImage;
@property (nullable, nonatomic, readonly, strong) UIImage *currentBackgroundImage;
@property (nullable, nonatomic, readonly, strong) NSAttributedString *currentAttributedTitle API_AVAILABLE(ios(6.0));

/// The tint, inherited from the superviews unless set; a system button's titles and configuration colors take it.
@property (null_resettable, nonatomic, strong) UIColor *tintColor API_AVAILABLE(ios(5.0));

@end

@interface UIButton (UIButtonFactories)

/// Makes a custom button that runs an action for its primary action, showing the action's title and image.
- (instancetype)initWithFrame:(CGRect)frame primaryAction:(nullable UIAction *)primaryAction API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// A button of a type.
+ (instancetype)buttonWithType:(UIButtonType)buttonType API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(watchos);
/// A system button showing an image, sending an action to a target.
+ (instancetype)systemButtonWithImage:(UIImage *)image target:(nullable id)target action:(nullable SEL)action API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos);
/// A system button that runs an action, showing its title and image.
+ (instancetype)systemButtonWithPrimaryAction:(nullable UIAction *)primaryAction NS_SWIFT_UNAVAILABLE("Prefer init(type:primaryAction:)") API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// A button of a type that runs an action, showing its title and image.
+ (instancetype)buttonWithType:(UIButtonType)buttonType primaryAction:(nullable UIAction *)primaryAction NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos);
/// A system button with a configuration that runs an action.
+ (instancetype)buttonWithConfiguration:(UIButtonConfiguration *)configuration primaryAction:(nullable UIAction *)primaryAction NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);

@end

@interface UIButton (UIButtonDeprecated)

/// The title's font.
@property (nonatomic, strong) UIFont *font API_DEPRECATED("Specify an attributed title with a custom font", ios(2.0, 3.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
/// How a title too long for the button is cut.
@property (nonatomic) NSLineBreakMode lineBreakMode API_DEPRECATED("Specify an attributed title with a customized paragraph style", ios(2.0, 3.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
/// The offset of the title's shadow.
@property (nonatomic) CGSize titleShadowOffset API_DEPRECATED("Specify an attributed title with a customized shadow style", ios(2.0, 3.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);

@end

@interface UIButton (UIButtonLayout)

/// The space around the image and title together.
@property (nonatomic) UIEdgeInsets contentEdgeInsets API_DEPRECATED("This property is ignored when using UIButtonConfiguration", ios(2.0,15.0), tvos(2.0,15.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
/// Moves the title.
@property (nonatomic) UIEdgeInsets titleEdgeInsets API_DEPRECATED("This property is ignored when using UIButtonConfiguration", ios(2.0, 15.0), tvos(2.0, 15.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
/// Moves the image.
@property (nonatomic) UIEdgeInsets imageEdgeInsets API_DEPRECATED("This property is ignored when using UIButtonConfiguration", ios(2.0, 15.0), tvos(2.0, 15.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
/// Whether the title's shadow flips while highlighted.
@property (nonatomic) BOOL reversesTitleShadowWhenHighlighted API_DEPRECATED("This property is ignored when using UIButtonConfiguration, you may customize to replicate this behavior via a configurationUpdateHandler", ios(2.0, 15.0), tvos(2.0, 15.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
/// Whether the image darkens while highlighted.
@property (nonatomic) BOOL adjustsImageWhenHighlighted API_DEPRECATED("This property is ignored when using UIButtonConfiguration, you may customize to replicate this behavior via a configurationUpdateHandler", ios(2.0, 15.0), tvos(2.0, 15.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
/// Whether the image fades while disabled.
@property (nonatomic) BOOL adjustsImageWhenDisabled API_DEPRECATED("This property is ignored when using UIButtonConfiguration, you may customize to replicate this behavior via a configurationUpdateHandler", ios(2.0, 15.0), tvos(2.0, 15.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
/// Whether a glow shows while highlighted.
@property (nonatomic) BOOL showsTouchWhenHighlighted API_DEPRECATED("This property is ignored when using UIButtonConfiguration", ios(2.0, 15.0), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos);

/// Where the background image goes: the bounds.
- (CGRect)backgroundRectForBounds:(CGRect)bounds API_DEPRECATED("Override layoutSubviews, call super, and position views as you desire.", ios(2.0, 15.0), tvos(2.0, 15.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
/// Where the content goes: the bounds less the content insets.
- (CGRect)contentRectForBounds:(CGRect)bounds API_DEPRECATED("Override layoutSubviews, call super, and position views as you desire.", ios(2.0, 15.0), tvos(2.0, 15.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
/// Where the title goes in the content, after the image.
- (CGRect)titleRectForContentRect:(CGRect)contentRect API_DEPRECATED("Override layoutSubviews, call super, and position views as you desire.", ios(2.0, 15.0), tvos(2.0, 15.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
/// Where the image goes in the content, before the title.
- (CGRect)imageRectForContentRect:(CGRect)contentRect API_DEPRECATED("Override layoutSubviews, call super, and position views as you desire.", ios(2.0, 15.0), tvos(2.0, 15.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);

@end

NS_ASSUME_NONNULL_END
