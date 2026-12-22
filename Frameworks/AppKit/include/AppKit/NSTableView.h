#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSControl.h>
#import <AppKit/NSUserInterfaceValidation.h>

@class NSTableView;
@class NSTableHeaderView;
@class NSTableRowView;
@class NSSortDescriptor;
@class NSColor;
@class NSImage;
@class NSNib;
@class NSEvent;
@class NSCell;
@class NSTableHeaderCell;
@class NSText;
@protocol NSTableViewDataSource;
@protocol NSTableViewDelegate;

NS_ASSUME_NONNULL_BEGIN

/// The look of a table.
typedef NS_ENUM(NSInteger, NSTableViewStyle) {
    /// What the system chooses for the table's place.
    NSTableViewStyleAutomatic,
    /// Rows run edge to edge.
    NSTableViewStyleFullWidth,
    /// Rows are inset from the edges.
    NSTableViewStyleInset,
    /// A sidebar.
    NSTableViewStyleSourceList,
    /// Plain rows.
    NSTableViewStylePlain,
} NS_SWIFT_NAME(NSTableView.Style);

/// How tall rows are when the table does not set its own height.
typedef NS_ENUM(NSInteger, NSTableViewRowSizeStyle) {
    /// What the system sets.
    NSTableViewRowSizeStyleDefault = -1,
    /// The table's row height.
    NSTableViewRowSizeStyleCustom = 0,
    /// Small rows.
    NSTableViewRowSizeStyleSmall = 1,
    /// Medium rows.
    NSTableViewRowSizeStyleMedium = 2,
    /// Large rows.
    NSTableViewRowSizeStyleLarge = 3,
} NS_SWIFT_NAME(NSTableView.RowSizeStyle);

/// Which grid lines a table draws.
typedef NS_OPTIONS(NSUInteger, NSTableViewGridLineStyle) {
    /// None.
    NSTableViewGridNone = 0,
    /// Solid lines between columns.
    NSTableViewSolidVerticalGridLineMask = 1 << 0,
    /// Solid lines between rows.
    NSTableViewSolidHorizontalGridLineMask = 1 << 1,
    /// Dashed lines between rows.
    NSTableViewDashedHorizontalGridLineMask = 1 << 3,
} NS_SWIFT_NAME(NSTableView.GridLineStyle);

/// How columns share a change in the table's width.
typedef NS_ENUM(NSUInteger, NSTableViewColumnAutoresizingStyle) {
    /// None resize.
    NSTableViewNoColumnAutoresizing = 0,
    /// All columns change alike.
    NSTableViewUniformColumnAutoresizingStyle,
    /// The columns change in turn from the first.
    NSTableViewSequentialColumnAutoresizingStyle,
    /// The columns change in turn from the last.
    NSTableViewReverseSequentialColumnAutoresizingStyle,
    /// Only the last column changes.
    NSTableViewLastColumnOnlyAutoresizingStyle,
    /// Only the first column changes.
    NSTableViewFirstColumnOnlyAutoresizingStyle,
} NS_SWIFT_NAME(NSTableView.ColumnAutoresizingStyle);

/// How selected rows are marked.
typedef NS_ENUM(NSInteger, NSTableViewSelectionHighlightStyle) {
    /// Not at all.
    NSTableViewSelectionHighlightStyleNone = -1,
    /// A filled row.
    NSTableViewSelectionHighlightStyleRegular = 0,
    /// As in a sidebar.
    NSTableViewSelectionHighlightStyleSourceList = 1,
} NS_SWIFT_NAME(NSTableView.SelectionHighlightStyle);

/// How a column may change width.
typedef NS_OPTIONS(NSUInteger, NSTableColumnResizingOptions) {
    /// Never.
    NSTableColumnNoResizing = 0,
    /// When the table changes width.
    NSTableColumnAutoresizingMask = (1 << 0),
    /// When the user drags the header's edge.
    NSTableColumnUserResizingMask = (1 << 1),
} NS_SWIFT_NAME(NSTableColumn.ResizingOptions);

