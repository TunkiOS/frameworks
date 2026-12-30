#import <Foundation/Foundation.h>
#import <AppKit/NSActionCell.h>
#import <AppKit/NSImageCell.h>

@class NSColor;
@class NSSound;
@class NSFont;

NS_ASSUME_NONNULL_BEGIN

/// The ways a button behaves when it is pressed and in what it shows.
typedef NS_ENUM(NSUInteger, NSButtonType) {
    /// Lights while pressed and then returns to its state.
    NSButtonTypeMomentaryLight = 0,
    /// Stays pushed in until it is pressed again.
    NSButtonTypePushOnPushOff = 1,
    /// Alternates between two states, showing the alternate title and image in the second.
    NSButtonTypeToggle = 2,
    /// A check box.
    NSButtonTypeSwitch = 3,
    /// A radio button.
    NSButtonTypeRadio = 4,
    /// Shows the alternate title and image only while pressed.
    NSButtonTypeMomentaryChange = 5,
    /// Lights in its on state.
    NSButtonTypeOnOff = 6,
    /// Looks pushed in while pressed.
    NSButtonTypeMomentaryPushIn = 7,
    /// A button that sends its action repeatedly while held.
    NSButtonTypeAccelerator = 8,
    /// An accelerator with more than one level.
    NSButtonTypeMultiLevelAccelerator = 9,
} NS_SWIFT_NAME(NSButton.ButtonType);

/// The look of a button's bezel. Several old names stand for the same value as a newer one.
typedef NS_ENUM(NSUInteger, NSBezelStyle) {
    /// Whatever the system prefers for the button's size and place.
    NSBezelStyleAutomatic = 0,
    /// A push button.
    NSBezelStylePush = 1,
    /// A push button that may be taller.
    NSBezelStyleFlexiblePush = 2,
    /// A disclosure triangle.
    NSBezelStyleDisclosure = 5,
    /// A round button for a single glyph.
    NSBezelStyleCircular = 7,
    /// A help button, a circle with a question mark.
    NSBezelStyleHelpButton = 9,
    /// A small square button.
    NSBezelStyleSmallSquare = 10,
    /// A button for a window's toolbar.
    NSBezelStyleToolbar = 11,
    /// A button with rounded ends that acts from an accessory bar.
    NSBezelStyleAccessoryBarAction = 12,
    /// A button that narrows what an accessory bar shows, such as a scope button.
    NSBezelStyleAccessoryBar = 13,
    /// A push button that carries a disclosure triangle.
    NSBezelStylePushDisclosure = 14,
    /// A button that sits inline in text or a row, such as a count.
    NSBezelStyleBadge = 15,
    /// A button of glass.
    NSBezelStyleGlass API_AVAILABLE(macos(26.0)) = 16,
    /// A square bezel without a shadow.
    NSBezelStyleShadowlessSquare = 6,
    /// A square button of a textured look.
    NSBezelStyleTexturedSquare = 8,
    /// An older name for the push style.
    NSBezelStyleRounded = NSBezelStylePush,
    /// An older name for the flexible push style.
    NSBezelStyleRegularSquare = NSBezelStyleFlexiblePush,
    /// An older name for the toolbar style.
    NSBezelStyleTexturedRounded = NSBezelStyleToolbar,
    /// An older name for the accessory bar action style.
    NSBezelStyleRoundRect = NSBezelStyleAccessoryBarAction,
    /// An older name for the accessory bar style.
    NSBezelStyleRecessed = NSBezelStyleAccessoryBar,
    /// An older name for the push disclosure style.
    NSBezelStyleRoundedDisclosure = NSBezelStylePushDisclosure,
    /// An older name for the badge style.
    NSBezelStyleInline = NSBezelStyleBadge,
} NS_SWIFT_NAME(NSButton.BezelStyle);

/// Where a button's image sits next to its title.
typedef NS_ENUM(NSUInteger, NSCellImagePosition) {
    /// No image.
    NSNoImage NS_SWIFT_NAME(noImage) = 0,
    /// Only the image, with no title.
    NSImageOnly NS_SWIFT_NAME(imageOnly) = 1,
    /// The image to the left of the title.
    NSImageLeft NS_SWIFT_NAME(imageLeft) = 2,
    /// The image to the right of the title.
    NSImageRight NS_SWIFT_NAME(imageRight) = 3,
    /// The image below the title.
    NSImageBelow NS_SWIFT_NAME(imageBelow) = 4,
    /// The image above the title.
    NSImageAbove NS_SWIFT_NAME(imageAbove) = 5,
    /// The image behind the title.
    NSImageOverlaps NS_SWIFT_NAME(imageOverlaps) = 6,
    /// The image before the title in the reading direction.
    NSImageLeading NS_SWIFT_NAME(imageLeading) = 7,
    /// The image after the title in the reading direction.
    NSImageTrailing NS_SWIFT_NAME(imageTrailing) = 8,
} NS_SWIFT_NAME(NSControl.ImagePosition);

/// The cell of a button: its titles, images, key equivalent and bezel, and the
/// way it reacts to a press (its type). A button's value is its state: the
/// string, int and object values read and set the state, not the title.
NS_SWIFT_UI_ACTOR
@interface NSButtonCell : NSActionCell

