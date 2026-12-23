#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSView.h>

@class NSGridRow;
@class NSGridColumn;
@class NSGridCell;
@class NSLayoutConstraint;

NS_ASSUME_NONNULL_BEGIN

/// A row height or column width that fits the views in it.
extern const CGFloat NSGridViewSizeForContent NS_SWIFT_NAME(NSGridView.sizedForContent);

/// A view that lays views out in rows and columns, each row as tall as its
/// tallest view and each column as wide as its widest, unless set.
NS_SWIFT_UI_ACTOR
@interface NSGridView : NSView

/// Makes an empty grid with the frame.
- (instancetype)initWithFrame:(NSRect)frameRect NS_DESIGNATED_INITIALIZER;
/// Makes an empty grid from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// How many rows there are.
@property (readonly) NSInteger numberOfRows;
/// How many columns there are.
@property (readonly) NSInteger numberOfColumns;
/// The row at the index.
- (NSGridRow *)rowAtIndex:(NSInteger)index;
/// The row's index, or NSNotFound.
- (NSInteger)indexOfRow:(NSGridRow *)row;
/// The column at the index.
- (NSGridColumn *)columnAtIndex:(NSInteger)index;
/// The column's index, or NSNotFound.
- (NSInteger)indexOfColumn:(NSGridColumn *)column;
/// The cell at a column and row.
- (NSGridCell *)cellAtColumnIndex:(NSInteger)columnIndex rowIndex:(NSInteger)rowIndex;
/// The cell holding the view, or the view it is inside.
- (nullable NSGridCell *)cellForView:(NSView *)view;
/// Adds a row of the views at the bottom, adding columns if there are more views than columns.
- (NSGridRow *)addRowWithViews:(NSArray<NSView *> *)views;
/// Inserts a row of the views at the index.
- (NSGridRow *)insertRowAtIndex:(NSInteger)index withViews:(NSArray<NSView *> *)views;
/// Moves a row; a row with merged cells cannot move.
- (void)moveRowAtIndex:(NSInteger)fromIndex toIndex:(NSInteger)toIndex;
/// Removes a row; a row with merged cells cannot be removed.
- (void)removeRowAtIndex:(NSInteger)index;
/// Adds a column of the views at the right, adding rows if there are more views than rows.
- (NSGridColumn *)addColumnWithViews:(NSArray<NSView *> *)views;
/// Inserts a column of the views at the index.
- (NSGridColumn *)insertColumnAtIndex:(NSInteger)index withViews:(NSArray<NSView *> *)views;
/// Moves a column; a column with merged cells cannot move.
- (void)moveColumnAtIndex:(NSInteger)fromIndex toIndex:(NSInteger)toIndex;
/// Removes a column; a column with merged cells cannot be removed.
- (void)removeColumnAtIndex:(NSInteger)index;
/// How cells place their views across, unless their column or they say.
@property NSGridCellPlacement xPlacement;
/// How cells place their views down, unless their row or they say.
@property NSGridCellPlacement yPlacement;
/// How rows line their views up, unless they say.
@property NSGridRowAlignment rowAlignment;
/// The space between rows.
@property CGFloat rowSpacing;
/// The space between columns.
@property CGFloat columnSpacing;
/// Makes the cells in the ranges one cell, showing the first one's view.
- (void)mergeCellsInHorizontalRange:(NSRange)hRange verticalRange:(NSRange)vRange;

@end

@interface NSGridView (NSGridViewFactory)
/// Makes a grid of empty cells.
+ (instancetype)gridViewWithNumberOfColumns:(NSInteger)columnCount rows:(NSInteger)rowCount;
/// Makes a grid with a row for each array of views; an empty content view leaves a cell empty.
+ (instancetype)gridViewWithViews:(NSArray<NSArray<NSView *> *> *)rows;
@end

/// A row of a grid view.
NS_SWIFT_UI_ACTOR
@interface NSGridRow : NSObject <NSCoding>
/// Reads a row, with its cells, from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
/// The grid the row is in.
@property (readonly, weak, nullable) NSGridView *gridView;
/// How many cells the row has: one per column.
@property (readonly) NSInteger numberOfCells;
/// The row's cell in the column at the index.
- (NSGridCell *)cellAtIndex:(NSInteger)index;
/// How the row's cells place their views down, unless they say.
@property NSGridCellPlacement yPlacement;
/// How the row lines its views up, unless they say.
@property NSGridRowAlignment rowAlignment;
/// The row's height, or NSGridViewSizeForContent to fit its views.
@property CGFloat height;
/// The space above the row.
@property CGFloat topPadding;
/// The space below the row.
@property CGFloat bottomPadding;
/// Whether the row and its views are hidden, taking no room.
@property (getter=isHidden) BOOL hidden;
/// Merges the row's cells in the range of columns.
- (void)mergeCellsInRange:(NSRange)range;
@end

/// A column of a grid view.
NS_SWIFT_UI_ACTOR
@interface NSGridColumn : NSObject <NSCoding>
/// Reads a column from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
/// The grid the column is in.
@property (readonly, weak, nullable) NSGridView *gridView;
/// How many cells the column has: one per row.
@property (readonly) NSInteger numberOfCells;
/// The column's cell in the row at the index.
- (NSGridCell *)cellAtIndex:(NSInteger)index;
/// How the column's cells place their views across, unless they say.
@property NSGridCellPlacement xPlacement;
/// The column's width, or NSGridViewSizeForContent to fit its views.
@property CGFloat width;
/// The space before the column.
@property CGFloat leadingPadding;
/// The space after the column.
@property CGFloat trailingPadding;
/// Whether the column and its views are hidden, taking no room.
@property (getter=isHidden) BOOL hidden;
/// Merges the column's cells in the range of rows.
- (void)mergeCellsInRange:(NSRange)range;
@end

/// A cell of a grid view: the view in it and how it is placed.
NS_SWIFT_UI_ACTOR
@interface NSGridCell : NSObject <NSCoding>
/// Reads a cell from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
/// The cell's view; a merged cell's is its first cell's.
@property (strong, nullable) __kindof NSView *contentView;
/// A view that, given as a cell's view, leaves it empty.
@property (class, readonly, strong) NSView *emptyContentView;
/// The cell's row.
@property (readonly, weak, nullable) NSGridRow *row;
/// The cell's column.
@property (readonly, weak, nullable) NSGridColumn *column;
/// How the cell places its view across.
@property NSGridCellPlacement xPlacement;
/// How the cell places its view down.
@property NSGridCellPlacement yPlacement;
/// How the cell lines its view up with its row.
@property NSGridRowAlignment rowAlignment;
/// Constraints that place the view instead; kept but not used here.
@property (copy) NSArray<NSLayoutConstraint *> *customPlacementConstraints;
@end

NS_ASSUME_NONNULL_END
