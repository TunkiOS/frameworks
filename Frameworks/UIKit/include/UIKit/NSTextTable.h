#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

@class NSTextBlock, NSTextTable, NSTextTableBlock;
@class UIColor;

/// How a block's value is measured.
typedef NS_ENUM(NSInteger, NSTextBlockValueType) {
    /// In points.
    NSTextBlockValueTypeAbsolute = 0,
    /// As a percentage of the space the block is in.
    NSTextBlockValueTypePercentage = 1,
} API_AVAILABLE(macos(10.0), ios(6.0), tvos(9.0), visionos(1.0), watchos(2.0)) NS_SWIFT_NAME(NSTextBlock.ValueType);

/// A size a block can be given.
typedef NS_ENUM(NSInteger, NSTextBlockDimension) {
    /// The width.
    NSTextBlockDimensionWidth = 0,
    /// The least width.
    NSTextBlockDimensionMinimumWidth = 1,
    /// The greatest width.
    NSTextBlockDimensionMaximumWidth = 2,
    /// The height.
    NSTextBlockDimensionHeight = 4,
    /// The least height.
    NSTextBlockDimensionMinimumHeight = 5,
    /// The greatest height.
    NSTextBlockDimensionMaximumHeight = 6,
} API_AVAILABLE(macos(10.0), ios(6.0), tvos(9.0), visionos(1.0), watchos(2.0)) NS_SWIFT_NAME(NSTextBlock.Dimension);

/// A ring of space around a block's content.
typedef NS_ENUM(NSInteger, NSTextBlockLayer) {
    /// The space inside the border.
    NSTextBlockLayerPadding = -1,
    /// The border.
    NSTextBlockLayerBorder = 0,
    /// The space outside the border.
    NSTextBlockLayerMargin = 1,
} API_AVAILABLE(macos(10.0), ios(6.0), tvos(9.0), visionos(1.0), watchos(2.0)) NS_SWIFT_NAME(NSTextBlock.Layer);

/// Where a block's content sits vertically.
typedef NS_ENUM(NSInteger, NSTextBlockVerticalAlignment) {
    /// At the top.
    NSTextBlockVerticalAlignmentTop = 0,
    /// In the middle.
    NSTextBlockVerticalAlignmentMiddle = 1,
    /// At the bottom.
    NSTextBlockVerticalAlignmentBottom = 2,
    /// On the baseline shared with the other cells of its row.
    NSTextBlockVerticalAlignmentBaseline = 3,
} API_AVAILABLE(macos(10.0), ios(6.0), tvos(9.0), visionos(1.0), watchos(2.0)) NS_SWIFT_NAME(NSTextBlock.VerticalAlignment);

/// How a table works out its columns' widths.
typedef NS_ENUM(NSInteger, NSTextTableLayoutAlgorithm) {
    /// From the content of the cells.
    NSTextTableLayoutAlgorithmAutomatic = 0,
    /// From the widths given to the table and its columns.
    NSTextTableLayoutAlgorithmFixed = 1,
} API_AVAILABLE(macos(10.0), ios(6.0), tvos(9.0), visionos(1.0), watchos(2.0)) NS_SWIFT_NAME(NSTextTable.LayoutAlgorithm);

/// A box around paragraphs: its size, the widths of its padding, border and
/// margin on each edge, its border colors and background. Text is laid out
/// in the box's content rectangle.
API_AVAILABLE(macos(10.0), ios(6.0), tvos(9.0), visionos(1.0), watchos(2.0))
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
@property (readonly, NS_NONATOMIC_IOSONLY) CGFloat contentWidth;
/// Whether the content width is in points or a percentage.
@property (readonly, NS_NONATOMIC_IOSONLY) NSTextBlockValueType contentWidthValueType;
/// Sets the width of a layer on every edge.
- (void)setWidth:(CGFloat)width type:(NSTextBlockValueType)type forLayer:(NSTextBlockLayer)layer;
/// Sets the width of a layer on one edge.
- (void)setWidth:(CGFloat)width type:(NSTextBlockValueType)type forLayer:(NSTextBlockLayer)layer rectEdge:(CGRectEdge)rectEdge API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0), watchos(27.0));
/// The width of a layer on one edge.
- (CGFloat)widthForLayer:(NSTextBlockLayer)layer rectEdge:(CGRectEdge)rectEdge API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0), watchos(27.0));
/// Whether a layer's width on one edge is in points or a percentage.
- (NSTextBlockValueType)widthValueTypeForLayer:(NSTextBlockLayer)layer rectEdge:(CGRectEdge)rectEdge API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0), watchos(27.0));
/// Where the content sits in a taller box.
@property (NS_NONATOMIC_IOSONLY) NSTextBlockVerticalAlignment verticalAlignment;
/// The background, or none.
@property (nullable, copy, NS_NONATOMIC_IOSONLY) UIColor *backgroundColor;
/// Sets the border color of every edge.
- (void)setBorderColor:(nullable UIColor *)color;
/// Sets the border color of one edge.
- (void)setBorderColor:(nullable UIColor *)borderColor rectEdge:(CGRectEdge)rectEdge API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0), watchos(27.0));
/// The border color of one edge.
- (nullable UIColor *)borderColorForRectEdge:(CGRectEdge)rectEdge API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0), watchos(27.0));
@end

/// One cell of a table: where it starts and how many rows and columns it spans.
API_AVAILABLE(macos(10.0), ios(6.0), tvos(9.0), visionos(1.0), watchos(2.0))
@interface NSTextTableBlock : NSTextBlock
/// A cell of the table.
- (instancetype)initWithTable:(NSTextTable *)table startingRow:(NSInteger)row rowSpan:(NSInteger)rowSpan startingColumn:(NSInteger)column columnSpan:(NSInteger)columnSpan NS_DESIGNATED_INITIALIZER;
/// Reads a cell written by encodeWithCoder:: its table and place as well as the block's settings.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The table.
@property (readonly, strong, NS_NONATOMIC_IOSONLY) NSTextTable * table;
/// The first row.
@property (readonly, NS_NONATOMIC_IOSONLY) NSInteger startingRow;
/// The rows it spans.
@property (readonly, NS_NONATOMIC_IOSONLY) NSInteger rowSpan;
/// The first column.
@property (readonly, NS_NONATOMIC_IOSONLY) NSInteger startingColumn;
/// The columns it spans.
@property (readonly, NS_NONATOMIC_IOSONLY) NSInteger columnSpan;
@end

/// A table of text: a block whose cells are table blocks.
API_AVAILABLE(macos(10.0), ios(6.0), tvos(9.0), visionos(1.0), watchos(2.0))
@interface NSTextTable : NSTextBlock
/// The number of columns.
@property (NS_NONATOMIC_IOSONLY) NSInteger numberOfColumns;
/// How the columns' widths are found.
@property (NS_NONATOMIC_IOSONLY) NSTextTableLayoutAlgorithm layoutAlgorithm;
/// Whether neighbouring cells share their borders.
@property (NS_NONATOMIC_IOSONLY) BOOL collapsesBorders;
/// Whether empty cells are left out.
@property (NS_NONATOMIC_IOSONLY) BOOL hidesEmptyCells;
@end

NS_ASSUME_NONNULL_END
