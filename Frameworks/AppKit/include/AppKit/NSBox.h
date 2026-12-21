#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSView.h>

@class NSColor;
@class NSFont;

NS_ASSUME_NONNULL_BEGIN

/// A view that groups a content view inside margins and a border, with an
/// optional title above or below it; a separator box draws a line instead.
NS_SWIFT_UI_ACTOR
@interface NSBox : NSView

/// Makes a box with the frame and an empty content view laid out inside it.
- (instancetype)initWithFrame:(NSRect)frameRect NS_DESIGNATED_INITIALIZER;
/// The kind of box: primary, secondary, separator or custom.
@property NSBoxType boxType;
/// Where the title sits, or that there is none.
@property NSTitlePosition titlePosition;
/// The title's text.
@property (copy) NSString *title;
/// The title's font.
@property (strong) NSFont *titleFont;
/// The rectangle the border goes around, in the box's coordinates.
@property (readonly) NSRect borderRect;
/// The rectangle the title is drawn in; empty when no title shows.
@property (readonly) NSRect titleRect;
/// The cell that holds and draws the title.
@property (readonly, strong) id titleCell;
/// The space between the border and the content view, across and down.
@property NSSize contentViewMargins;
/// Resizes the box to fit its content view's subviews and its title.
- (void)sizeToFit;
/// Sets the frame so that the content view has the frame given, in the superview's coordinates.
- (void)setFrameFromContentFrame:(NSRect)contentFrame;
/// The view inside the box's margins.
@property (strong, nullable) __kindof NSView *contentView;
/// Whether the box draws nothing of its own.
@property (getter=isTransparent) BOOL transparent;
/// A custom box's border width.
@property CGFloat borderWidth;
/// A custom box's corner radius.
@property CGFloat cornerRadius;
/// A custom box's border colour.
@property (copy) NSColor *borderColor API_UNAVAILABLE(macCatalyst);
/// A custom box's fill colour.
@property (copy) NSColor *fillColor API_UNAVAILABLE(macCatalyst);

@end

@interface NSBox (NSDeprecated)
/// The border's style; it does not change the box's layout.
@property NSBorderType borderType;
@end

/// Members the SDK deprecated before Swift could call them; written in Objective-C.
@interface NSBox (NSBoxDeprecated)
/// Sets the title to the string less its first ampersand, which once marked a keyboard mnemonic.
- (void)setTitleWithMnemonic:(null_unspecified NSString *)stringWithAmpersand API_DEPRECATED("", macos(10.0,10.8));
@end

NS_ASSUME_NONNULL_END
