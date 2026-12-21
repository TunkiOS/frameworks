#import <Foundation/Foundation.h>
#import <AppKit/NSControl.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSColor;
@class NSImage;

NS_ASSUME_NONNULL_BEGIN

/// A control that shows a color and, while active, takes the colors the user
/// picks. Its value is its color. It has no cell.
NS_SWIFT_UI_ACTOR
@interface NSColorWell : NSControl

/// Makes a white, bordered well with the frame.
- (instancetype)initWithFrame:(NSRect)frameRect NS_DESIGNATED_INITIALIZER;
/// Makes a white, bordered well with an empty frame.
- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// Makes a well of the style, at that style's size.
+ (instancetype)colorWellWithStyle:(NSColorWellStyle)style NS_SWIFT_NAME(colorWell(style:));
/// Makes the well inactive.
- (void)deactivate;
/// Makes the well active; an exclusive activation makes every other well inactive.
- (void)activate:(BOOL)exclusive;
/// Whether the well takes the colors the user picks.
@property (readonly, getter=isActive) BOOL active;
/// Fills the rectangle with the color.
- (void)drawWellInside:(NSRect)insideRect NS_SWIFT_NAME(drawWell(inside:));
/// Whether the well has a border.
@property (getter=isBordered) BOOL bordered;
/// Takes the color of the sender, if it has one and the well is enabled.
- (void)takeColorFrom:(nullable id)sender;
/// The color.
@property (copy) NSColor *color API_UNAVAILABLE(macCatalyst);
/// The look of the well.
@property (assign) NSColorWellStyle colorWellStyle;
/// The image of a well that shows one, or nil.
@property (strong, nullable) NSImage *image;
/// The object the pull-down action of an expanded well goes to; not retained.
@property (weak, nullable) id pulldownTarget;
/// The action of an expanded well's pull-down part, or nil.
@property (nullable) SEL pulldownAction;
/// Whether colors with transparency may be picked.
@property BOOL supportsAlpha;
/// The brightest a picked color may be, in multiples of standard white; 0 for no extended range.
@property CGFloat maximumLinearExposure;

@end

NS_ASSUME_NONNULL_END
