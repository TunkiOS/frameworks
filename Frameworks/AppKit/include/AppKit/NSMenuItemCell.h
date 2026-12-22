#import <Foundation/Foundation.h>
#import <AppKit/NSButtonCell.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSMenuItem, NSView;

NS_ASSUME_NONNULL_BEGIN

/// A button cell that shows a menu item: its title and image come from the
/// item. It is the base of the pop-up button's cell.
NS_SWIFT_UI_ACTOR
@interface NSMenuItemCell : NSButtonCell

/// Makes a cell with no item.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a cell with no item, titled with the text.
- (instancetype)initTextCell:(NSString *)string NS_DESIGNATED_INITIALIZER;

/// The item the cell shows, or nil.
@property (strong, nullable) NSMenuItem *menuItem;
/// Whether the cell's sizes must be worked out again before it is drawn.
@property BOOL needsSizing;
/// Works out the sizes, clearing needsSizing.
- (void)calcSize;
/// Whether the cell must be drawn again.
@property BOOL needsDisplay;

/// Makes a cell with no item from an archive.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The width of the state column: the widest of the item's state images, or 0 with no item.
@property (readonly) CGFloat stateImageWidth;
/// The width of the item's image, or 0.
@property (readonly) CGFloat imageWidth;
/// The width the item's title takes, with a little room after it, or 0 with no item.
@property (readonly) CGFloat titleWidth;
/// The width of the key equivalent; the menu draws key equivalents itself, so 0.
@property (readonly) CGFloat keyEquivalentWidth;
/// Where the image for the item's state goes, centered in the state column; empty when the state has no image.
- (NSRect)stateImageRectForBounds:(NSRect)cellFrame;
/// Where the title goes, after the state column and the image, centered top to bottom.
- (NSRect)titleRectForBounds:(NSRect)cellFrame;
/// Where the key equivalent goes; empty, as the menu draws it.
- (NSRect)keyEquivalentRectForBounds:(NSRect)cellFrame;
/// Draws a separator's line across the middle of the frame.
- (void)drawSeparatorItemWithFrame:(NSRect)cellFrame inView:(NSView *)controlView;
/// Draws the image for the item's state.
- (void)drawStateImageWithFrame:(NSRect)cellFrame inView:(NSView *)controlView;
/// Draws the item's image.
- (void)drawImageWithFrame:(NSRect)cellFrame inView:(NSView *)controlView;
/// Draws the item's title, dimmed when the item is disabled.
- (void)drawTitleWithFrame:(NSRect)cellFrame inView:(NSView *)controlView;
/// Draws the key equivalent; nothing, as the menu draws it.
- (void)drawKeyEquivalentWithFrame:(NSRect)cellFrame inView:(NSView *)controlView;
/// Fills the frame with the selection color while the cell is highlighted.
- (void)drawBorderAndBackgroundWithFrame:(NSRect)cellFrame inView:(NSView *)controlView;
/// The item's tag; 0 with no item, where setting it does nothing.
@property NSInteger tag;

@end

NS_ASSUME_NONNULL_END
