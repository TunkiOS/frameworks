#import <Foundation/Foundation.h>
#import <AppKit/NSCell.h>

@class NSImage;
@class NSColor;
@class NSView;

NS_ASSUME_NONNULL_BEGIN

/// The cell that shows a row of a browser column: a leaf, or a branch that
/// opens another column.
NS_SWIFT_UI_ACTOR
@interface NSBrowserCell : NSCell

/// Makes an empty cell.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a cell showing the text.
- (instancetype)initTextCell:(NSString *)string NS_DESIGNATED_INITIALIZER;
/// Makes a cell showing the image.
- (instancetype)initImageCell:(nullable NSImage *)image NS_DESIGNATED_INITIALIZER;
/// Makes a cell from an archive.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The arrow shown on a branch; none here.
@property (class, readonly, nullable, strong) NSImage *branchImage;
/// The arrow shown on a selected branch; none here.
@property (class, readonly, nullable, strong) NSImage *highlightedBranchImage;
/// Whether the row has no column under it.
@property (getter=isLeaf) BOOL leaf;
/// Whether the row's contents are loaded.
@property (getter=isLoaded) BOOL loaded;
/// Unhighlights the cell and turns it off.
- (void)reset;
/// Highlights the cell and turns it on.
- (void)set;
/// The image shown while the cell is highlighted.
@property (nullable, strong) NSImage *alternateImage;
/// The color a selected row is drawn in.
- (nullable NSColor *)highlightColorInView:(nonnull NSView *)controlView API_UNAVAILABLE(macCatalyst);
/// The image shown in the cell.
@property(strong, nullable) NSImage *image API_UNAVAILABLE(macCatalyst);

@end

NS_ASSUME_NONNULL_END