/// A column of a table: an identifier, a width inside limits, a title, and
/// flags. A table lists its columns in order; adding a column to a table
/// sets its table.
NS_SWIFT_UI_ACTOR
@interface NSTableColumn : NSObject

/// Makes a column with the identifier: 100 points wide, between 10 and no limit, titled "Field" by a header cell in the 11 point system font, with a text cell, editable and shown.
- (instancetype)initWithIdentifier:(NSUserInterfaceItemIdentifier)identifier NS_DESIGNATED_INITIALIZER;
/// Makes a column with an empty identifier.
- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// What the column is called to the program.
@property (copy) NSUserInterfaceItemIdentifier identifier;
/// The table the column is in, or nil.
@property (nullable, weak) NSTableView *tableView;
/// The width, kept between the minimum and the maximum.
@property CGFloat width;
/// The least width.
@property CGFloat minWidth;
/// The greatest width.
@property CGFloat maxWidth;
/// The title shown in the header.
@property (copy) NSString *title;
/// Whether the user may edit the column's cells.
@property (getter=isEditable) BOOL editable;
/// Whether the column is left out of the table.
@property (getter=isHidden) BOOL hidden;
/// How the column changes width.
@property NSTableColumnResizingOptions resizingMask;
/// Sets the resizing mask to both kinds of resizing, or to none.
- (void)setResizable:(BOOL)flag API_DEPRECATED("", macos(10.0,10.4));
/// Whether the resizing mask allows any resizing.
- (BOOL)isResizable API_DEPRECATED("", macos(10.0,10.4));
/// The tool tip of the header, or nil.
@property (nullable, copy) NSString *headerToolTip;
/// The sort an action on the header applies, or nil.
@property (nullable, copy) NSSortDescriptor *sortDescriptorPrototype;
/// The cell that draws the header; its string is the title.
@property (strong) __kindof NSTableHeaderCell *headerCell;
/// The cell a cell-based table draws the column's rows with.
@property (strong) id dataCell;
/// The cell for a row: the data cell, unless a subclass gives another.
- (id)dataCellForRow:(NSInteger)row;
/// Makes the column as wide as its header's title, inside its limits.
- (void)sizeToFit;
/// Makes a column from an archive: identifier, widths, cells, resizing, and whether it is hidden or editable.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Archives the column under the keys initWithCoder: reads.
- (void)encodeWithCoder:(NSCoder *)coder;

@end

/// A table: rows from a data source, shown under columns. It keeps the
/// columns, the selection and the row and column geometry, and sends its
/// action when a row is clicked. Rows are laid out one under another, the
/// row height and spacing apart.
NS_SWIFT_UI_ACTOR
@interface NSTableView : NSControl

/// Makes a table with no columns.
- (instancetype)initWithFrame:(NSRect)frameRect NS_DESIGNATED_INITIALIZER;
/// Makes a table with an empty frame.
- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// The source of the rows, or nil. Not retained.
@property (nullable, weak) id<NSTableViewDataSource> dataSource;
/// The delegate, or nil. Not retained.
@property (nullable, weak) id<NSTableViewDelegate> delegate;
/// The header, or nil.
@property (nullable, strong) NSTableHeaderView *headerView;
/// The view in the corner above the scroll bar, or nil.
@property (nullable, strong) NSView *cornerView;

/// The height of a row, 24 for a new table.
@property CGFloat rowHeight;
/// The space between cells, 17 across and 0 down for a new table.
@property NSSize intercellSpacing;
/// Whether alternate rows have another background.
@property BOOL usesAlternatingRowBackgroundColors;
/// The grid lines.
@property NSTableViewGridLineStyle gridStyleMask;
/// The look.
@property NSTableViewStyle style;
/// How rows are sized.
@property NSTableViewRowSizeStyle rowSizeStyle;
/// How columns share a width change.
@property NSTableViewColumnAutoresizingStyle columnAutoresizingStyle;
/// How selected rows are marked.
@property NSTableViewSelectionHighlightStyle selectionHighlightStyle;
/// Whether the user may reorder columns.
@property BOOL allowsColumnReordering;
/// Whether the user may resize columns.
@property BOOL allowsColumnResizing;
/// Whether the user may select columns.
@property BOOL allowsColumnSelection;
/// Whether the user may select several rows.
@property BOOL allowsMultipleSelection;
/// Whether the user may leave nothing selected.
@property BOOL allowsEmptySelection;
/// Whether typing selects a row.
@property BOOL allowsTypeSelect;
/// The action sent on a double click, or nil.
@property (nullable) SEL doubleAction;

