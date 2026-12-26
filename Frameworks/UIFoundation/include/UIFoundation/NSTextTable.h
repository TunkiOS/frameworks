#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

@class NSTextTable;

NS_ASSUME_NONNULL_BEGIN

// A value's type is 0 for points and 1 for a percentage. A layer is -1 for
// the padding, 0 for the border and 1 for the margin. An edge is 0 to 3: the
// left, the top, the right and the bottom. The colors are the process's kind,
// `NSColor` under AppKit and `UIColor` under UIKit; the text container, the
// view and the layout manager are those frameworks' too.

/// A box around paragraphs: its size, the widths of its padding, border and
/// margin on each edge, its border colors and background.
@interface NSTextBlock : NSObject <NSSecureCoding, NSCopying>
/// A block with no sizes set.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Reads a block from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Sets one of the sizes.
- (void)setValue:(CGFloat)value type:(NSInteger)type forDimension:(NSInteger)dimension;
/// One of the sizes; 0 when not set.
- (CGFloat)valueForDimension:(NSInteger)dimension;
/// The type of one of the sizes.
- (NSInteger)valueTypeForDimension:(NSInteger)dimension;
/// Sets the width of the content.
- (void)setContentWidth:(CGFloat)contentWidth type:(NSInteger)type;
/// The width of the content.
@property (readonly) CGFloat contentWidth;
/// The type of the content width.
@property (readonly) NSInteger contentWidthValueType;
/// Sets the width of a layer on every edge.
- (void)setWidth:(CGFloat)width type:(NSInteger)type forLayer:(NSInteger)layer;
/// Sets the width of a layer on one edge.
- (void)setWidth:(CGFloat)width type:(NSInteger)type forLayer:(NSInteger)layer rectEdge:(CGRectEdge)rectEdge;
/// The width of a layer on one edge.
- (CGFloat)widthForLayer:(NSInteger)layer rectEdge:(CGRectEdge)rectEdge;
/// The type of a layer's width on one edge.
- (NSInteger)widthValueTypeForLayer:(NSInteger)layer rectEdge:(CGRectEdge)rectEdge;
/// Sets the width of a layer on one of AppKit's edges, which have the same numbers.
- (void)setWidth:(CGFloat)val type:(NSInteger)type forLayer:(NSInteger)layer edge:(NSUInteger)edge;
/// The width of a layer on one of AppKit's edges.
- (CGFloat)widthForLayer:(NSInteger)layer edge:(NSUInteger)edge;
/// The type of a layer's width on one of AppKit's edges.
- (NSInteger)widthValueTypeForLayer:(NSInteger)layer edge:(NSUInteger)edge;
/// Where the content sits in a taller box: 0 for the top, then the middle, the bottom and the baseline.
@property NSInteger verticalAlignment;
/// The background, or none.
@property (copy, nullable) id backgroundColor;
/// Sets the border color of every edge.
- (void)setBorderColor:(nullable id)color;
/// Sets the border color of one edge.
- (void)setBorderColor:(nullable id)borderColor rectEdge:(CGRectEdge)rectEdge;
/// The border color of one edge.
- (nullable id)borderColorForRectEdge:(CGRectEdge)rectEdge;
/// Sets the border color of one of AppKit's edges.
- (void)setBorderColor:(nullable id)color forEdge:(NSUInteger)edge;
/// The border color of one of AppKit's edges.
- (nullable id)borderColorForEdge:(NSUInteger)edge;
/// The rectangle the block's content is laid out in, from the starting point inside the rectangle.
- (CGRect)rectForLayoutAtPoint:(CGPoint)startingPoint inRect:(CGRect)rect textContainer:(id)textContainer characterRange:(NSRange)charRange;
/// The block's whole rectangle around its content.
- (CGRect)boundsRectForContentRect:(CGRect)contentRect inRect:(CGRect)rect textContainer:(id)textContainer characterRange:(NSRange)charRange;
/// Fills the background and borders of the block in AppKit's current context.
- (void)drawBackgroundWithFrame:(CGRect)frameRect inView:(nullable id)controlView characterRange:(NSRange)charRange layoutManager:(id)layoutManager;
@end

/// One cell of a table: where it starts and how many rows and columns it spans.
@interface NSTextTableBlock : NSTextBlock
/// A cell of the table.
- (instancetype)initWithTable:(NSTextTable *)table startingRow:(NSInteger)row rowSpan:(NSInteger)rowSpan startingColumn:(NSInteger)column columnSpan:(NSInteger)columnSpan NS_DESIGNATED_INITIALIZER;
/// Reads a cell from an archive.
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
/// How the columns' widths are found: 0 for the automatic layout, 1 for the fixed one.
@property NSInteger layoutAlgorithm;
/// Whether neighbouring cells share their borders.
@property BOOL collapsesBorders;
/// Whether empty cells are left out.
@property BOOL hidesEmptyCells;
/// The rectangle a cell's content is laid out in.
- (CGRect)rectForBlock:(NSTextTableBlock *)block layoutAtPoint:(CGPoint)startingPoint inRect:(CGRect)rect textContainer:(id)textContainer characterRange:(NSRange)charRange;
/// A cell's whole rectangle around its content.
- (CGRect)boundsRectForBlock:(NSTextTableBlock *)block contentRect:(CGRect)contentRect inRect:(CGRect)rect textContainer:(id)textContainer characterRange:(NSRange)charRange;
/// Fills a cell's background and borders.
- (void)drawBackgroundForBlock:(NSTextTableBlock *)block withFrame:(CGRect)frameRect inView:(id)controlView characterRange:(NSRange)charRange layoutManager:(id)layoutManager;
@end

NS_ASSUME_NONNULL_END
