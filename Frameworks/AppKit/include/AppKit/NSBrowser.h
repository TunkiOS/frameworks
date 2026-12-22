#import <Foundation/Foundation.h>
#import <AppKit/NSControl.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSCell;
@class NSColor;
@class NSEvent;
@class NSImage;
@class NSMatrix;
@class NSScroller;

NS_ASSUME_NONNULL_BEGIN

/// A hierarchy shown as columns side by side, a column for each level. The
/// browser keeps its settings and a selected row in each loaded column, and
/// asks its delegate for the rows.
NS_SWIFT_UI_ACTOR
@interface NSBrowser : NSControl

/// Starts over at the first column, with nothing selected.
- (void)loadColumnZero;
/// The message sent to the target on a double click.
@property (nullable) SEL doubleAction;
/// Sets the class of the cells that show rows.
- (void)setCellClass:(Class)factoryId;
/// The cell copied for each row.
@property (null_resettable, strong) id cellPrototype;
/// The object that supplies the rows.
@property (nullable, weak) id<NSBrowserDelegate> delegate;
/// Whether a horizontal scroller is shown.
@property BOOL hasHorizontalScroller;
/// Whether columns are drawn apart.
@property BOOL separatesColumns;
/// Whether columns have titles.
@property (getter=isTitled) BOOL titled;
/// The narrowest a column can be.
@property CGFloat minColumnWidth;
/// The most columns shown at once.
@property NSInteger maxVisibleColumns;
/// Whether several rows can be selected.
@property BOOL allowsMultipleSelection;
/// Whether the selection can be empty.
@property BOOL allowsEmptySelection;
/// Sets a column's title.
- (void)setTitle:(NSString *)string ofColumn:(NSInteger)column;
/// A column's title, or nil.
- (nullable NSString *)titleOfColumn:(NSInteger)column;
/// The string between the parts of a path.
@property (copy) NSString *pathSeparator;
/// Selects along a path; whether it could.
- (BOOL)setPath:(NSString *)path;
/// The path to the selection.
- (NSString *)path;
/// The rightmost column with a selection, or -1.
@property (readonly) NSInteger selectedColumn;
/// Selects a row in a column, dropping the columns to its right.
- (void)selectRow:(NSInteger)row inColumn:(NSInteger)column;
/// The row selected in a column, or -1.
- (NSInteger)selectedRowInColumn:(NSInteger)column;
/// Asks for a column's rows again.
- (void)reloadColumn:(NSInteger)column;
/// Checks the visible columns are still right.
- (void)validateVisibleColumns;
/// Scrolls so the column shows.
- (void)scrollColumnToVisible:(NSInteger)column;
/// The last loaded column.
@property NSInteger lastColumn;
/// How many columns show.
@property (readonly) NSInteger numberOfVisibleColumns;
/// The first column that shows.
@property (readonly) NSInteger firstVisibleColumn;
/// The last column that shows.
@property (readonly) NSInteger lastVisibleColumn;
/// Lays out the columns.
- (void)tile;
/// Whether the first column was loaded, by loadColumnZero or by showing.
@property(readonly, getter=isLoaded) BOOL loaded API_UNAVAILABLE(macCatalyst);
/// Whether columns that scroll away are kept for reuse; kept as a setting.
@property BOOL reusesColumns API_UNAVAILABLE(macCatalyst);
/// Whether the scroller hides when every column fits; kept as a setting.
@property BOOL autohidesScroller API_UNAVAILABLE(macCatalyst);
/// Whether a row that opens a column can be selected; yes by default.
@property BOOL allowsBranchSelection API_UNAVAILABLE(macCatalyst);
/// Whether a column takes its title from the row selected in the column before; yes by default.
@property BOOL takesTitleFromPreviousColumn API_UNAVAILABLE(macCatalyst);
/// Whether moving with the arrow keys sends the action; no by default.
@property BOOL sendsActionOnArrowKeys API_UNAVAILABLE(macCatalyst);
/// The item at the end of a path of rows from the root.
- (nullable id)itemAtIndexPath:(nonnull NSIndexPath *)indexPath API_UNAVAILABLE(macCatalyst);
/// The item a row of a loaded column shows.
- (nullable id)itemAtRow:(NSInteger)row inColumn:(NSInteger)column API_UNAVAILABLE(macCatalyst);
/// The path of rows selected on the way to a column.
- (nonnull NSIndexPath *)indexPathForColumn:(NSInteger)column API_UNAVAILABLE(macCatalyst);
/// Whether an item has no children, as the delegate says.
- (BOOL)isLeafItem:(nullable id)item API_UNAVAILABLE(macCatalyst);
/// Asks the delegate again for the rows of a column.
- (void)reloadDataForRowIndexes:(nonnull NSIndexSet *)rowIndexes inColumn:(NSInteger)column API_UNAVAILABLE(macCatalyst);
/// The item whose children a loaded column lists.
- (nullable id)parentForItemsInColumn:(NSInteger)column API_UNAVAILABLE(macCatalyst);
/// Scrolls so a row of a column shows; every row shows already.
- (void)scrollRowToVisible:(NSInteger)row inColumn:(NSInteger)column API_UNAVAILABLE(macCatalyst);
/// The path, separator first, of the rows selected on the way to a column.
- (nonnull NSString *)pathToColumn:(NSInteger)column API_UNAVAILABLE(macCatalyst);
/// The column of the last click, or -1.
@property(readonly) NSInteger clickedColumn API_UNAVAILABLE(macCatalyst);
/// The row of the last click, or -1.
@property(readonly) NSInteger clickedRow API_UNAVAILABLE(macCatalyst);
/// The cell of the first row selected in the rightmost column with a selection.
@property(readonly, strong, nullable) id selectedCell API_UNAVAILABLE(macCatalyst);
/// The cell of the first row selected in a column, or nil.
- (nullable id)selectedCellInColumn:(NSInteger)column API_UNAVAILABLE(macCatalyst);
/// The cells of the rows selected in the rightmost column with a selection.
@property(readonly, copy, nullable) NSArray<NSCell *> *selectedCells API_UNAVAILABLE(macCatalyst);
/// The path of the first selected row; setting it selects along the path.
@property(copy, nullable) NSIndexPath *selectionIndexPath API_UNAVAILABLE(macCatalyst);
/// The paths of the selected rows; setting them selects along each.
@property(copy) NSArray<NSIndexPath *> *selectionIndexPaths API_UNAVAILABLE(macCatalyst);
/// Selects rows of a column, dropping the columns to its right.
- (void)selectRowIndexes:(nonnull NSIndexSet *)indexes inColumn:(NSInteger)column API_UNAVAILABLE(macCatalyst);
/// The rows selected in a loaded column, or nil.
- (nullable NSIndexSet *)selectedRowIndexesInColumn:(NSInteger)column API_UNAVAILABLE(macCatalyst);
/// Scrolls the columns to show those further right.
- (void)scrollColumnsRightBy:(NSInteger)shiftAmount API_UNAVAILABLE(macCatalyst);
/// Scrolls the columns to show those further left.
- (void)scrollColumnsLeftBy:(NSInteger)shiftAmount API_UNAVAILABLE(macCatalyst);
/// Loads one more column on the right.
- (void)addColumn API_UNAVAILABLE(macCatalyst);
/// The cell that shows a row of a loaded column, or nil.
- (nullable id)loadedCellAtRow:(NSInteger)row column:(NSInteger)col API_UNAVAILABLE(macCatalyst);
/// Selects every row of the last column, when several rows may be selected.
- (void)selectAll:(nullable id)sender API_UNAVAILABLE(macCatalyst);
/// Handles a click on a row: sends the action.
- (void)doClick:(nullable id)sender API_UNAVAILABLE(macCatalyst);
/// Handles a double click on a row: sends the double action.
- (void)doDoubleClick:(nullable id)sender API_UNAVAILABLE(macCatalyst);
/// Sends the action to the target; whether it was sent.
- (BOOL)sendAction API_UNAVAILABLE(macCatalyst);
/// Where a column's title is drawn.
- (NSRect)titleFrameOfColumn:(NSInteger)column API_UNAVAILABLE(macCatalyst);
/// Draws a column's title in a rectangle.
- (void)drawTitleOfColumn:(NSInteger)column inRect:(NSRect)rect API_UNAVAILABLE(macCatalyst);
/// The height of a column's title.
@property(readonly) CGFloat titleHeight API_UNAVAILABLE(macCatalyst);
/// Where a column sits.
- (NSRect)frameOfColumn:(NSInteger)column API_UNAVAILABLE(macCatalyst);
/// Where a column's rows sit.
- (NSRect)frameOfInsideOfColumn:(NSInteger)column NS_SWIFT_NAME(frame(ofInsideOfColumn:)) API_UNAVAILABLE(macCatalyst);
/// Where a row of a loaded column sits.
- (NSRect)frameOfRow:(NSInteger)row inColumn:(NSInteger)column API_UNAVAILABLE(macCatalyst);
/// Finds the column and row under a point; whether there was a row.
- (BOOL)getRow:(nullable NSInteger *)row column:(nullable NSInteger *)column forPoint:(NSPoint)point API_UNAVAILABLE(macCatalyst);
/// The width of a column holding content of a width.
- (CGFloat)columnWidthForColumnContentWidth:(CGFloat)columnContentWidth API_UNAVAILABLE(macCatalyst);
/// The width of the content of a column of a width.
- (CGFloat)columnContentWidthForColumnWidth:(CGFloat)columnWidth API_UNAVAILABLE(macCatalyst);
/// Who may resize the columns; the browser itself by default.
@property NSBrowserColumnResizingType columnResizingType API_UNAVAILABLE(macCatalyst);
/// Whether resizing one column by hand resizes them all.
@property BOOL prefersAllColumnUserResizing API_UNAVAILABLE(macCatalyst);
/// Sets a column's width.
- (void)setWidth:(CGFloat)columnWidth ofColumn:(NSInteger)columnIndex API_UNAVAILABLE(macCatalyst);
/// A column's width, or -1 for a column that is not loaded.
- (CGFloat)widthOfColumn:(NSInteger)column API_UNAVAILABLE(macCatalyst);
/// The height of a row of a browser with items.
@property CGFloat rowHeight API_UNAVAILABLE(macCatalyst);
/// Says the heights of rows of a column changed.
- (void)noteHeightOfRowsWithIndexesChanged:(nonnull NSIndexSet *)indexSet inColumn:(NSInteger)columnIndex NS_SWIFT_NAME(noteHeightOfRowsWithIndexesChanged(_:inColumn:)) API_UNAVAILABLE(macCatalyst);
/// Sets the width of new columns.
- (void)setDefaultColumnWidth:(CGFloat)columnWidth API_UNAVAILABLE(macCatalyst);
/// The width of new columns, or -1 when unset.
- (CGFloat)defaultColumnWidth API_UNAVAILABLE(macCatalyst);
/// The name the column widths are saved under; empty for none.
@property(copy) NSBrowserColumnsAutosaveName columnsAutosaveName API_UNAVAILABLE(macCatalyst);
/// Forgets the column widths saved under a name.
+ (void)removeSavedColumnsWithAutosaveName:(nonnull NSBrowserColumnsAutosaveName)name API_UNAVAILABLE(macCatalyst);
/// Whether rows can be dragged; as the delegate says, else yes.
- (BOOL)canDragRowsWithIndexes:(nonnull NSIndexSet *)rowIndexes inColumn:(NSInteger)column withEvent:(nonnull NSEvent *)event API_UNAVAILABLE(macCatalyst);
/// The image dragged for rows; the delegate's, else one of their frames.
- (nullable NSImage *)draggingImageForRowsWithIndexes:(nonnull NSIndexSet *)rowIndexes inColumn:(NSInteger)column withEvent:(nonnull NSEvent *)event offset:(nullable NSPointPointer)dragImageOffset API_UNAVAILABLE(macCatalyst);
/// Sets which drag operations are offered, inside the application or out of it.
- (void)setDraggingSourceOperationMask:(NSDragOperation)mask forLocal:(BOOL)isLocal API_UNAVAILABLE(macCatalyst);
/// Whether typing selects the row that starts with the text; yes by default.
@property BOOL allowsTypeSelect API_UNAVAILABLE(macCatalyst);
/// The color behind the columns.
@property(strong) NSColor *backgroundColor API_UNAVAILABLE(macCatalyst);
/// Starts editing the item at a path, when the delegate allows it.
- (void)editItemAtIndexPath:(nonnull NSIndexPath *)indexPath withEvent:(nullable NSEvent *)event select:(BOOL)select API_UNAVAILABLE(macCatalyst);
/// Sets whether the arrow keys move the selection.
- (void)setAcceptsArrowKeys:(BOOL)flag API_UNAVAILABLE(macCatalyst);
/// Whether the arrow keys move the selection; yes by default.
- (BOOL)acceptsArrowKeys API_UNAVAILABLE(macCatalyst);
/// Redraws a column.
- (void)displayColumn:(NSInteger)column API_UNAVAILABLE(macCatalyst);
/// Redraws every column.
- (void)displayAllColumns API_UNAVAILABLE(macCatalyst);
/// Scrolls the columns to follow a scroller.
- (void)scrollViaScroller:(null_unspecified NSScroller *)sender API_UNAVAILABLE(macCatalyst);
/// Brings the scroller in line with the columns.
- (void)updateScroller API_UNAVAILABLE(macCatalyst);
/// Sets the class of the matrices that hold the rows of a browser with cells.
- (void)setMatrixClass:(nonnull Class)factoryId API_UNAVAILABLE(macCatalyst);
/// The class of the matrices that hold the rows; NSMatrix by default.
- (nonnull Class)matrixClass API_UNAVAILABLE(macCatalyst);
/// The column a matrix holds the rows of, or -1.
- (NSInteger)columnOfMatrix:(nonnull NSMatrix *)matrix API_UNAVAILABLE(macCatalyst);
/// The matrix that holds a column's rows, for a browser with cells; nil otherwise.
- (nullable NSMatrix *)matrixInColumn:(NSInteger)column API_UNAVAILABLE(macCatalyst);

@end

/// The class a browser makes its cells from.
@interface NSBrowser (NSBrowserCellClass)
/// The class of the cells that show rows: NSBrowserCell.
@property (class, readonly) Class cellClass;
@end

NS_ASSUME_NONNULL_END