/// The columns in order.
@property (readonly, copy) NSArray<NSTableColumn *> *tableColumns;
/// How many columns there are.
@property (readonly) NSInteger numberOfColumns;
/// Adds a column at the end.
- (void)addTableColumn:(NSTableColumn *)tableColumn;
/// Takes a column out.
- (void)removeTableColumn:(NSTableColumn *)tableColumn;
/// Moves the column at one index to another.
- (void)moveColumn:(NSInteger)oldIndex toColumn:(NSInteger)newIndex;
/// The index of the column with the identifier, or -1.
- (NSInteger)columnWithIdentifier:(NSUserInterfaceItemIdentifier)identifier;
/// The column with the identifier, or nil.
- (nullable NSTableColumn *)tableColumnWithIdentifier:(NSUserInterfaceItemIdentifier)identifier;

/// The number of rows the data source gives; 0 without one.
@property (readonly) NSInteger numberOfRows;
/// Asks the data source for the rows again and drops selected rows that are gone.
- (void)reloadData;
/// Says the number of rows changed; reloads.
- (void)noteNumberOfRowsChanged;

/// The selected rows.
@property (readonly, copy) NSIndexSet *selectedRowIndexes;
/// The most recently selected row, or -1.
@property (readonly) NSInteger selectedRow;
/// How many rows are selected.
@property (readonly) NSInteger numberOfSelectedRows;
/// The selected column, or -1.
@property (readonly) NSInteger selectedColumn;
/// The row last clicked, or -1.
@property (readonly) NSInteger clickedRow;
/// The column last clicked, or -1.
@property (readonly) NSInteger clickedColumn;
/// Whether a row is selected.
- (BOOL)isRowSelected:(NSInteger)row;
/// Selects rows, adding to the selection or replacing it. Rows outside the table are ignored; the delegate and a notification hear of the change.
- (void)selectRowIndexes:(NSIndexSet *)indexes byExtendingSelection:(BOOL)extend;
/// Takes a row out of the selection.
- (void)deselectRow:(NSInteger)row;
/// Clears the selection, unless the table needs one.
- (void)deselectAll:(nullable id)sender;

/// Selects every row, if the table allows several.
- (void)selectAll:(nullable id)sender;

/// The rectangle of a row, across the table; empty outside the table.
- (NSRect)rectOfRow:(NSInteger)row;
/// The rectangle of a column, down the table; empty outside the table.
- (NSRect)rectOfColumn:(NSInteger)column;
/// The row at a point, or -1.
- (NSInteger)rowAtPoint:(NSPoint)point;
/// The column at a point, or -1.
- (NSInteger)columnAtPoint:(NSPoint)point;
/// The rows that overlap a rectangle.
- (NSRange)rowsInRect:(NSRect)rect;
/// The rectangle of the cell at a column and a row.
- (NSRect)frameOfCellAtColumn:(NSInteger)column row:(NSInteger)row;
/// The columns that overlap a rectangle.
- (NSRange)columnsInRect:(NSRect)rect;
/// The indexes of the columns that overlap a rectangle.
- (NSIndexSet *)columnIndexesInRect:(NSRect)rect;

