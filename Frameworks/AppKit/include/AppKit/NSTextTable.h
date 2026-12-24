#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSColor, NSView, NSTextContainer, NSLayoutManager, NSTextTable;

NS_ASSUME_NONNULL_BEGIN

// Mac Catalyst has these from UIKit's headers, as with the SDK: they are declared here for macOS only.
#if !TARGET_OS_IPHONE

/// A box around paragraphs: its size, the widths of its padding, border and
/// margin on each edge, its border colors and background. Text is laid out
/// in the box's content rectangle.
@interface NSTextBlock : NSObject <NSSecureCoding, NSCopying>
/// A block with no sizes set.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Reads a block written by encodeWithCoder:: its sizes, widths and their types, vertical alignment and colors.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Sets one of the sizes, in points or as a percentage.
- (void)setValue:(CGFloat)value type:(NSTextBlockValueType)type forDimension:(NSTextBlockDimension)dimension;
/// One of the sizes; 0 when not set.
- (CGFloat)valueForDimension:(NSTextBlockDimension)dimension;
/// Whether a size is in points or a percentage.
- (NSTextBlockValueType)valueTypeForDimension:(NSTextBlockDimension)dimension;
/// Sets the width of the content.
- (void)setContentWidth:(CGFloat)contentWidth type:(NSTextBlockValueType)type;
/// The width of the content.
@property (readonly) CGFloat contentWidth;
/// Whether the content width is in points or a percentage.
@property (readonly) NSTextBlockValueType contentWidthValueType;
/// Sets the width of a layer on every edge.
- (void)setWidth:(CGFloat)width type:(NSTextBlockValueType)type forLayer:(NSTextBlockLayer)layer;
/// Sets the width of a layer on one edge.
- (void)setWidth:(CGFloat)width type:(NSTextBlockValueType)type forLayer:(NSTextBlockLayer)layer rectEdge:(CGRectEdge)rectEdge;
/// The width of a layer on one edge.
- (CGFloat)widthForLayer:(NSTextBlockLayer)layer rectEdge:(CGRectEdge)rectEdge;
/// Whether a layer's width on one edge is in points or a percentage.
- (NSTextBlockValueType)widthValueTypeForLayer:(NSTextBlockLayer)layer rectEdge:(CGRectEdge)rectEdge;
/// The width of a layer on one edge.
- (CGFloat)widthForLayer:(NSTextBlockLayer)layer edge:(NSRectEdge)edge;
/// Sets the width of a layer on one edge.
- (void)setWidth:(CGFloat)val type:(NSTextBlockValueType)type forLayer:(NSTextBlockLayer)layer edge:(NSRectEdge)edge;
/// Whether a layer's width on one edge is in points or a percentage.
- (NSTextBlockValueType)widthValueTypeForLayer:(NSTextBlockLayer)layer edge:(NSRectEdge)edge;
/// Where the content sits in a taller box.
@property NSTextBlockVerticalAlignment verticalAlignment;
/// The background, or none.
@property (copy, nullable) NSColor *backgroundColor API_UNAVAILABLE(macCatalyst);
/// Sets the border color of every edge.
- (void)setBorderColor:(nullable NSColor *)color API_UNAVAILABLE(macCatalyst);
/// Sets the border color of one edge.
- (void)setBorderColor:(nullable NSColor *)borderColor rectEdge:(CGRectEdge)rectEdge API_UNAVAILABLE(macCatalyst);
/// The border color of one edge.
- (nullable NSColor *)borderColorForRectEdge:(CGRectEdge)rectEdge API_UNAVAILABLE(macCatalyst);
/// Sets the border color of one edge.
- (void)setBorderColor:(nullable NSColor *)color forEdge:(NSRectEdge)edge API_UNAVAILABLE(macCatalyst);
/// The border color of one edge.
- (nullable NSColor *)borderColorForEdge:(NSRectEdge)edge API_UNAVAILABLE(macCatalyst);
/// The rectangle the block's content is laid out in, from the starting point inside the rectangle.
- (NSRect)rectForLayoutAtPoint:(NSPoint)startingPoint inRect:(NSRect)rect textContainer:(NSTextContainer *)textContainer characterRange:(NSRange)charRange;
/// The block's whole rectangle around its content: the content grown by the padding, border and margin.
- (NSRect)boundsRectForContentRect:(NSRect)contentRect inRect:(NSRect)rect textContainer:(NSTextContainer *)textContainer characterRange:(NSRange)charRange;
/// Fills the background and borders of the block.
- (void)drawBackgroundWithFrame:(NSRect)frameRect inView:(nullable NSView *)controlView characterRange:(NSRange)charRange layoutManager:(NSLayoutManager *)layoutManager;
@end

/// One cell of a table: where it starts and how many rows and columns it spans.
@interface NSTextTableBlock : NSTextBlock
/// A cell of the table.
- (instancetype)initWithTable:(NSTextTable *)table startingRow:(NSInteger)row rowSpan:(NSInteger)rowSpan startingColumn:(NSInteger)column columnSpan:(NSInteger)columnSpan NS_DESIGNATED_INITIALIZER;
/// Reads a cell written by encodeWithCoder:: its table and place as well as the block's settings.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The table.
@property (readonly, strong) NSTextTable *table;
/// The first row.
@property (readonly) NSInteger startingRow;
/// The rows it spans.
@property (readonly) NSInteger rowSpan;
/// The first column.
@property (readonly) NSInteger startingColumn;
/// The columns it spans.
@property (readonly) NSInteger columnSpan;
@end

/// A table of text: a block whose cells are table blocks.
@interface NSTextTable : NSTextBlock
/// The number of columns.
@property NSInteger numberOfColumns;
/// How the columns' widths are found.
@property NSTextTableLayoutAlgorithm layoutAlgorithm;
/// Whether neighbouring cells share their borders.
@property BOOL collapsesBorders;
/// Whether empty cells are left out.
@property BOOL hidesEmptyCells;
/// The rectangle a cell's content is laid out in.
- (NSRect)rectForBlock:(NSTextTableBlock *)block layoutAtPoint:(NSPoint)startingPoint inRect:(NSRect)rect textContainer:(NSTextContainer *)textContainer characterRange:(NSRange)charRange;
/// A cell's whole rectangle around its content.
- (NSRect)boundsRectForBlock:(NSTextTableBlock *)block contentRect:(NSRect)contentRect inRect:(NSRect)rect textContainer:(NSTextContainer *)textContainer characterRange:(NSRange)charRange;
/// Fills a cell's background and borders.
- (void)drawBackgroundForBlock:(NSTextTableBlock *)block withFrame:(NSRect)frameRect inView:(NSView *)controlView characterRange:(NSRange)charRange layoutManager:(NSLayoutManager *)layoutManager;
@end

#endif

NS_ASSUME_NONNULL_END
