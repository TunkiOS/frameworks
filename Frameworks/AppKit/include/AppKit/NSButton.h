#import <Foundation/Foundation.h>
#import <AppKit/NSControl.h>
#import <AppKit/NSButtonCell.h>
#import <AppKit/NSUserInterfaceCompression.h>

@class NSImage;
@class NSColor;
@class NSSound;

NS_ASSUME_NONNULL_BEGIN

/// A push button, check box or radio button, by its type. Its value is its
/// state. A click toggles the state, whatever the type, except that a radio
/// button only turns on, and turns off the radio buttons beside it that share
/// its action; and then sends the action. Pressing the key equivalent does
/// the same as a click.
NS_SWIFT_UI_ACTOR
@interface NSButton : NSControl

/// Makes a push button with the frame, titled "Button".
- (instancetype)initWithFrame:(NSRect)frameRect NS_DESIGNATED_INITIALIZER;
/// Makes a push button with an empty frame, titled "Button".
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a button from an archive, with the button cell it was archived with.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// A push button with the title, target and action.
+ (NSButton *)buttonWithTitle:(NSString *)title target:(nullable id)target action:(nullable SEL)action NS_SWIFT_NAME(button(title:target:action:));
/// A button showing the image.
+ (NSButton *)buttonWithImage:(NSImage *)image target:(nullable id)target action:(nullable SEL)action NS_SWIFT_NAME(button(image:target:action:));
/// A button showing a title and an image.
+ (NSButton *)buttonWithTitle:(NSString *)title image:(NSImage *)image target:(nullable id)target action:(nullable SEL)action NS_SWIFT_NAME(button(title:image:target:action:));
/// A check box with the title.
+ (NSButton *)checkboxWithTitle:(NSString *)title target:(nullable id)target action:(nullable SEL)action NS_SWIFT_NAME(checkbox(title:target:action:));
/// A radio button with the title.
+ (NSButton *)radioButtonWithTitle:(NSString *)title target:(nullable id)target action:(nullable SEL)action NS_SWIFT_NAME(radioButton(title:target:action:));

/// The title; "Button" for a new button.
@property (copy) NSString *title;
/// The title shown in the on state.
@property (copy) NSString *alternateTitle;
/// The image, or nil. A button that shows no image starts showing it, with the title if there is one, when it gets one.
@property (nullable, strong) NSImage *image;
/// The image shown in the on state, or nil.
@property (nullable, strong) NSImage *alternateImage;
/// Where the image sits next to the title.
@property NSCellImagePosition imagePosition;
/// How the image is fitted.
@property NSImageScaling imageScaling;
/// Off, on or mixed. Without allowsMixedState, any nonzero number is on.
@property NSControlStateValue state;
/// Whether the button may be in the mixed state.
@property BOOL allowsMixedState;
/// Moves to the state that follows the current one.
- (void)setNextState;
/// The key that presses the button, or empty.
@property (copy) NSString *keyEquivalent;
/// The modifier keys that go with the key equivalent. A shift key held that the mask does not name is ignored.
@property NSEventModifierFlags keyEquivalentModifierMask;
/// The look of the bezel.
@property NSBezelStyle bezelStyle;
/// Whether the button has a border.
@property (getter=isBordered) BOOL bordered NS_SWIFT_NAME(isBordered);
/// Whether the button draws nothing, and only acts.
@property (getter=isTransparent) BOOL transparent NS_SWIFT_NAME(isTransparent);
/// The color of the bezel, or nil for the system's.
@property (nullable, copy) NSColor *bezelColor API_UNAVAILABLE(macCatalyst);
/// Whether the bezel shows only while the pointer is over the button.
@property BOOL showsBorderOnlyWhileMouseInside;
/// Sets how the button reacts to a press. A check box or radio button loses its border, puts its image first and aligns by the reading direction.
- (void)setButtonType:(NSButtonType)type;
/// Shows the button pressed or not.
- (void)highlight:(BOOL)flag;

/// Yes: a button reacts to the click that brings its window forward.
- (BOOL)acceptsFirstMouse:(nullable NSEvent *)event NS_SWIFT_NAME(acceptsFirstMouse(for:));
/// Yes: a button's coordinates start at the top.
@property (readonly, getter=isFlipped) BOOL flipped NS_SWIFT_NAME(isFlipped);
/// Clicks the button: the state moves on, then the action is sent while the button shows pressed. Nothing happens if it is disabled.
- (void)performClick:(nullable id)sender;
/// Clicks the button if the event is its key equivalent, and answers whether it was.
- (BOOL)performKeyEquivalent:(NSEvent *)event NS_SWIFT_NAME(performKeyEquivalent(with:));

/// The title with its font, color and paragraph style.
@property (copy) NSAttributedString *attributedTitle;
/// The on state's title with its font, color and paragraph style.
@property (copy) NSAttributedString *attributedAlternateTitle;
/// Whether the button's action destroys something, so that it is not chosen by default.
@property BOOL hasDestructiveAction API_AVAILABLE(macos(11.0));
/// The sound played when the button is clicked, or nil.
@property (nullable, strong) NSSound *sound;
/// Whether a drag that rests over the button clicks it.
@property (getter=isSpringLoaded) BOOL springLoaded API_AVAILABLE(macos(10.10.3));
/// The number of pressure levels of a multi-level accelerator button, from 1 to 5.
@property NSInteger maxAcceleratorLevel API_AVAILABLE(macos(10.10.3));
/// Sets the delay before a held button repeats its action and the time between repeats.
- (void)setPeriodicDelay:(float)delay interval:(float)interval;
/// The delay before a held button repeats its action and the time between repeats.
- (void)getPeriodicDelay:(float *)delay interval:(float *)interval;
/// The color a borderless button tints its template image and text with, or nil.
@property (nullable, copy) NSColor *contentTintColor API_AVAILABLE(macos(10.14)) API_UNAVAILABLE(macCatalyst);
/// How strongly the button shows its tint.
@property NSTintProminence tintProminence API_AVAILABLE(macos(26.0));
/// Whether the image stays next to the title rather than at the edge of a wider button.
@property BOOL imageHugsTitle API_AVAILABLE(macos(10.12));
/// The configuration a symbol image is drawn with, or nil.
@property (nullable, copy) NSImageSymbolConfiguration *symbolConfiguration API_AVAILABLE(macos(11.0));
/// Applies the first of the options that lets the button fit, in order.
- (void)compressWithPrioritizedCompressionOptions:(NSArray<NSUserInterfaceCompressionOptions *> *)prioritizedOptions API_AVAILABLE(macos(10.13));
/// The smallest size the button takes with the options applied.
- (NSSize)minimumSizeWithPrioritizedCompressionOptions:(NSArray<NSUserInterfaceCompressionOptions *> *)prioritizedOptions API_AVAILABLE(macos(10.13));
/// The options last applied.
@property (readonly, copy) NSUserInterfaceCompressionOptions *activeCompressionOptions API_AVAILABLE(macos(10.13));
/// The shape of the border.
@property NSControlBorderShape borderShape API_AVAILABLE(macos(26.0));

@end

@interface NSButton (NSDeprecated)
/// Sets the title with the first ampersand taken out.
- (void)setTitleWithMnemonic:(null_unspecified NSString *)stringWithAmpersand API_DEPRECATED("Mnemonics are not used on macOS. Set the title property directly instead.", macos(10.0,10.8));
@end

NS_ASSUME_NONNULL_END
