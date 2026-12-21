#import <Foundation/Foundation.h>
#import <AppKit/NSControl.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSCell;
@class NSColor;
@class NSEvent;
@class NSText;

NS_ASSUME_NONNULL_BEGIN

/// A grid of cells of one size, laid out row by row from the top, that the
/// mouse and keyboard choose among. In radio mode one cell is on at a time;
/// in list mode a range of cells is highlighted; in highlight and track mode
/// the chosen cell is turned on as it is clicked. The matrix sends its action,
/// or the chosen cell's own, when a click ends.
NS_SWIFT_UI_ACTOR
@interface NSMatrix : NSControl

/// Makes an empty radio matrix with the frame.
- (instancetype)initWithFrame:(NSRect)frameRect NS_DESIGNATED_INITIALIZER;
/// Makes an empty radio matrix with an empty frame.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a matrix of copies of the prototype cell, at the prototype's size.
- (instancetype)initWithFrame:(NSRect)frameRect mode:(NSMatrixMode)mode prototype:(NSCell *)cell numberOfRows:(NSInteger)rowsHigh numberOfColumns:(NSInteger)colsWide NS_DESIGNATED_INITIALIZER;
/// Makes a matrix of new cells of the class (an action cell for nil).
- (instancetype)initWithFrame:(NSRect)frameRect mode:(NSMatrixMode)mode cellClass:(nullable Class)factoryId numberOfRows:(NSInteger)rowsHigh numberOfColumns:(NSInteger)colsWide NS_DESIGNATED_INITIALIZER;