/// The background behind the rows.
@property (copy) NSColor *backgroundColor API_UNAVAILABLE(macCatalyst);
/// The color of the grid lines.
@property (copy) NSColor *gridColor API_UNAVAILABLE(macCatalyst);
/// Whether both grid lines are drawn.
- (BOOL)drawsGrid;
/// Draws both grid lines, or none.
- (void)setDrawsGrid:(BOOL)flag;
/// The look the table has: its own, or full width for automatic.
@property (readonly) NSTableViewStyle effectiveStyle;
/// The row size style in effect: the table's, or medium for the default.
@property (readonly) NSTableViewRowSizeStyle effectiveRowSizeStyle;
/// Whether group rows stay at the top while their rows scroll.
@property BOOL floatsGroupRows;
/// Whether rows are as tall as their views need.
@property BOOL usesAutomaticRowHeights;
/// The name the columns' widths and order are saved under, or nil.
@property (nullable, copy) NSTableViewAutosaveName autosaveName;
/// Whether the columns' widths and order are saved.
@property BOOL autosaveTableColumns;

/// Asks the delegate for the rows' heights again.
- (void)noteHeightOfRowsWithIndexesChanged:(NSIndexSet *)indexSet;
/// Makes the views of the rows again.
- (void)reloadDataForRowIndexes:(NSIndexSet *)rowIndexes columnIndexes:(NSIndexSet *)columnIndexes;
/// Lays the table out: its size, its header's width and its rows' views.
- (void)tile;
/// Sizes the last column to fill the width.
- (void)sizeToFit;
/// Sets the last column's width to fill what the others leave of the width.
- (void)sizeLastColumnToFit;
/// Begins a group of row changes.
- (void)beginUpdates;
/// Ends a group of row changes; the rows are read again.
- (void)endUpdates;
/// Rows were added at the indexes.
- (void)insertRowsAtIndexes:(NSIndexSet *)indexes withAnimation:(NSTableViewAnimationOptions)animationOptions;
/// Rows were taken out at the indexes.
- (void)removeRowsAtIndexes:(NSIndexSet *)indexes withAnimation:(NSTableViewAnimationOptions)animationOptions;
/// A row moved.
- (void)moveRowAtIndex:(NSInteger)oldIndex toIndex:(NSInteger)newIndex;
/// Hides rows; not kept.
- (void)hideRowsAtIndexes:(NSIndexSet *)indexes withAnimation:(NSTableViewAnimationOptions)rowAnimation;
/// Shows hidden rows again.
- (void)unhideRowsAtIndexes:(NSIndexSet *)indexes withAnimation:(NSTableViewAnimationOptions)rowAnimation;
/// The hidden rows: none.
@property (readonly, copy) NSIndexSet *hiddenRowIndexes;

/// Selects one row, adding to the selection or replacing it.
- (void)selectRow:(NSInteger)row byExtendingSelection:(BOOL)extend;
/// The selected rows' indexes as numbers, in order.
- (NSEnumerator *)selectedRowEnumerator;
/// The selected columns: none.
@property (readonly, copy) NSIndexSet *selectedColumnIndexes;
/// The number of selected columns: none.
@property (readonly) NSInteger numberOfSelectedColumns;
/// Whether a column is selected: never.
- (BOOL)isColumnSelected:(NSInteger)column;
/// Selecting columns is not kept.
- (void)selectColumnIndexes:(NSIndexSet *)indexes byExtendingSelection:(BOOL)extend;
/// Takes a column out of the selection.
- (void)deselectColumn:(NSInteger)column;

/// The sort, which the header's columns change; the data source hears of a change.
@property (copy) NSArray<NSSortDescriptor *> *sortDescriptors;
/// The column whose header is highlighted, or nil.
@property (nullable, weak) NSTableColumn *highlightedTableColumn;
/// Sets the image a column's header shows for the sort.
- (void)setIndicatorImage:(nullable NSImage *)image inTableColumn:(NSTableColumn *)tableColumn;
/// The image a column's header shows for the sort, or nil.
- (nullable NSImage *)indicatorImageInTableColumn:(NSTableColumn *)tableColumn;

/// The row being edited, or -1.
@property (readonly) NSInteger editedRow;
/// The column being edited, or -1.
@property (readonly) NSInteger editedColumn;
/// Starts editing a cell in place.
- (void)editColumn:(NSInteger)column row:(NSInteger)row withEvent:(nullable NSEvent *)event select:(BOOL)select;

