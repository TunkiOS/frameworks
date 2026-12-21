#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSControl.h>

@class NSTableView;
@class NSTableHeaderView;
@class NSSortDescriptor;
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

/// Makes a column with the identifier: 100 points wide, between 10 and no limit, titled "Field", editable and shown.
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
/// The tool tip of the header, or nil.
@property (nullable, copy) NSString *headerToolTip;
/// The sort an action on the header applies, or nil.
@property (nullable, copy) NSSortDescriptor *sortDescriptorPrototype;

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

@end

NS_ASSUME_NONNULL_END
