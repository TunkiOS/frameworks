#import <Foundation/Foundation.h>
#import <AppKit/NSCell.h>

@class NSTextAttachment, NSTextContainer, NSLayoutManager, NSView, NSEvent;

NS_ASSUME_NONNULL_BEGIN

/// What draws a text attachment and handles clicks on it.
@protocol NSTextAttachmentCell <NSObject>
@required
/// Draws the attachment in the frame.
- (void)drawWithFrame:(NSRect)cellFrame inView:(nullable NSView *)controlView;
/// Whether the cell follows the mouse when clicked.
- (BOOL)wantsToTrackMouse;
/// Draws the attachment highlighted or not.
- (void)highlight:(BOOL)flag withFrame:(NSRect)cellFrame inView:(nullable NSView *)controlView;
/// Follows the mouse; whether it went up inside.
- (BOOL)trackMouse:(NSEvent *)theEvent inRect:(NSRect)cellFrame ofView:(nullable NSView *)controlView untilMouseUp:(BOOL)flag NS_SWIFT_NAME(trackMouse(with:in:of:untilMouseUp:));
/// The size the attachment takes in the text.
- (NSSize)cellSize;
/// Where the attachment sits from the baseline.
- (NSPoint)cellBaselineOffset;
/// The attachment the cell draws; not retained.
@property (assign, nullable) NSTextAttachment *attachment;
/// Draws the attachment of a character.
- (void)drawWithFrame:(NSRect)cellFrame inView:(nullable NSView *)controlView characterIndex:(NSUInteger)charIndex;
/// Draws the attachment of a character laid out by a layout manager.
- (void)drawWithFrame:(NSRect)cellFrame inView:(nullable NSView *)controlView characterIndex:(NSUInteger)charIndex layoutManager:(NSLayoutManager *)layoutManager;
/// Whether the cell follows the mouse for this event.
- (BOOL)wantsToTrackMouseForEvent:(NSEvent *)theEvent inRect:(NSRect)cellFrame ofView:(nullable NSView *)controlView atCharacterIndex:(NSUInteger)charIndex;
/// Follows the mouse for a character's attachment.
- (BOOL)trackMouse:(NSEvent *)theEvent inRect:(NSRect)cellFrame ofView:(nullable NSView *)controlView atCharacterIndex:(NSUInteger)charIndex untilMouseUp:(BOOL)flag NS_SWIFT_NAME(trackMouse(with:in:of:atCharacterIndex:untilMouseUp:));
/// The frame of the attachment in a line fragment.
- (NSRect)cellFrameForTextContainer:(NSTextContainer *)textContainer proposedLineFragment:(NSRect)lineFrag glyphPosition:(NSPoint)position characterIndex:(NSUInteger)charIndex;
@end

/// The usual attachment cell: an image cell as big as its image.
NS_SWIFT_UI_ACTOR
@interface NSTextAttachmentCell : NSCell <NSTextAttachmentCell>
@end

NS_ASSUME_NONNULL_END