/// The class new cells are made of when there is no prototype.
@property (assign) Class cellClass;
/// The cell new cells are copies of, or nil.
@property (copy, nullable) __kindof NSCell *prototype;
/// Makes the cell for a position: a copy of the prototype or a new cell of the cell class.
- (NSCell *)makeCellAtRow:(NSInteger)row column:(NSInteger)col;
/// How clicks choose cells.
@property NSMatrixMode mode;
/// Whether a radio matrix may have no cell on.
@property BOOL allowsEmptySelection;
/// Sends the selector to the object with each cell (or each selected cell) as argument, stopping at the first no.
- (void)sendAction:(SEL)selector to:(id)object forAllCells:(BOOL)flag;
/// The cells, row by row.
@property (readonly, copy) NSArray<NSCell *> *cells;
/// Puts the cells in the order the comparison method of the cells gives.
- (void)sortUsingSelector:(SEL)comparator;
/// Puts the cells in the order the function gives.
- (void)sortUsingFunction:(NSInteger (*)(id, id, void * _Nullable))compare context:(nullable void *)context NS_SWIFT_NAME(sort(using:context:));
/// The selected cell, or nil.
@property (nullable, readonly, strong) __kindof NSCell *selectedCell;
/// The chosen cells: the highlighted ones of a list matrix, otherwise the selected one.
@property (readonly, copy) NSArray<__kindof NSCell *> *selectedCells;
/// The selected row, or -1.
@property (readonly) NSInteger selectedRow;
/// The selected column, or -1.
@property (readonly) NSInteger selectedColumn;
/// Whether dragging chooses the cells of a rectangle rather than a run of cells.
@property (getter=isSelectionByRect) BOOL selectionByRect;
/// Highlights or unhighlights the run of cells between two positions counted row by row; the end becomes the selected cell.
- (void)setSelectionFrom:(NSInteger)startPos to:(NSInteger)endPos anchor:(NSInteger)anchorPos highlight:(BOOL)lit;
/// Turns off the selected cell, unless a radio matrix must keep one on.
- (void)deselectSelectedCell;
/// Turns off every cell, unless a radio matrix must keep one on.
- (void)deselectAllCells;
/// Selects the cell at the position; -1 selects none where that is allowed.
- (void)selectCellAtRow:(NSInteger)row column:(NSInteger)col;
/// Highlights every cell of a list matrix.
- (void)selectAll:(nullable id)sender;
/// Selects the first cell with the tag; no if there is none.
- (BOOL)selectCellWithTag:(NSInteger)tag;
/// The size of each cell.
@property NSSize cellSize;
/// The space between columns and rows.
@property NSSize intercellSpacing;
/// Sets whether every cell's text scrolls.
- (void)setScrollable:(BOOL)flag;
/// The color behind the cells.
@property (copy) NSColor *backgroundColor API_UNAVAILABLE(macCatalyst);
/// The color behind each cell.
@property (copy, nullable) NSColor *cellBackgroundColor API_UNAVAILABLE(macCatalyst);
/// Whether each cell's background color is drawn.
@property BOOL drawsCellBackground;
/// Whether the background color is drawn.
@property BOOL drawsBackground;
/// Sets the state of the cell at the position, keeping a radio matrix's rule.
- (void)setState:(NSInteger)value atRow:(NSInteger)row column:(NSInteger)col;
/// The number of rows and columns.
- (void)getNumberOfRows:(nullable NSInteger *)rowCount columns:(nullable NSInteger *)colCount;
/// The number of rows.
@property (readonly) NSInteger numberOfRows;
/// The number of columns.
@property (readonly) NSInteger numberOfColumns;
/// The cell at the position, or nil outside the grid.
- (nullable __kindof NSCell *)cellAtRow:(NSInteger)row column:(NSInteger)col;
/// The frame of the cell at the position.
- (NSRect)cellFrameAtRow:(NSInteger)row column:(NSInteger)col;
/// The position of the cell; no if the matrix does not hold it.
- (BOOL)getRow:(NSInteger *)row column:(NSInteger *)col ofCell:(NSCell *)cell;
/// The position of the cell under the point; no, with -1 for both, between or outside cells.
- (BOOL)getRow:(NSInteger *)row column:(NSInteger *)col forPoint:(NSPoint)point;
/// Gives the grid a new size, keeping the cells that stay in it, and selects anew.
- (void)renewRows:(NSInteger)newRows columns:(NSInteger)newCols;
/// Replaces the cell at the position.
- (void)putCell:(NSCell *)newCell atRow:(NSInteger)row column:(NSInteger)col;
/// Adds a row of new cells.
- (void)addRow;
/// Adds a row of the cells.
- (void)addRowWithCells:(NSArray<NSCell *> *)newCells;
/// Inserts a row of new cells.
- (void)insertRow:(NSInteger)row;
/// Inserts a row of the cells, new ones filling the rest.
- (void)insertRow:(NSInteger)row withCells:(nullable NSArray<NSCell *> *)newCells;
/// Removes a row.
- (void)removeRow:(NSInteger)row;
/// Adds a column of new cells.
- (void)addColumn;
/// Adds a column of the cells.
- (void)addColumnWithCells:(NSArray<NSCell *> *)newCells;
/// Inserts a column of new cells.
- (void)insertColumn:(NSInteger)column;
/// Inserts a column of the cells, new ones filling the rest.
- (void)insertColumn:(NSInteger)column withCells:(nullable NSArray<NSCell *> *)newCells;
/// Removes a column.
- (void)removeColumn:(NSInteger)col;
/// The first cell with the tag, or nil.
- (nullable __kindof NSCell *)cellWithTag:(NSInteger)tag;
/// The message a double click sends, or nil to send the action.
@property (nullable) SEL doubleAction;
/// Whether the cells are resized to fill the matrix as it is resized.
@property BOOL autosizesCells;
/// Sizes the matrix to hold its cells exactly.
- (void)sizeToCells;
/// Does nothing: sizes are not checked.
- (void)setValidateSize:(BOOL)flag;
/// Marks the cell at the position for drawing.
- (void)drawCellAtRow:(NSInteger)row column:(NSInteger)col;
/// Highlights or unhighlights the cell at the position.
- (void)highlightCell:(BOOL)flag atRow:(NSInteger)row column:(NSInteger)col;
/// Whether dragging outside the matrix scrolls it.
@property (getter=isAutoscroll) BOOL autoscroll;
/// Scrolls the cell at the position into view.
- (void)scrollCellToVisibleAtRow:(NSInteger)row column:(NSInteger)col;
/// The modifier flags of the click being followed, or 0.
@property (readonly) NSInteger mouseDownFlags;
/// Chooses the cell under the click as the mode says.
- (void)mouseDown:(NSEvent *)event NS_SWIFT_NAME(mouseDown(with:));
/// Clicks the first enabled cell whose key equivalent the event gives.
- (BOOL)performKeyEquivalent:(NSEvent *)event NS_SWIFT_NAME(performKeyEquivalent(with:));
/// Sends the selected cell's action, or the matrix's.
- (BOOL)sendAction;
/// Sends the double action, or the action without one.
- (void)sendDoubleAction;
/// The delegate; not retained.
@property (weak, nullable) id<NSMatrixDelegate> delegate;
/// Asks the delegate whether editing may begin; yes without one.
- (BOOL)textShouldBeginEditing:(NSText *)textObject;
/// Asks the delegate whether editing may end; yes without one.
- (BOOL)textShouldEndEditing:(NSText *)textObject;
/// Passes the start of editing to the delegate.
- (void)textDidBeginEditing:(NSNotification *)notification;
/// Passes the end of editing to the delegate.
- (void)textDidEndEditing:(NSNotification *)notification;
/// Passes a change of the text to the delegate.
- (void)textDidChange:(NSNotification *)notification;
/// Selects the text of the key cell.
- (void)selectText:(nullable id)sender;
/// Selects the text of the cell at the position and answers it.
- (nullable __kindof NSCell *)selectTextAtRow:(NSInteger)row column:(NSInteger)col;
/// A matrix takes the first click in an inactive window.
- (BOOL)acceptsFirstMouse:(nullable NSEvent *)event NS_SWIFT_NAME(acceptsFirstMouse(for:));
/// Nothing: cells set no cursors.
- (void)resetCursorRects;
/// Sets the cell's tool tip.
- (void)setToolTip:(nullable NSString *)toolTipString forCell:(NSCell *)cell;
/// The cell's tool tip, or nil.
- (nullable NSString *)toolTipForCell:(NSCell *)cell;
/// Whether the cell size follows the cells' own sizes.
@property BOOL autorecalculatesCellSize;
/// Whether the tab key moves between cells rather than out of the matrix.
@property BOOL tabKeyTraversesCells;
/// The cell the keyboard acts on.
@property (strong, nullable) __kindof NSCell *keyCell;

@end

NS_ASSUME_NONNULL_END