/// Makes a push button cell titled "Button", with a border and a centered title.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a push button cell with the title.
- (instancetype)initTextCell:(NSString *)string NS_DESIGNATED_INITIALIZER;
/// Makes a push button cell for the image.
- (instancetype)initImageCell:(nullable NSImage *)image NS_DESIGNATED_INITIALIZER;
/// Makes a button cell from an archive: its title, type, bezel, key equivalent and images.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The state as an NSNumber. Setting it sets the state from a number, or from the leading integer of text; anything else reads as 0.
@property (nullable, copy) id objectValue;
/// The state as text: "0", "1" or "-1". Setting text with no leading number changes nothing.
@property (copy) NSString *stringValue;
/// The state as an int.
@property int intValue;
/// The state as an integer.
@property NSInteger integerValue;
/// The state as a float.
@property float floatValue;
/// The state as a double.
@property double doubleValue;
/// Yes: buttons are followed with the mouse.
@property (readonly) BOOL _compatTracksMouse;
/// The kind of button set last, as `NSButtonType` numbers it, for accessibility to read.
@property (readonly) NSInteger _compatButtonType;

/// The title shown in the off state: "Button" for a new cell.
@property (copy) NSString *title;
/// The title shown in the on state, or empty.
@property (copy) NSString *alternateTitle;
/// The image shown in the on state, or nil.
@property (nullable, strong) NSImage *alternateImage;
/// Where the image sits next to the title.
@property NSCellImagePosition imagePosition;
/// How the image is fitted. A new cell does not scale: it is NSImageScaleNone.
@property NSImageScaling imageScaling;
/// The key that presses the button, or empty.
@property (copy) NSString *keyEquivalent;
/// The modifier keys that go with the key equivalent.
@property NSEventModifierFlags keyEquivalentModifierMask;
/// The look of the bezel.
@property NSBezelStyle bezelStyle;
/// Whether the button draws nothing, and only acts.
@property (getter=isTransparent) BOOL transparent NS_SWIFT_NAME(isTransparent);
/// The color of the bezel, or nil for the system's.
@property (nullable, strong) NSColor *bezelColor API_UNAVAILABLE(macCatalyst);
/// Whether the bezel shows only while the pointer is over the button.
@property BOOL showsBorderOnlyWhileMouseInside;
/// What of the button changes with its state.
@property NSCellStyleMask showsStateBy;
/// What of the button changes while it is pressed.
@property NSCellStyleMask highlightsBy;
/// Sets how the button reacts to a press: what it shows by its state and what lights while pressed, and for a switch or radio button a plain look.
- (void)setButtonType:(NSButtonType)type;

/// The title as attributed text: the plain title in the cell's font, color and alignment unless an attributed one was set.
@property (copy) NSAttributedString *attributedTitle;
/// The alternate title as attributed text.
@property (copy) NSAttributedString *attributedAlternateTitle;
/// Whether the cell covers its frame: a bordered button with a background color does.
@property (readonly, getter=isOpaque) BOOL opaque;
/// Whether the image is drawn dimmed while the button is disabled.
@property BOOL imageDimsWhenDisabled;
/// The sound played when the button is pressed, or nil.
@property (nullable, strong) NSSound *sound;
/// The color behind a borderless button, or nil for none.
@property (nullable, copy) NSColor *backgroundColor API_UNAVAILABLE(macCatalyst);
/// Sets the delay before a held button repeats its action and the time between repeats.
- (void)setPeriodicDelay:(float)delay interval:(float)interval;
/// The delay before a held button repeats its action and the time between repeats.
- (void)getPeriodicDelay:(float *)delay interval:(float *)interval;
/// Clicks the button the cell belongs to, or highlights the cell and sends its action when it has no control.
- (void)performClick:(nullable id)sender;
/// Draws the bezel alone.
- (void)drawBezelWithFrame:(NSRect)frame inView:(NSView *)controlView;
/// Draws the image fitted into the frame.
- (void)drawImage:(NSImage *)image withFrame:(NSRect)frame inView:(NSView *)controlView;
/// Draws the title centered in the frame and answers the rectangle it took.
- (NSRect)drawTitle:(NSAttributedString *)title withFrame:(NSRect)frame inView:(NSView *)controlView;
/// The gradient of an old square button's bezel.
@property NSGradientType gradientType;
/// The font the key equivalent is shown in.
@property (nullable, strong) NSFont *keyEquivalentFont;
/// Sets the key equivalent's font by name and size.
- (void)setKeyEquivalentFont:(NSString *)fontName size:(CGFloat)fontSize;
/// Notes that the mouse entered a button that shows its border only while the mouse is inside.
- (void)mouseEntered:(NSEvent *)event NS_SWIFT_NAME(mouseEntered(with:));
/// Notes that the mouse left such a button.
- (void)mouseExited:(NSEvent *)event NS_SWIFT_NAME(mouseExited(with:));


@end

@interface NSButtonCell (NSDeprecated)
/// Sets the title with the first ampersand taken out.
- (void)setTitleWithMnemonic:(null_unspecified NSString *)stringWithAmpersand API_DEPRECATED("Mnemonics are not used on macOS. Set the title property directly instead.", macos(10.0,10.8));
/// Sets the alternate title with the first ampersand taken out.
- (void)setAlternateTitleWithMnemonic:(null_unspecified NSString *)stringWithAmpersand API_DEPRECATED("Mnemonics are not used on macOS. Set the alternateTitle property directly instead.", macos(10.0,10.8));
/// Does nothing: macOS does not use mnemonics.
- (void)setAlternateMnemonicLocation:(NSUInteger)location API_DEPRECATED("Mnemonics are not used on macOS. Calling this method has no effect.", macos(10.0,10.8));
/// Always NSNotFound.
- (NSUInteger)alternateMnemonicLocation API_DEPRECATED("Mnemonics are not used on macOS. This property always returns NSNotFound.", macos(10.0,10.8));
/// Always empty.
- (null_unspecified NSString *)alternateMnemonic API_DEPRECATED("Mnemonics are not used on macOS. This property always returns an empty string.", macos(10.0,10.8));
@end

NS_ASSUME_NONNULL_END