/// The cell view at a column and row, made with its row when `makeIfNecessary` is set.
- (nullable __kindof NSView *)viewAtColumn:(NSInteger)column row:(NSInteger)row makeIfNecessary:(BOOL)makeIfNecessary;
/// The view of a row, made when `makeIfNecessary` is set and the table is view based.
- (nullable __kindof NSTableRowView *)rowViewAtRow:(NSInteger)row makeIfNecessary:(BOOL)makeIfNecessary;
/// The row a view is in, or -1.
- (NSInteger)rowForView:(NSView *)view;
/// The column a view is in, or -1.
- (NSInteger)columnForView:(NSView *)view;
/// A cell view for the identifier: one whose row went away, or one made from the nib registered for it; nil for neither.
- (nullable __kindof NSView *)makeViewWithIdentifier:(NSUserInterfaceItemIdentifier)identifier owner:(nullable id)owner NS_SWIFT_NAME(makeView(withIdentifier:owner:));
/// Calls the block with each row view the table has, in row order.
- (void)enumerateAvailableRowViewsUsingBlock:(void (NS_NOESCAPE ^)(__kindof NSTableRowView *rowView, NSInteger row))handler;
/// Registers the nib cell views with the identifier are made from; nil takes it out.
- (void)registerNib:(nullable NSNib *)nib forIdentifier:(NSUserInterfaceItemIdentifier)identifier;
/// The registered nibs by identifier, or nil when there are none.
@property (readonly, copy, nullable) NSDictionary<NSUserInterfaceItemIdentifier, NSNib *> *registeredNibsByIdentifier;
/// Called when a row view joins the table; tells the delegate.
- (void)didAddRowView:(NSTableRowView *)rowView forRow:(NSInteger)row;
/// Called when a row view leaves the table; tells the delegate.
- (void)didRemoveRowView:(NSTableRowView *)rowView forRow:(NSInteger)row;

/// Draws a row's cells.
- (void)drawRow:(NSInteger)row clipRect:(NSRect)clipRect;
/// Fills the selected rows of a cell-based table.
- (void)highlightSelectionInClipRect:(NSRect)clipRect;
/// Draws the grid lines.
- (void)drawGridInClipRect:(NSRect)clipRect;
/// Fills the background, or the alternating row colors.
- (void)drawBackgroundInClipRect:(NSRect)clipRect;
/// The cell drawn at a column and row, set up with the row's value.
- (nullable NSCell *)preparedCellAtColumn:(NSInteger)column row:(NSInteger)row;
/// Makes a table from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Scrolls the enclosing scroll view so the row shows.
- (void)scrollRowToVisible:(NSInteger)row;
/// Every column shows already: nothing to scroll.
- (void)scrollColumnToVisible:(NSInteger)column;
/// Whether a vertical drag can start dragging rows.
@property BOOL verticalMotionCanBeginDrag;
/// Sets the operations a row drag allows, within the application or outside it.
- (void)setDraggingSourceOperationMask:(NSDragOperation)mask forLocal:(BOOL)isLocal;
/// The operations a row drag allows: every one within the application and none outside it, until set.
- (NSDragOperation)draggingSession:(NSDraggingSession *)session sourceOperationMaskForDraggingContext:(NSDraggingContext)context;
/// Whether a menu item or other control's action applies: selecting all needs multiple selection and
/// rows, deselecting all needs an empty selection allowed and a row selected; anything else applies.
- (BOOL)validateUserInterfaceItem:(id <NSValidatedUserInterfaceItem>)item NS_SWIFT_NAME(validateUserInterfaceItem(_:));
/// Takes where a drop goes; drops are not taken here.
- (void)setDropRow:(NSInteger)row dropOperation:(NSTableViewDropOperation)dropOperation;
/// How a drop target is shown.
@property NSTableViewDraggingDestinationFeedbackStyle draggingDestinationFeedbackStyle API_AVAILABLE(macos(10.6));
/// The direction the columns run in.
@property NSUserInterfaceLayoutDirection userInterfaceLayoutDirection API_AVAILABLE(macos(10.8));
/// Editing ends with the text; nothing is edited here.
- (void)textDidEndEditing:(NSNotification *)notification;

