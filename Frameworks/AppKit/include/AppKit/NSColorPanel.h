#import <Foundation/Foundation.h>
#import <AppKit/NSPanel.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSColor;
@class NSColorList;
@class NSEvent;
@class NSView;

NS_ASSUME_NONNULL_BEGIN

/// The application's one color panel. It keeps the color and the panel's
/// settings, and sends its action to its target as the color changes; it is
/// not drawn here.
NS_SWIFT_UI_ACTOR
@interface NSColorPanel : NSPanel

/// Makes a color panel; programs use the shared one.
- (instancetype)initWithContentRect:(NSRect)contentRect
                          styleMask:(NSWindowStyleMask)style
                            backing:(NSBackingStoreType)backingStoreType
                              defer:(BOOL)flag
                             screen:(nullable NSScreen *)screen NS_DESIGNATED_INITIALIZER;

/// The color panel, made on first use.
@property (class, readonly, strong) NSColorPanel *sharedColorPanel NS_SWIFT_NAME(shared);
/// Whether the color panel has been made.
@property (class, readonly) BOOL sharedColorPanelExists;
/// Sets the pickers the panel will offer.
+ (void)setPickerMask:(NSColorPanelOptions)mask;
/// Sets the picker the panel will show when it is made.
+ (void)setPickerMode:(NSColorPanelMode)mode;
/// Answers no: colors are not dragged here.
+ (BOOL)dragColor:(NSColor *)color withEvent:(NSEvent *)event fromView:(NSView *)sourceView NS_SWIFT_NAME(dragColor(_:with:from:)) API_UNAVAILABLE(macCatalyst);
/// Whether the action goes out as the color changes rather than when it is set.
@property (getter=isContinuous) BOOL continuous;
/// Whether the panel offers transparency.
@property BOOL showsAlpha;
/// The picker shown.
@property NSColorPanelMode mode;
/// The color; setting it sends the action.
@property (copy) NSColor *color API_UNAVAILABLE(macCatalyst);
/// The color's opacity, 1 without transparency.
@property (readonly) CGFloat alpha;
/// The brightest a picked color may be, in multiples of standard white; 0 for no extended range.
@property CGFloat maximumLinearExposure;
/// A view the panel shows below its pickers, or nil.
@property (strong, nullable) NSView *accessoryView;
/// Sets the action sent when the color changes.
- (void)setAction:(nullable SEL)selector;
/// Sets the object the action goes to; not retained.
- (void)setTarget:(nullable id)target;
/// Offers the list's colors in the panel.
- (void)attachColorList:(NSColorList *)colorList NS_SWIFT_NAME(attachColorList(_:));
/// Stops offering the list's colors.
- (void)detachColorList:(NSColorList *)colorList NS_SWIFT_NAME(detachColorList(_:));

@end

NS_ASSUME_NONNULL_END
