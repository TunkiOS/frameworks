#import <Foundation/Foundation.h>
#import <AppKit/NSTextFieldCell.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSView;

NS_ASSUME_NONNULL_BEGIN

/// The cell that draws a table column's title in the header: the header's
/// background with a separator at its right, the title, and the sort
/// indicator.
NS_SWIFT_UI_ACTOR
@interface NSTableHeaderCell : NSTextFieldCell

/// Makes a header cell holding "Field", in the 11 point system font.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a header cell holding the string, in the 11 point system font.
- (instancetype)initTextCell:(NSString *)string NS_DESIGNATED_INITIALIZER;
/// Makes a header cell showing an image.
- (instancetype)initImageCell:(nullable NSImage *)image NS_DESIGNATED_INITIALIZER;

/// Draws the sort indicator for a sort that is ascending or not, at the priority given (0 for the first sort).
- (void)drawSortIndicatorWithFrame:(NSRect)cellFrame inView:(NSView *)controlView ascending:(BOOL)ascending priority:(NSInteger)priority;
/// Where the sort indicator goes in the bounds.
- (NSRect)sortIndicatorRectForBounds:(NSRect)rect;

@end

NS_ASSUME_NONNULL_END