/// Whether a drag of the rows may start at the point; row drags do not start here.
- (BOOL)canDragRowsWithIndexes:(NSIndexSet *)rowIndexes atPoint:(NSPoint)mouseDownPoint;
/// An image of the rows' cells in the columns, the size of the rectangle that holds them.
- (NSImage *)dragImageForRowsWithIndexes:(NSIndexSet *)dragRows tableColumns:(NSArray<NSTableColumn *> *)tableColumns event:(NSEvent *)dragEvent offset:(NSPointPointer)dragImageOffset;
/// Whether a row's swipe actions are shown; they can only be hidden, in a table of views.
@property BOOL rowActionsVisible API_AVAILABLE(macos(10.11));
/// Whether the table's contents are fixed in place; NO until set.
@property BOOL usesStaticContents API_AVAILABLE(macos(10.10));
/// Selects the column, as selecting its index would.
- (void)selectColumn:(NSInteger)column byExtendingSelection:(BOOL)extend API_DEPRECATED("", macos(10.0,10.3));
/// An enumerator of the selected column indexes, as numbers.
- (NSEnumerator *)selectedColumnEnumerator API_DEPRECATED("", macos(10.0,10.3));
/// An image of the rows, given as numbers, in every column.
- (nullable NSImage *)dragImageForRows:(NSArray *)dragRows event:(NSEvent *)dragEvent dragImageOffset:(NSPointPointer)dragImageOffset API_DEPRECATED("", macos(10.0,10.4));
/// Sets the column resizing style to uniform, or to the last column only.
- (void)setAutoresizesAllColumnsToFit:(BOOL)flag API_DEPRECATED("", macos(10.0,10.4));
/// Whether the column resizing style shares a change among all the columns.
- (BOOL)autoresizesAllColumnsToFit API_DEPRECATED("", macos(10.0,10.4));
/// Whether editing may begin: the delegate is asked.
- (BOOL)textShouldBeginEditing:(NSText *)textObject  API_DEPRECATED("Use a View Based TableView with an NSTextField", macos(10.0,10.10));
/// Whether editing may end; nothing is being edited here.
- (BOOL)textShouldEndEditing:(NSText *)textObject  API_DEPRECATED("Use a View Based TableView with an NSTextField", macos(10.0,10.10));
/// Editing began: the delegate and observers hear of it.
- (void)textDidBeginEditing:(NSNotification *)notification  API_DEPRECATED("Use a View Based TableView with an NSTextField", macos(10.0,10.10));
/// The text changed: the delegate and observers hear of it.
- (void)textDidChange:(NSNotification *)notification  API_DEPRECATED("Use a View Based TableView with an NSTextField", macos(10.0,10.10));
/// Whether the cell may take the keyboard focus: an enabled cell other than a button, in an editable column.
- (BOOL)shouldFocusCell:(NSCell *)cell atColumn:(NSInteger)column row:(NSInteger)row  API_DEPRECATED("Use a View Based TableView; observe the window’s firstResponder for focus change notifications", macos(10.6,10.10));
/// The column whose cell has the focus, or -1.
- (NSInteger)focusedColumn  API_DEPRECATED("Use a View Based TableView and observe the window.firstResponder", macos(10.5,10.10));
/// Sets the column whose cell has the focus.
- (void)setFocusedColumn:(NSInteger)focusedColumn  API_DEPRECATED("Use a View Based TableView; make a particular view the first responder with [window makeFirstResponder:view] to focus it.", macos(10.6,10.10));
/// Clicks a button cell: its next state goes to the data source.
- (void)performClickOnCellAtColumn:(NSInteger)column row:(NSInteger)row  API_DEPRECATED("Use a View Based TableView; directly interact with a particular view as required and call -performClick: on it, if necessary", macos(10.6,10.10));

@end

NS_ASSUME_NONNULL_END
